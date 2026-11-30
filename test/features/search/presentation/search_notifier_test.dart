import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/epg_providers.dart';
import 'package:iptv_stream_app/features/search/domain/entities/search_result_item.dart';
import 'package:iptv_stream_app/features/search/presentation/providers/search_notifier.dart';
import 'package:iptv_stream_app/features/search/presentation/providers/search_state.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testChannels = [
    const ChannelEntity(
      id: 'ch_1',
      name: 'DAZN F1 Ultra',
      urlStream: 'https://stream.example.com/f1.m3u8',
      category: 'Deportes',
    ),
    const ChannelEntity(
      id: 'ch_2',
      name: 'Disney Channel',
      urlStream: 'https://stream.example.com/disney.m3u8',
      category: 'Infantil',
    ),
  ];

  final testVod = [
    const MediaEntity(
      id: 'vod_1',
      title: 'F1: Drive to Survive',
      platform: PlatformBadge.netflix,
      genre: 'Documental',
    ),
    const MediaEntity(
      id: 'vod_2',
      title: 'Inception',
      platform: PlatformBadge.hboMax,
      genre: 'Ciencia Ficción',
    ),
  ];

  group('Phase 4: SearchNotifier Unit Tests', () {
    late ProviderContainer container;

    setUp(() async {
      container = ProviderContainer(
        overrides: [
          enrichedChannelsProvider.overrideWith(
            (ref) => testChannels,
          ),
          allVodMediaProvider.overrideWithValue(testVod),
        ],
      );
      container.listen(searchNotifierProvider, (_, _) {});
      await container.read(enrichedChannelsProvider.future);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has empty query, initial status and zero results', () {
      final state = container.read(searchNotifierProvider);
      expect(state.query, isEmpty);
      expect(state.status, equals(SearchStatus.initial));
      expect(state.results, isEmpty);
      expect(state.matchedChannels, isEmpty);
      expect(state.matchedVod, isEmpty);
    });

    test('debounces search by 300ms before executing query', () async {
      await container.read(enrichedChannelsProvider.future);
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.onQueryChanged('f');
      notifier.onQueryChanged('f1');
      notifier.onQueryChanged('f1');

      // Before 300ms, status is loading and no results yet
      expect(container.read(searchNotifierProvider).status, equals(SearchStatus.loading));
      expect(container.read(searchNotifierProvider).matchedChannels, isEmpty);

      // Advance by 150ms: still debouncing
      await Future.delayed(const Duration(milliseconds: 150));
      expect(container.read(searchNotifierProvider).matchedChannels, isEmpty);

      // Advance beyond 300ms total
      await Future.delayed(const Duration(milliseconds: 200));

      final state = container.read(searchNotifierProvider);
      expect(state.status, equals(SearchStatus.success));
      expect(state.matchedChannels.length, equals(1));
      expect(state.matchedChannels.first.name, equals('DAZN F1 Ultra'));
      expect(state.matchedVod.length, equals(1));
      expect(state.matchedVod.first.title, contains('Drive to Survive'));
    });

    test('cancels active Dio CancelToken upon consecutive keystrokes', () async {
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.onQueryChanged('first_query');
      final firstToken = notifier.activeCancelToken;
      expect(firstToken, isNotNull);
      expect(firstToken!.isCancelled, isFalse);

      // Type another query before debounce completes
      notifier.onQueryChanged('second_query');
      expect(firstToken.isCancelled, isTrue);

      final secondToken = notifier.activeCancelToken;
      expect(secondToken, isNotNull);
      expect(secondToken, isNot(equals(firstToken)));
      expect(secondToken!.isCancelled, isFalse);

      await Future.delayed(const Duration(milliseconds: 350));
    });

    test('suppresses cancellation errors cleanly without setting error status', () async {
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.onQueryChanged('query_one');
      final token = notifier.activeCancelToken;

      // Manually trigger cancellation
      token?.cancel('User cancelled request');

      // Advance clock
      await Future.delayed(const Duration(milliseconds: 350));

      final state = container.read(searchNotifierProvider);
      // Status should NOT be error
      expect(state.status, isNot(equals(SearchStatus.error)));
      expect(state.errorMessage, isNull);
    });

    test('drops out-of-order query responses using sequenceId protection', () async {
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.onQueryChanged('fast');
      final fastSeq = notifier.currentSequenceId;

      notifier.onQueryChanged('faster');
      final fasterSeq = notifier.currentSequenceId;

      expect(fasterSeq, greaterThan(fastSeq));

      // Simulate a late arrival from fastSeq: it should be ignored
      notifier.deliverResults(
        sequenceId: fastSeq,
        query: 'fast',
        channels: [testChannels[1]],
        vod: [],
      );

      // State should not contain the stale results
      final currentState = container.read(searchNotifierProvider);
      expect(currentState.matchedChannels, isEmpty);

      // Deliver current sequence results
      notifier.deliverResults(
        sequenceId: fasterSeq,
        query: 'faster',
        channels: [testChannels[0]],
        vod: [testVod[0]],
      );

      final updatedState = container.read(searchNotifierProvider);
      expect(updatedState.matchedChannels.length, equals(1));
      expect(updatedState.matchedChannels.first.name, equals('DAZN F1 Ultra'));
    });

    test('clearing query immediately resets state without debounce wait', () async {
      final notifier = container.read(searchNotifierProvider.notifier);

      notifier.onQueryChanged('f1');
      await Future.delayed(const Duration(milliseconds: 350));
      expect(container.read(searchNotifierProvider).totalMatches, greaterThan(0));

      notifier.clear();
      final clearedState = container.read(searchNotifierProvider);
      expect(clearedState.query, isEmpty);
      expect(clearedState.totalMatches, equals(0));
      expect(clearedState.status, equals(SearchStatus.initial));
    });

    test('SearchResultItem properly creates channel and vod items', () {
      final chItem = SearchResultItem.channel(testChannels[0]);
      expect(chItem.type, equals(SearchResultType.channel));
      expect(chItem.title, equals('DAZN F1 Ultra'));
      expect(chItem.channel, equals(testChannels[0]));
      expect(chItem.media, isNull);

      final vodItem = SearchResultItem.vod(testVod[0]);
      expect(vodItem.type, equals(SearchResultType.vod));
      expect(vodItem.title, contains('Drive to Survive'));
      expect(vodItem.media, equals(testVod[0]));
      expect(vodItem.channel, isNull);
    });
  });
}
