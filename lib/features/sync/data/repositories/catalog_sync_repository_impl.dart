import 'dart:convert';
import 'package:isar/isar.dart';
import '../../../../core/architecture/swr/swr_cache_manager.dart';
import '../../../../core/storage/models/swr_cache_entry.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../domain/entities/catalog_sync_cursor.dart';
import '../../domain/repositories/i_catalog_sync_repository.dart';

/// Implementación de persistencia para catálogos y cursores basada en SWR e Isar.
/// Garantiza escrituras y purgas atómicas bajo writeTxn.
class CatalogSyncRepositoryImpl implements ICatalogSyncRepository {
  final SwrCacheManager cacheManager;
  final Isar? isar;

  static const String _knownPlatformsKey = 'sync_known_platforms';

  CatalogSyncRepositoryImpl({
    required this.cacheManager,
    this.isar,
  });

  @override
  Future<CatalogSyncCursor?> getCursor(String platformId) async {
    return cacheManager.load<CatalogSyncCursor>(
      key: 'sync_cursor_$platformId',
      fromJson: (j) => CatalogSyncCursor.fromJson(j as Map<String, dynamic>),
    );
  }

  @override
  Future<void> saveCursor(CatalogSyncCursor cursor) async {
    await cacheManager.save<CatalogSyncCursor>(
      key: 'sync_cursor_${cursor.platformId}',
      data: cursor,
      toJson: (c) => c.toJson(),
    );
    await _recordPlatformId(cursor.platformId);
  }

  @override
  Future<List<CatalogSyncCursor>> getAllCursors() async {
    final platforms = await _getKnownPlatforms();
    final cursors = <CatalogSyncCursor>[];
    for (final p in platforms) {
      final c = await getCursor(p);
      if (c != null) cursors.add(c);
    }
    return cursors;
  }

  @override
  Future<List<MediaEntity>> getCachedItems(String platformId) async {
    final list = await cacheManager.load<List<MediaEntity>>(
      key: 'catalog_items_$platformId',
      fromJson: (j) => (j as List<dynamic>)
          .map((e) => MediaEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    return list ?? const [];
  }

  @override
  Future<void> saveItems(String platformId, List<MediaEntity> items) async {
    final current = await getCachedItems(platformId);
    final map = {for (final item in current) item.id: item};
    for (final item in items) {
      map[item.id] = item;
    }
    final merged = map.values.toList();
    await cacheManager.save<List<MediaEntity>>(
      key: 'catalog_items_$platformId',
      data: merged,
      toJson: (list) => list.map((e) => e.toJson()).toList(),
    );
    await _recordPlatformId(platformId);
  }

  @override
  Future<int> pruneLruItems({
    required int targetMaxMb,
    List<String> protectedItemIds = const [],
  }) async {
    if (isar == null || !isar!.isOpen) return 0;

    int prunedCount = 0;
    try {
      final entries = await isar!.swrCacheEntrys
          .filter()
          .keyStartsWith('catalog_items_')
          .sortByCachedAt()
          .findAll();

      if (entries.isEmpty) return 0;

      final totalBytes =
          entries.fold<int>(0, (sum, e) => sum + e.payloadJson.length);
      final maxBytes = targetMaxMb * 1024 * 1024;
      if (totalBytes <= maxBytes) return 0;

      final protectedSet = protectedItemIds.toSet();

      await isar!.writeTxn(() async {
        for (final entry in entries) {
          try {
            final decoded = jsonDecode(entry.payloadJson) as List<dynamic>;
            final initialLength = decoded.length;
            final filtered = decoded.where((item) {
              if (item is Map<String, dynamic>) {
                final id = item['id']?.toString() ?? '';
                final tmdbId = item['tmdbId']?.toString() ?? '';
                final streamUrl = item['streamUrl']?.toString() ?? '';
                return protectedSet.contains(id) ||
                    protectedSet.contains(tmdbId) ||
                    protectedSet.contains(streamUrl);
              }
              return true;
            }).toList();

            final itemsRemoved = initialLength - filtered.length;
            if (itemsRemoved > 0) {
              entry.payloadJson = jsonEncode(filtered);
              await isar!.swrCacheEntrys.put(entry);
              prunedCount += itemsRemoved;
            }
          } catch (_) {}
        }
      });
    } catch (_) {}
    return prunedCount;
  }

  Future<void> _recordPlatformId(String platformId) async {
    final current = await _getKnownPlatforms();
    if (!current.contains(platformId)) {
      final updated = [...current, platformId];
      await cacheManager.save<List<String>>(
        key: _knownPlatformsKey,
        data: updated,
        toJson: (l) => l,
      );
    }
  }

  Future<List<String>> _getKnownPlatforms() async {
    final res = await cacheManager.load<List<dynamic>>(
      key: _knownPlatformsKey,
      fromJson: (j) => j as List<dynamic>,
    );
    return res?.map((e) => e.toString()).toList() ?? [];
  }
}
