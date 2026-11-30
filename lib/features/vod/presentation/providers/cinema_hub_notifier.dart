import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/architecture/swr/swr_cache_manager.dart';
import '../../data/repositories/cinema_reminder_repository_impl.dart';
import '../../data/services/cinema_catalog_service.dart';
import '../../domain/entities/cinema_release_status.dart';
import '../../domain/repositories/cinema_reminder_repository.dart';

/// Pestañas del Hub de Cine.
enum CinemaHubTab { billboard, calendar }

/// Estado inmutable del Hub de Cine.
@immutable
class CinemaHubState {
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final List<CinemaMovie> nowPlaying;
  final List<CinemaMovie> upcoming;
  final List<CinemaMovie> digitalReleases;
  final List<CinemaMovie> trendingWeekly;
  final Set<String> activeReminderIds;
  final String? selectedGenre;
  final CinemaHubTab selectedTab;

  const CinemaHubState({
    this.isLoading = true,
    this.isRefreshing = false,
    this.errorMessage,
    this.nowPlaying = const [],
    this.upcoming = const [],
    this.digitalReleases = const [],
    this.trendingWeekly = const [],
    this.activeReminderIds = const {},
    this.selectedGenre,
    this.selectedTab = CinemaHubTab.billboard,
  });

  CinemaMovie? get heroPremiere =>
      nowPlaying.isNotEmpty ? nowPlaying.first : null;

  List<CinemaMovie> get upcomingCalendar {
    if (selectedGenre == null ||
        selectedGenre == 'Todos' ||
        selectedGenre!.trim().isEmpty) {
      return upcoming;
    }
    final target = selectedGenre!.toLowerCase().trim();
    return upcoming
        .where((m) => m.genre.toLowerCase().contains(target))
        .toList();
  }

  CinemaHubState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    Object? errorMessage = _sentinel,
    List<CinemaMovie>? nowPlaying,
    List<CinemaMovie>? upcoming,
    List<CinemaMovie>? digitalReleases,
    List<CinemaMovie>? trendingWeekly,
    Set<String>? activeReminderIds,
    Object? selectedGenre = _sentinel,
    CinemaHubTab? selectedTab,
  }) {
    return CinemaHubState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      upcoming: upcoming ?? this.upcoming,
      digitalReleases: digitalReleases ?? this.digitalReleases,
      trendingWeekly: trendingWeekly ?? this.trendingWeekly,
      activeReminderIds: activeReminderIds ?? this.activeReminderIds,
      selectedGenre: identical(selectedGenre, _sentinel)
          ? this.selectedGenre
          : selectedGenre as String?,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

const Object _sentinel = Object();

/// Notifier reactivo para el Hub de Cine con SWR y cola de rate-limit.
class CinemaHubNotifier extends Notifier<CinemaHubState> {
  final CinemaCatalogService? catalogService;
  final SwrCacheManager? cacheManager;
  final CinemaReminderRepository? reminderRepo;
  final CinemaHubState? initialState;

  String get _cacheKey {
    try {
      final lang = _service.defaultLanguage;
      if (lang.isEmpty || lang == 'es-ES') return 'cinema_hub_catalog_es';
      return 'cinema_hub_catalog_$lang';
    } catch (_) {
      return 'cinema_hub_catalog_es';
    }
  }

  CinemaHubNotifier({
    this.catalogService,
    this.cacheManager,
    this.reminderRepo,
    this.initialState,
  });

  late CinemaCatalogService _service;
  late SwrCacheManager _cacheManager;
  late CinemaReminderRepository _reminderRepo;
  bool _isDisposed = false;

  @override
  CinemaHubState build() {
    _isDisposed = false;
    _service = catalogService ?? ref.watch(cinemaCatalogServiceProvider);
    _cacheManager = cacheManager ?? ref.watch(swrCacheManagerProvider);
    _reminderRepo = reminderRepo ?? ref.watch(cinemaReminderRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    if (initialState != null) return initialState!;
    Future.microtask(() {
      if (!_isDisposed) {
        loadHub();
      }
    });
    return const CinemaHubState();
  }

  Future<void> loadHub() async {
    if (initialState != null || _isDisposed) return;
    await _loadFromCache();
    if (_isDisposed) return;
    await _fetchFromRemote();
  }

  Future<void> _loadFromCache() async {
    final cached = await _cacheManager.load<Map<String, dynamic>>(
      key: _cacheKey,
      fromJson: (json) => json as Map<String, dynamic>,
      allowStale: true,
    );
    final cachedReminderIds = await _reminderRepo.getActiveReminderIds();

    if (_isDisposed) return;

    if (cached != null) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: true,
        nowPlaying: _parseList(cached['nowPlaying']),
        upcoming: _parseList(cached['upcoming']),
        digitalReleases: _parseList(cached['digitalReleases']),
        trendingWeekly: _parseList(cached['trendingWeekly']),
        activeReminderIds: cachedReminderIds,
      );
    } else {
      state = state.copyWith(
        isRefreshing: true,
        activeReminderIds: cachedReminderIds,
      );
    }
  }

  Future<void> _fetchFromRemote() async {
    try {
      final results = await Future.wait([
        _service.fetchNowPlaying(),
        _service.fetchUpcoming(),
        _service.fetchDigitalReleases(),
        _service.fetchTrendingWeekly(),
      ]);

      if (_isDisposed) return;

      final freshNow = results[0];
      final freshUp = results[1];
      final freshDig = results[2];
      final freshTrend = results[3];

      final seenIds = <String>{
        ...freshNow.map((m) => m.id),
        ...freshUp.map((m) => m.id),
        ...freshDig.map((m) => m.id),
      };
      final deduplicatedTrending =
          freshTrend.where((m) => !seenIds.contains(m.id)).toList();

      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        nowPlaying: freshNow,
        upcoming: freshUp,
        digitalReleases: freshDig,
        trendingWeekly: deduplicatedTrending,
      );

      await _cacheManager.save<Map<String, dynamic>>(
        key: _cacheKey,
        data: {
          'nowPlaying': freshNow.map((m) => m.toJson()).toList(),
          'upcoming': freshUp.map((m) => m.toJson()).toList(),
          'digitalReleases': freshDig.map((m) => m.toJson()).toList(),
          'trendingWeekly': deduplicatedTrending.map((m) => m.toJson()).toList(),
        },
        toJson: (data) => data,
        ttl: const Duration(hours: 12),
      );
    } catch (e) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: e.toString(),
      );
    }
  }

  void selectGenre(String? genre) {
    final clean = (genre == 'Todos' || genre == null || genre.trim().isEmpty)
        ? null
        : genre.trim();
    state = state.copyWith(selectedGenre: clean);
  }

  void selectTab(CinemaHubTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  Future<bool> toggleReminder(String movieId) async {
    final updated = Set<String>.from(state.activeReminderIds);
    final isNowActive = !updated.contains(movieId);
    if (isNowActive) {
      updated.add(movieId);
      state = state.copyWith(activeReminderIds: updated);
      await _reminderRepo.saveReminder(movieId);
    } else {
      updated.remove(movieId);
      state = state.copyWith(activeReminderIds: updated);
      await _reminderRepo.removeReminder(movieId);
    }
    return isNowActive;
  }

  List<CinemaMovie> _parseList(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((j) => CinemaMovie.fromJson(j))
        .toList();
  }
}

final cinemaHubNotifierProvider =
    NotifierProvider<CinemaHubNotifier, CinemaHubState>(CinemaHubNotifier.new);
