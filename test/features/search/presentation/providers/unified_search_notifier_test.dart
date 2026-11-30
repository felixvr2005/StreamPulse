import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/epg_programme_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/epg_providers.dart';
import 'package:iptv_stream_app/features/search/domain/entities/search_result_item.dart';
import 'package:iptv_stream_app/features/search/presentation/providers/search_state.dart';
import 'package:iptv_stream_app/features/search/presentation/providers/unified_search_notifier.dart';
import 'package:iptv_stream_app/features/search/presentation/providers/unified_search_state.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/sports/presentation/providers/sports_providers.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testChannels = [
    const ChannelEntity(
      id: 'ch_rmtv',
      name: 'Real Madrid TV HD',
      urlStream: 'https://stream.example.com/rmtv.m3u8',
      category: 'Deportes',
    ),
    const ChannelEntity(
      id: 'ch_dazn_f1',
      name: 'DAZN F1 Ultra 4K',
      urlStream: 'https://stream.example.com/f1.m3u8',
      category: 'Deportes',
    ),
  ];

  final testVod = [
    const MediaEntity(
      id: 'vod_corazon',
      title: 'Real Madrid: En el Corazón de la Décima',
      platform: PlatformBadge.netflix,
      genre: 'Documental',
      rating: 8.5,
    ),
    const MediaEntity(
      id: 'vod_f1',
      title: 'Formula 1: Drive to Survive',
      platform: PlatformBadge.netflix,
      genre: 'Documental',
      rating: 8.9,
    ),
  ];

  final testEpg = <EpgProgrammeEntity>[
    EpgProgrammeEntity(
      channelId: 'ch_rmtv',
      title: 'Especial Real Madrid vs Manchester City',
      start: DateTime.now().subtract(const Duration(minutes: 15)),
      stop: DateTime.now().add(const Duration(minutes: 45)),
      category: 'Fútbol',
    ),
  ];

  final testSports = [
    MatchEntity(
      id: 'match_clasico',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      leagueName: 'LaLiga EA Sports',
      startTime: DateTime.now(),
      status: MatchStatus.live,
    ),
    MatchEntity(
      id: 'match_f1_monza',
      localTeam: 'Ferrari',
      awayTeam: 'Red Bull',
      leagueName: 'Formula 1 Italian GP',
      startTime: DateTime.now().add(const Duration(hours: 3)),
      status: MatchStatus.upcoming,
    ),
  ];

  group('UnifiedSearchNotifier - Initialization & Multi-Tab Categorization', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          allVodMediaProvider.overrideWithValue(testVod),
          enrichedChannelsProvider.overrideWith((ref) => testChannels),
          epgProgrammesProvider.overrideWith((ref) => testEpg),
          footballMatchesProvider(null).overrideWith((ref) => testSports),
        ],
      );
      container.listen(unifiedSearchNotifierProvider, (_, _) {});
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has empty query, initial status, SearchTab.all, and empty results across all tabs', () {
      // Arrange & Act
      final state = container.read(unifiedSearchNotifierProvider);

      // Assert
      expect(state.query, isEmpty);
      expect(state.selectedTab, equals(SearchTab.all));
      expect(state.status, equals(SearchStatus.initial));
      expect(state.allResults, isEmpty);
      expect(state.vodResults, isEmpty);
      expect(state.channelResults, isEmpty);
      expect(state.epgResults, isEmpty);
      expect(state.sportsResults, isEmpty);
      expect(state.currentTabResults, isEmpty);
      expect(state.isEmpty, isTrue);
      expect(state.isLoading, isFalse);
    });

    test('multi-tab categorization partitions results across VOD, channels, EPG, and sports tabs', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);

      // Act: Search for 'Real Madrid'
      notifier.onQueryChanged('Real Madrid');

      // Wait for debounce and async resolution
      await Future.delayed(const Duration(milliseconds: 350));

      final state = container.read(unifiedSearchNotifierProvider);

      // Assert: Status is success and query matches
      expect(state.status, equals(SearchStatus.success));
      expect(state.query, equals('Real Madrid'));

      // Verify segregation by tab:
      // 1. VOD contains 'Real Madrid: En el Corazón de la Décima'
      expect(state.vodResults.length, equals(1));
      expect(state.vodResults.first.type, equals(SearchResultType.vod));
      expect(state.vodResults.first.title, contains('Real Madrid'));

      // 2. Channels contains 'Real Madrid TV HD'
      expect(state.channelResults.length, equals(1));
      expect(state.channelResults.first.type, equals(SearchResultType.channel));
      expect(state.channelResults.first.title, equals('Real Madrid TV HD'));

      // 3. EPG contains 'Especial Real Madrid vs Manchester City'
      expect(state.epgResults.length, equals(1));
      expect(state.epgResults.first.type, equals(SearchResultType.epg));
      expect(state.epgResults.first.title, contains('Especial Real Madrid'));

      // 4. Sports contains 'Real Madrid vs FC Barcelona'
      expect(state.sportsResults.length, equals(1));
      expect(state.sportsResults.first.type, equals(SearchResultType.sports));
      expect(state.sportsResults.first.title, contains('Real Madrid vs'));

      // 5. 'allResults' combines all 4 categories aggregated and ranked
      expect(state.allResults.length, equals(4));

      // 6. When tab is SearchTab.all, currentTabResults equals allResults
      expect(state.currentTabResults, equals(state.allResults));

      // Act & Assert Tab switching:
      // Switch to VOD
      notifier.selectTab(SearchTab.vod);
      expect(container.read(unifiedSearchNotifierProvider).selectedTab, equals(SearchTab.vod));
      expect(container.read(unifiedSearchNotifierProvider).currentTabResults, equals(state.vodResults));

      // Switch to Channels
      notifier.selectTab(SearchTab.channels);
      expect(container.read(unifiedSearchNotifierProvider).selectedTab, equals(SearchTab.channels));
      expect(container.read(unifiedSearchNotifierProvider).currentTabResults, equals(state.channelResults));

      // Switch to EPG
      notifier.selectTab(SearchTab.epg);
      expect(container.read(unifiedSearchNotifierProvider).selectedTab, equals(SearchTab.epg));
      expect(container.read(unifiedSearchNotifierProvider).currentTabResults, equals(state.epgResults));

      // Switch to Sports
      notifier.selectTab(SearchTab.sports);
      expect(container.read(unifiedSearchNotifierProvider).selectedTab, equals(SearchTab.sports));
      expect(container.read(unifiedSearchNotifierProvider).currentTabResults, equals(state.sportsResults));
    });
  });

  group('UnifiedSearchNotifier - 300ms Debounce & Atomic CancelToken', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          allVodMediaProvider.overrideWithValue(testVod),
          enrichedChannelsProvider.overrideWith((ref) => testChannels),
          epgProgrammesProvider.overrideWith((ref) => testEpg),
          footballMatchesProvider(null).overrideWith((ref) => testSports),
        ],
      );
      container.listen(unifiedSearchNotifierProvider, (_, _) {});
    });

    tearDown(() {
      container.dispose();
    });

    test('debounces search by 300ms before executing parallel aggregation', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);

      // Act: Rapid keystrokes
      notifier.onQueryChanged('f');
      notifier.onQueryChanged('fo');
      notifier.onQueryChanged('form');
      notifier.onQueryChanged('formula');

      // Assert: Before 300ms, state is loading and no results yet
      expect(container.read(unifiedSearchNotifierProvider).status, equals(SearchStatus.loading));
      expect(container.read(unifiedSearchNotifierProvider).allResults, isEmpty);

      // Wait 150ms: still in debounce window
      await Future.delayed(const Duration(milliseconds: 150));
      expect(container.read(unifiedSearchNotifierProvider).status, equals(SearchStatus.loading));
      expect(container.read(unifiedSearchNotifierProvider).allResults, isEmpty);

      // Wait remainder to pass 300ms threshold
      await Future.delayed(const Duration(milliseconds: 200));

      final state = container.read(unifiedSearchNotifierProvider);
      expect(state.status, equals(SearchStatus.success));
      expect(state.query, equals('formula'));
      expect(state.allResults.isNotEmpty, isTrue);
    });

    test('cancels active Dio CancelToken on new keystroke atomically', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);

      // Act: Type initial query
      notifier.onQueryChanged('Madrid');
      final firstToken = notifier.activeCancelToken;
      expect(firstToken, isNotNull);
      expect(firstToken!.isCancelled, isFalse);

      // Type another query immediately
      notifier.onQueryChanged('Barcelona');
      final secondToken = notifier.activeCancelToken;

      // Assert: First token was cancelled atomically and replaced
      expect(firstToken.isCancelled, isTrue);
      expect(secondToken, isNotNull);
      expect(secondToken!.isCancelled, isFalse);
      expect(identical(firstToken, secondToken), isFalse);
    });

    test('silently suppresses DioExceptionType.cancel errors during typing', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);

      // Act: Fast typing causing rapid cancellation
      notifier.onQueryChanged('M');
      notifier.onQueryChanged('Ma');
      notifier.onQueryChanged('Mad');
      notifier.onQueryChanged('Madrid');

      await Future.delayed(const Duration(milliseconds: 350));

      // Assert: State must not be error; cancel errors are discarded
      final state = container.read(unifiedSearchNotifierProvider);
      expect(state.status, isNot(equals(SearchStatus.error)));
      expect(state.status, equals(SearchStatus.success));
    });

    test('increments monotonic sequenceId and ignores outdated responses', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);

      // Act
      notifier.onQueryChanged('FirstQuery');
      final seq1 = notifier.currentSequenceId;

      notifier.onQueryChanged('SecondQuery');
      final seq2 = notifier.currentSequenceId;

      // Assert
      expect(seq2, greaterThan(seq1));
      expect(container.read(unifiedSearchNotifierProvider).sequenceId, equals(seq2));
    });

    test('clearing query resets results and state back to initial', () async {
      // Arrange
      final notifier = container.read(unifiedSearchNotifierProvider.notifier);
      notifier.onQueryChanged('Real');
      await Future.delayed(const Duration(milliseconds: 350));
      expect(container.read(unifiedSearchNotifierProvider).allResults.isNotEmpty, isTrue);

      // Act: Clear
      notifier.clear();

      // Assert
      final state = container.read(unifiedSearchNotifierProvider);
      expect(state.query, isEmpty);
      expect(state.status, equals(SearchStatus.initial));
      expect(state.allResults, isEmpty);
      expect(state.vodResults, isEmpty);
      expect(state.channelResults, isEmpty);
      expect(state.epgResults, isEmpty);
      expect(state.sportsResults, isEmpty);
    });
  });
}
