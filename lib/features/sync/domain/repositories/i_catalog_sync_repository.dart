import '../../../vod/domain/entities/media_entity.dart';
import '../entities/catalog_sync_cursor.dart';

/// Contrato de persistencia atómica para cursores y metadatos cacheados de catálogo.
abstract class ICatalogSyncRepository {
  /// Recupera el cursor almacenado para la plataforma indicada.
  Future<CatalogSyncCursor?> getCursor(String platformId);

  /// Almacena o actualiza el cursor de sincronización.
  Future<void> saveCursor(CatalogSyncCursor cursor);

  /// Recupera todos los cursores registrados actualmente.
  Future<List<CatalogSyncCursor>> getAllCursors();

  /// Obtiene los ítems normalizados actualmente guardados para una plataforma.
  Future<List<MediaEntity>> getCachedItems(String platformId);

  /// Guarda o fusiona atómicamente los ítems normalizados de una plataforma.
  Future<void> saveItems(String platformId, List<MediaEntity> items);

  /// Elimina los ítems menos recientemente usados (LRU) para cumplir con el límite
  /// de tamaño en disco, respetando siempre los IDs protegidos (favoritos y reproducción).
  /// Retorna la cantidad de ítems purgados.
  Future<int> pruneLruItems({
    required int targetMaxMb,
    List<String> protectedItemIds = const [],
  });
}
