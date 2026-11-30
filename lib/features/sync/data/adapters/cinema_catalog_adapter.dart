import '../../../vod/data/services/cinema_catalog_service.dart';
import '../../domain/adapters/catalog_source_adapter.dart';
import '../../domain/entities/catalog_sync_cursor.dart';
import '../../domain/entities/catalog_sync_result.dart';
import '../isolates/catalog_normalization_isolate.dart';

/// Adaptador para cartelera de cines, estrenos y disponibilidad VOD digital.
class CinemaCatalogAdapter extends CatalogSourceAdapter {
  final CinemaCatalogService service;

  CinemaCatalogAdapter({required this.service});

  @override
  String get platformId => 'cinema';

  @override
  String get displayName => 'Cartelera y Estrenos';

  @override
  Duration get defaultTtl => const Duration(hours: 4);

  @override
  int get priority => 5;

  @override
  bool get requiresWifiForDeepExpansion => false;

  @override
  Future<CatalogSyncResult> fetchDelta(CatalogSyncCursor cursor) async {
    return fullRefresh();
  }

  @override
  Future<CatalogSyncResult> fetchNextPage(CatalogSyncCursor cursor) async {
    try {
      final targetPage = cursor.currentPage + 1;
      final nowPlaying = await service.fetchNowPlaying(page: targetPage);
      final upcoming = await service.fetchUpcoming(page: targetPage);

      final allMovies = [...nowPlaying, ...upcoming];
      final rawList = allMovies.map((m) => m.toJson()).toList();
      final items = await CatalogNormalizationIsolate.process(rawList);

      final updatedCursor = cursor.advancePage(
        addedItems: items.length,
        syncedAt: DateTime.now().toUtc(),
      );

      return CatalogSyncResult.success(
        platformId: platformId,
        items: items,
        updatedCursor: updatedCursor,
      );
    } catch (e) {
      return CatalogSyncResult.failure(
        platformId: platformId,
        errorMessage: 'Fallo al obtener página de cartelera: $e',
        updatedCursor: cursor,
      );
    }
  }

  @override
  Future<CatalogSyncResult> fullRefresh() async {
    try {
      final nowPlaying = await service.fetchNowPlaying(page: 1);
      final upcoming = await service.fetchUpcoming(page: 1);

      final allMovies = [...nowPlaying, ...upcoming];
      final rawList = allMovies.map((m) => m.toJson()).toList();
      final items = await CatalogNormalizationIsolate.process(rawList);

      final updatedCursor = CatalogSyncCursor(
        platformId: platformId,
        currentPage: 1,
        totalPages: 5,
        totalItemsSynced: items.length,
        lastSyncedAt: DateTime.now().toUtc(),
      );

      return CatalogSyncResult.success(
        platformId: platformId,
        items: items,
        updatedCursor: updatedCursor,
      );
    } catch (e) {
      return CatalogSyncResult.failure(
        platformId: platformId,
        errorMessage: 'Fallo al refrescar catálogo de cine: $e',
      );
    }
  }
}
