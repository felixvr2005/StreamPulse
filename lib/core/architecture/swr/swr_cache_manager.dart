import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../storage/isar_service.dart';
import '../../storage/models/swr_cache_entry.dart';

final swrCacheManagerProvider = Provider<SwrCacheManager>((ref) {
  Isar? isar;
  try {
    isar = ref.watch(isarProvider);
  } catch (_) {}
  return SwrCacheManager(isar: isar);
});

/// Gestor de persistencia de caché para el patrón Stale-While-Revalidate (SWR).
/// Proporciona lecturas en Isar de ultra-baja latencia (< 5ms) y serialización segura.
class SwrCacheManager {
  final Isar? isar;
  const SwrCacheManager({this.isar});

  Future<T?> load<T>({
    required String key,
    required T Function(dynamic json) fromJson,
    bool allowStale = true,
  }) async {
    if (isar == null || !isar!.isOpen) return null;
    try {
      final entry =
          await isar!.swrCacheEntrys.filter().keyEqualTo(key).findFirst();
      if (entry == null) return null;
      if (!allowStale && entry.isExpired) return null;
      final decoded = jsonDecode(entry.payloadJson);
      return fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save<T>({
    required String key,
    required T data,
    required dynamic Function(T data) toJson,
    Duration? ttl,
  }) async {
    if (isar == null || !isar!.isOpen) return;
    try {
      final payloadJson = jsonEncode(toJson(data));
      final entry = SwrCacheEntry.create(
        key: key,
        payloadJson: payloadJson,
        cachedAt: DateTime.now(),
        ttlSeconds: ttl?.inSeconds,
      );
      await isar!.writeTxn(() async {
        await isar!.swrCacheEntrys.put(entry);
      });
    } catch (_) {}
  }
}
