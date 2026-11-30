import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/architecture/swr/swr_executor.dart';
import 'package:iptv_stream_app/core/architecture/swr/swr_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SwrState<T> - State & Helper Getters', () {
    test('initial state has expected defaults', () {
      // Arrange & Act
      const state = SwrState<String>.initial();

      // Assert
      expect(state.data, isNull);
      expect(state.status, equals(SwrStatus.initial));
      expect(state.source, equals(SwrSource.none));
      expect(state.isRefreshing, isFalse);
      expect(state.hasData, isFalse);
      expect(state.isLoading, isFalse);
      expect(state.isSuccess, isFalse);
      expect(state.isError, isFalse);
      expect(state.shouldShowShimmer, isFalse);
      expect(state.error, isNull);
    });

    test('loading state without cached data has shouldShowShimmer = true', () {
      // Arrange & Act
      const state = SwrState<List<String>>.loading();

      // Assert
      expect(state.data, isNull);
      expect(state.status, equals(SwrStatus.loading));
      expect(state.isLoading, isTrue);
      expect(state.hasData, isFalse);
      expect(state.shouldShowShimmer, isTrue);
      expect(state.isRefreshing, isFalse);
    });

    test('refreshing state with stale cached data has shouldShowShimmer = false and isRefreshing = true', () {
      // Arrange
      const cachedList = ['cached_vod_1', 'cached_vod_2'];

      // Act
      const state = SwrState<List<String>>.refreshing(cachedList);

      // Assert
      expect(state.data, equals(cachedList));
      expect(state.source, equals(SwrSource.cache));
      expect(state.isRefreshing, isTrue);
      expect(state.hasData, isTrue);
      expect(state.shouldShowShimmer, isFalse);
    });

    test('success state has source network, isRefreshing = false, and hasData = true', () {
      // Arrange
      const freshData = 'fresh_remote_payload';

      // Act
      const state = SwrState<String>.success(freshData, source: SwrSource.network);

      // Assert
      expect(state.data, equals(freshData));
      expect(state.status, equals(SwrStatus.success));
      expect(state.source, equals(SwrSource.network));
      expect(state.isRefreshing, isFalse);
      expect(state.hasData, isTrue);
      expect(state.isSuccess, isTrue);
      expect(state.shouldShowShimmer, isFalse);
    });

    test('error state preserves stale cached data when network revalidation fails', () {
      // Arrange
      const staleData = {'key': 'stale_value'};
      final exception = Exception('503 Service Unavailable');

      // Act
      final state = SwrState<Map<String, String>>.error(
        exception,
        data: staleData,
        source: SwrSource.cache,
      );

      // Assert
      expect(state.status, equals(SwrStatus.error));
      expect(state.isError, isTrue);
      expect(state.data, equals(staleData));
      expect(state.hasData, isTrue);
      expect(state.isRefreshing, isFalse);
      expect(state.shouldShowShimmer, isFalse);
      expect(state.error, equals(exception));
    });

    test('error state without cached data has hasData = false and shouldShowShimmer = false', () {
      // Arrange
      final exception = Exception('Connection timeout');

      // Act
      final state = SwrState<String>.error(exception);

      // Assert
      expect(state.status, equals(SwrStatus.error));
      expect(state.data, isNull);
      expect(state.hasData, isFalse);
      expect(state.shouldShowShimmer, isFalse);
      expect(state.error, equals(exception));
    });

    test('copyWith produces immutable clone with updated values', () {
      // Arrange
      const original = SwrState<int>(
        data: 42,
        status: SwrStatus.success,
        source: SwrSource.cache,
        isRefreshing: false,
      );

      // Act
      final updated = original.copyWith(
        isRefreshing: true,
        source: SwrSource.network,
      );

      // Assert
      expect(updated.data, equals(42));
      expect(updated.isRefreshing, isTrue);
      expect(updated.source, equals(SwrSource.network));
      expect(original.isRefreshing, isFalse);
      expect(original.source, equals(SwrSource.cache));
    });

    test('equality and hashCode compare state values correctly', () {
      // Arrange
      const state1 = SwrState<String>(data: 'test', status: SwrStatus.success);
      const state2 = SwrState<String>(data: 'test', status: SwrStatus.success);
      const state3 = SwrState<String>(data: 'different', status: SwrStatus.success);

      // Assert
      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('SwrExecutor.execute - Stale-While-Revalidate Engine', () {
    late SwrExecutor executor;

    setUp(() {
      executor = const SwrExecutor();
    });

    test('cache hit: emits cached data immediately (< 20ms) with isRefreshing=true and source=cache, then emits fresh data with source=network', () async {
      // Arrange
      const cachedData = ['item_1', 'item_2'];
      const networkData = ['item_1', 'item_2', 'item_3_fresh'];
      final savedToCache = <List<String>>[];
      final stopwatch = Stopwatch()..start();
      int? cacheEmissionTimeMs;

      // Act
      final stream = executor.execute<List<String>>(
        key: 'test_key_1',
        loadFromCache: () async => cachedData,
        fetchFromNetwork: () async {
          await Future.delayed(const Duration(milliseconds: 100));
          return networkData;
        },
        saveToCache: (data) async {
          savedToCache.add(data);
        },
      );

      final emittedStates = <SwrState<List<String>>>[];
      await for (final state in stream) {
        emittedStates.add(state);
        if (state.source == SwrSource.cache && cacheEmissionTimeMs == null) {
          cacheEmissionTimeMs = stopwatch.elapsedMilliseconds;
        }
      }

      // Assert:
      // 1. Exactly 2 emissions (cache first, then network)
      expect(emittedStates.length, equals(2));

      // 2. Cache emission happens immediately (< 20ms)
      expect(cacheEmissionTimeMs, isNotNull);
      expect(cacheEmissionTimeMs!, lessThan(20));

      // 3. First emission is stale cache with isRefreshing=true
      final first = emittedStates[0];
      expect(first.data, equals(cachedData));
      expect(first.source, equals(SwrSource.cache));
      expect(first.isRefreshing, isTrue);
      expect(first.hasData, isTrue);
      expect(first.shouldShowShimmer, isFalse);

      // 4. Second emission is fresh network data with isRefreshing=false
      final second = emittedStates[1];
      expect(second.data, equals(networkData));
      expect(second.source, equals(SwrSource.network));
      expect(second.isRefreshing, isFalse);
      expect(second.hasData, isTrue);
      expect(second.isSuccess, isTrue);

      // 5. Fresh data was saved to local cache
      expect(savedToCache.length, equals(1));
      expect(savedToCache.first, equals(networkData));
    });

    test('cache miss: emits isLoading=true with shouldShowShimmer=true, then emits network data', () async {
      // Arrange
      const freshResult = 'result_from_network';
      final savedToCache = <String>[];

      // Act
      final stream = executor.execute<String>(
        key: 'test_key_miss',
        loadFromCache: () async => null, // Cache miss
        fetchFromNetwork: () async {
          await Future.delayed(const Duration(milliseconds: 30));
          return freshResult;
        },
        saveToCache: (data) async => savedToCache.add(data),
      );

      final states = await stream.toList();

      // Assert
      expect(states.length, equals(2));

      // First emission: initial loading with shimmer
      expect(states[0].isLoading, isTrue);
      expect(states[0].hasData, isFalse);
      expect(states[0].shouldShowShimmer, isTrue);

      // Second emission: fresh network data
      expect(states[1].isSuccess, isTrue);
      expect(states[1].data, equals(freshResult));
      expect(states[1].source, equals(SwrSource.network));
      expect(states[1].isRefreshing, isFalse);
      expect(states[1].hasData, isTrue);
      expect(states[1].shouldShowShimmer, isFalse);

      expect(savedToCache, equals([freshResult]));
    });

    test('remote fetch throws error: emits error while preserving stale cached data', () async {
      // Arrange
      const staleData = 'stale_offline_content';
      final networkError = Exception('500 Internal Server Error');

      // Act
      final stream = executor.execute<String>(
        key: 'test_key_stale_fallback',
        loadFromCache: () async => staleData,
        fetchFromNetwork: () async {
          await Future.delayed(const Duration(milliseconds: 25));
          throw networkError;
        },
        saveToCache: (_) async {},
      );

      final states = await stream.toList();

      // Assert
      expect(states.length, equals(2));

      // First emission: cache hit
      expect(states[0].data, equals(staleData));
      expect(states[0].source, equals(SwrSource.cache));
      expect(states[0].isRefreshing, isTrue);

      // Second emission: error emitted while preserving stale cache
      expect(states[1].status, equals(SwrStatus.error));
      expect(states[1].data, equals(staleData));
      expect(states[1].hasData, isTrue);
      expect(states[1].isRefreshing, isFalse);
      expect(states[1].shouldShowShimmer, isFalse);
      expect(states[1].error, equals(networkError));
    });

    test('remote fetch throws error on cache miss: emits error without data', () async {
      // Arrange
      final networkError = Exception('No Internet Connection');

      // Act
      final stream = executor.execute<String>(
        key: 'test_key_no_cache_error',
        loadFromCache: () async => null,
        fetchFromNetwork: () async {
          await Future.delayed(const Duration(milliseconds: 10));
          throw networkError;
        },
        saveToCache: (_) async {},
      );

      final states = await stream.toList();

      // Assert
      expect(states.length, equals(2));
      expect(states[0].isLoading, isTrue);
      expect(states[0].hasData, isFalse);
      expect(states[0].shouldShowShimmer, isTrue);

      expect(states[1].status, equals(SwrStatus.error));
      expect(states[1].data, isNull);
      expect(states[1].hasData, isFalse);
      expect(states[1].error, equals(networkError));
    });

    test('forceRefresh = true bypasses cache and fetches directly from network', () async {
      // Arrange
      const staleCache = 'stale_cache';
      const freshNetwork = 'fresh_network';
      var cacheLoaded = false;

      // Act
      final stream = executor.execute<String>(
        key: 'test_force_refresh',
        forceRefresh: true,
        loadFromCache: () async {
          cacheLoaded = true;
          return staleCache;
        },
        fetchFromNetwork: () async => freshNetwork,
        saveToCache: (_) async {},
      );

      final states = await stream.toList();

      // Assert
      expect(cacheLoaded, isFalse);
      expect(states.last.data, equals(freshNetwork));
      expect(states.last.source, equals(SwrSource.network));
    });
  });
}
