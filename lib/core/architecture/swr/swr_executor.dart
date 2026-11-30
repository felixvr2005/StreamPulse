import 'dart:async';
import 'swr_state.dart';

/// Ejecutor de la estrategia Stale-While-Revalidate (SWR).
/// Emite el valor en caché de inmediato (< 20ms) y revalida en segundo plano
/// vía red actualizando la caché y emitiendo los datos frescos.
class SwrExecutor {
  const SwrExecutor();

  Stream<SwrState<T>> execute<T>({
    required String key,
    required Future<T?> Function() loadFromCache,
    required Future<T> Function() fetchFromNetwork,
    required Future<void> Function(T data) saveToCache,
    Duration cacheTtl = const Duration(minutes: 5),
    bool forceRefresh = false,
  }) async* {
    T? cachedData;
    if (!forceRefresh) {
      cachedData = await loadFromCache();
      if (cachedData != null) {
        yield SwrState<T>.refreshing(cachedData);
      }
    }

    if (cachedData == null) {
      yield SwrState<T>.loading();
    }

    try {
      final freshData = await fetchFromNetwork();
      try {
        await saveToCache(freshData);
      } catch (_) {
        // Cache persistence failure must not prevent delivery of fresh network data.
      }
      yield SwrState<T>.success(freshData, source: SwrSource.network);
    } catch (e, st) {
      if (cachedData != null && !forceRefresh) {
        yield SwrState<T>.error(
          e,
          data: cachedData,
          source: SwrSource.cache,
          stackTrace: st,
        );
      } else {
        yield SwrState<T>.error(
          e,
          data: null,
          source: SwrSource.none,
          stackTrace: st,
        );
      }
    }
  }
}
