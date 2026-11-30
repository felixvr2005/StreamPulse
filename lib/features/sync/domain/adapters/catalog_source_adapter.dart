import '../entities/catalog_sync_cursor.dart';
import '../entities/catalog_sync_result.dart';

/// Contrato abstracto para fuentes de catálogo desacopladas y extensibles.
abstract class CatalogSourceAdapter {
  /// Identificador único y determinista de la plataforma o fuente (ej. 'netflix', 'cinema').
  String get platformId;

  /// Nombre legible para la interfaz y diagnóstico.
  String get displayName;

  /// Tiempo de vida por defecto para la validez de los datos en caché.
  Duration get defaultTtl;

  /// Prioridad de sincronización (números menores indican mayor prioridad de ejecución).
  int get priority;

  /// Indica si la expansión profunda de catálogo requiere conexión Wi-Fi para no agotar datos móviles.
  bool get requiresWifiForDeepExpansion;

  /// Consulta únicamente las novedades o actualizaciones desde la última sincronización.
  Future<CatalogSyncResult> fetchDelta(CatalogSyncCursor cursor);

  /// Obtiene la siguiente página de catálogo según el cursor actual.
  Future<CatalogSyncResult> fetchNextPage(CatalogSyncCursor cursor);

  /// Ejecuta un refresco completo inicial o forzado del catálogo.
  Future<CatalogSyncResult> fullRefresh();

  /// Determina si los datos locales han caducado según su último cursor y el TTL configurado.
  bool isStale(CatalogSyncCursor? cursor) {
    if (cursor == null || cursor.lastSyncedAt == null) return true;
    final expiresAt = cursor.lastSyncedAt!.add(defaultTtl);
    return DateTime.now().toUtc().isAfter(expiresAt);
  }
}
