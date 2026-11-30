import '../../../vod/data/services/platform_catalog_service.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../domain/adapters/catalog_source_adapter.dart';
import '../../domain/entities/catalog_sync_cursor.dart';
import '../../domain/entities/catalog_sync_result.dart';
import '../isolates/catalog_normalization_isolate.dart';

/// Adaptador para catálogos VOD y streaming masivo (TMDB / Netflix / Prime / Disney).
class VodCatalogAdapter extends CatalogSourceAdapter {
  final PlatformCatalogService service;
  final PlatformBadge platform;
  final bool isMovie;

  VodCatalogAdapter({
    required this.service,
    this.platform = PlatformBadge.netflix,
    this.isMovie = true,
  });

  @override
  String get platformId => platform.name;

  @override
  String get displayName => 'VOD (${platform.label})';

  @override
  Duration get defaultTtl => const Duration(hours: 6);

  @override
  int get priority => 10;

  @override
  bool get requiresWifiForDeepExpansion => true;

  @override
  Future<CatalogSyncResult> fetchDelta(CatalogSyncCursor cursor) async {
    return fetchNextPage(cursor);
  }

  @override
  Future<CatalogSyncResult> fetchNextPage(CatalogSyncCursor cursor) async {
    try {
      final targetPage = cursor.currentPage + 1;
      final rawBatch = await service.fetchPlatformBatch(
        platform: platform,
        isMovie: isMovie,
        startPage: targetPage,
        pageCount: 1,
      );

      final normalizedItems = await CatalogNormalizationIsolate.process(
        rawBatch.map((e) => e.toJson()).toList(),
      );

      final updatedCursor = cursor.advancePage(
        addedItems: normalizedItems.length,
        syncedAt: DateTime.now().toUtc(),
      );

      return CatalogSyncResult.success(
        platformId: platformId,
        items: normalizedItems,
        updatedCursor: updatedCursor,
      );
    } catch (e) {
      return CatalogSyncResult.failure(
        platformId: platformId,
        errorMessage: 'Fallo al sincronizar VOD $platformId: $e',
        updatedCursor: cursor,
      );
    }
  }

  @override
  Future<CatalogSyncResult> fullRefresh() async {
    try {
      final rawBatch = await service.fetchPlatformBatch(
        platform: platform,
        isMovie: isMovie,
        startPage: 1,
        pageCount: 1,
      );

      final normalizedItems = await CatalogNormalizationIsolate.process(
        rawBatch.map((e) => e.toJson()).toList(),
      );

      final updatedCursor = CatalogSyncCursor(
        platformId: platformId,
        currentPage: 1,
        totalPages: 20,
        totalItemsSynced: normalizedItems.length,
        lastSyncedAt: DateTime.now().toUtc(),
      );

      return CatalogSyncResult.success(
        platformId: platformId,
        items: normalizedItems,
        updatedCursor: updatedCursor,
      );
    } catch (e) {
      return CatalogSyncResult.failure(
        platformId: platformId,
        errorMessage: 'Fallo en refresco total VOD $platformId: $e',
      );
    }
  }
}
