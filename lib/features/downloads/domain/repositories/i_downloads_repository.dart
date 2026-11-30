import '../entities/download_item.dart';
import '../entities/offline_watch_progress.dart';
import '../entities/storage_quota.dart';

/// Contrato del repositorio para la gestión de descargas y persistencia offline.
abstract class IDownloadsRepository {
  /// Obtiene la lista completa de tareas de descarga.
  Future<List<DownloadItem>> getAllDownloads();

  /// Observa la lista de descargas en tiempo real.
  Stream<List<DownloadItem>> watchDownloads();

  /// Obtiene una descarga específica por su identificador.
  Future<DownloadItem?> getDownloadById(String id);

  /// Guarda o actualiza el registro de una tarea de descarga.
  Future<void> saveDownload(DownloadItem item);

  /// Elimina una descarga y su archivo cifrado en disco.
  Future<void> deleteDownload(String id);

  /// Obtiene las estadísticas de cuotas de almacenamiento actuales.
  Future<StorageStats> getStorageStats(StorageQuotaConfig config);

  /// Purga todos los contenidos cuya fecha de expiración haya vencido.
  Future<int> purgeExpiredDownloads();

  /// Guarda el progreso de reproducción generado offline.
  Future<void> saveOfflineWatchProgress(OfflineWatchProgress progress);

  /// Obtiene los progresos de visualización que aún no han sido sincronizados a la nube.
  Future<List<OfflineWatchProgress>> getPendingOfflineProgress();

  /// Marca los progresos offline como sincronizados a la nube.
  Future<void> markProgressAsSynced(List<String> mediaIds);
}
