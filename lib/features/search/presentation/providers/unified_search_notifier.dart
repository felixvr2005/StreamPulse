import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/domain/entities/epg_programme_entity.dart';
import '../../../iptv/presentation/providers/epg_providers.dart';
import '../../../sports/domain/entities/match_entity.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../../vod/data/services/platform_catalog_service.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../../vod/domain/services/media_deduplicator.dart';
import '../../../vod/presentation/providers/vod_providers.dart';
import '../../domain/entities/search_result_item.dart';
import '../../domain/services/search_relevance_scorer.dart';
import 'search_state.dart';
import 'unified_search_state.dart';

final searchRelevanceScorerProvider = Provider<SearchRelevanceScorer>((ref) {
  return const SearchRelevanceScorer();
});

/// Notifier unificado de búsqueda multi-pestaña con agregación paralela
/// (VOD, Canales, EPG, Deportes), protección anti race-conditions y debounce de 300ms.
class UnifiedSearchNotifier extends Notifier<UnifiedSearchState> {
  Timer? _debounceTimer;
  CancelToken? _cancelToken;
  int _sequenceId = 0;
  Duration debounceDuration = const Duration(milliseconds: 300);

  CancelToken? get activeCancelToken => _cancelToken;
  int get currentSequenceId => _sequenceId;

  @override
  UnifiedSearchState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _cancelToken?.cancel('UnifiedSearchNotifier disposed');
    });
    return const UnifiedSearchState();
  }

  void onQueryChanged(String rawQuery) {
    _debounceTimer?.cancel();

    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Cancelled by newer search keystroke');
    }
    _cancelToken = CancelToken();

    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) {
      clear();
      return;
    }

    _sequenceId++;
    final captureSeq = _sequenceId;
    final token = _cancelToken!;

    state = state.copyWith(
      query: trimmed,
      status: SearchStatus.loading,
      sequenceId: captureSeq,
    );

    _debounceTimer = Timer(debounceDuration, () {
      _executeSearch(trimmed, captureSeq, token);
    });
  }

  void selectTab(SearchTab tab) {
    if (state.selectedTab == tab) return;
    state = state.copyWith(selectedTab: tab);
  }

  void clear() {
    _debounceTimer?.cancel();
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Cleared search query');
    }
    _sequenceId++;
    state = UnifiedSearchState(
      selectedTab: state.selectedTab,
      sequenceId: _sequenceId,
    );
  }

  Future<void> _executeSearch(
    String query,
    int targetSeq,
    CancelToken token,
  ) async {
    if (targetSeq != _sequenceId || token.isCancelled) return;

    try {
      final scorer = ref.read(searchRelevanceScorerProvider);

      final results = await Future.wait([
        _searchVod(query, scorer),
        _searchChannels(query, scorer),
        _searchEpg(query, scorer),
        _searchSports(query, scorer),
      ]);

      if (targetSeq != _sequenceId || token.isCancelled) return;

      final vod = results[0];
      final channels = results[1];
      final epg = results[2];
      final sports = results[3];

      final rawAll = <SearchResultItem>[
        ...vod,
        ...channels,
        ...epg,
        ...sports,
      ]..sort((a, b) => b.score.compareTo(a.score));

      final seenAllKeys = <String>{};
      final all = <SearchResultItem>[];
      for (final item in rawAll) {
        final key = '${item.type}_${item.title.toLowerCase().trim()}';
        if (seenAllKeys.add(key)) {
          all.add(item);
        }
      }

      state = state.copyWith(
        query: query,
        status: SearchStatus.success,
        allResults: all,
        vodResults: vod,
        channelResults: channels,
        epgResults: epg,
        sportsResults: sports,
        errorMessage: null,
        sequenceId: targetSeq,
      );
    } on DioException catch (dioErr) {
      if (dioErr.type == DioExceptionType.cancel || token.isCancelled) return;
      if (targetSeq == _sequenceId) {
        state = state.copyWith(
          status: SearchStatus.error,
          errorMessage: dioErr.message,
        );
      }
    } catch (e) {
      if (targetSeq == _sequenceId && !token.isCancelled) {
        state = state.copyWith(
          status: SearchStatus.error,
          errorMessage: e.toString(),
        );
      }
    }
  }

  Future<List<SearchResultItem>> _searchVod(
    String query,
    SearchRelevanceScorer scorer,
  ) async {
    final list = ref.read(allVodMediaProvider);
    final results = <SearchResultItem>[];
    final seen = <String>{};

    for (final v in list) {
      final score = scorer.calculateScore(
        query: query,
        title: v.title,
        category: v.genre,
        description: v.overview,
        rating: v.rating,
      );
      if (score > 0 && seen.add(MediaDeduplicator.canonicalKey(v))) {
        results.add(SearchResultItem.vod(v, score: score));
      }
    }

    // Búsqueda global adicional en TMDB Español (España) cuando hay pocas coincidencias locales
    if (query.trim().length >= 3) {
      try {
        final live = await ref
            .read(platformCatalogServiceProvider)
            .searchPlatformCatalog(platform: PlatformBadge.general, query: query.trim())
            .timeout(const Duration(seconds: 3));
        for (final v in live) {
          if (seen.add(MediaDeduplicator.canonicalKey(v))) {
            final score = scorer.calculateScore(
              query: query,
              title: v.title,
              category: v.genre,
              description: v.overview,
              rating: v.rating,
            );
            results.add(SearchResultItem.vod(v, score: score > 0 ? score : 55));
          }
        }
      } catch (_) {}
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  Future<List<SearchResultItem>> _searchChannels(
    String query,
    SearchRelevanceScorer scorer,
  ) async {
    List<ChannelEntity> list;
    try {
      list = ref.read(enrichedChannelsProvider).asData?.value ??
          await ref.read(enrichedChannelsProvider.future);
    } catch (_) {
      list = [];
    }
    final results = <SearchResultItem>[];
    for (final ch in list) {
      final isLive = ch.currentProgramme != null;
      final score = scorer.calculateScore(
        query: query,
        title: ch.name,
        category: ch.category,
        description: ch.currentProgramme?.title,
        isLive: isLive,
      );
      if (score > 0) {
        results.add(SearchResultItem.channel(ch, score: score));
      }
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  Future<List<SearchResultItem>> _searchEpg(
    String query,
    SearchRelevanceScorer scorer,
  ) async {
    List<EpgProgrammeEntity> list;
    try {
      list = ref.read(epgProgrammesProvider).asData?.value ??
          await ref.read(epgProgrammesProvider.future);
    } catch (_) {
      list = [];
    }
    final results = <SearchResultItem>[];
    for (final prog in list) {
      final isLive = prog.isLiveNow;
      final score = scorer.calculateScore(
        query: query,
        title: prog.title,
        category: prog.category,
        description: prog.description,
        isLive: isLive,
      );
      if (score > 0) {
        results.add(SearchResultItem.epg(prog, score: score));
      }
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  Future<List<SearchResultItem>> _searchSports(
    String query,
    SearchRelevanceScorer scorer,
  ) async {
    List<MatchEntity> list;
    try {
      list = ref.read(footballMatchesProvider(null)).asData?.value ??
          await ref.read(footballMatchesProvider(null).future);
    } catch (_) {
      list = [];
    }
    final results = <SearchResultItem>[];
    for (final m in list) {
      final title = '${m.localTeam} vs ${m.awayTeam}';
      final score = scorer.calculateScore(
        query: query,
        title: title,
        category: m.leagueName,
        isLive: m.isLive,
      );
      if (score > 0) {
        results.add(SearchResultItem.sports(m, score: score));
      }
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }
}

final unifiedSearchNotifierProvider =
    NotifierProvider<UnifiedSearchNotifier, UnifiedSearchState>(
  UnifiedSearchNotifier.new,
);
