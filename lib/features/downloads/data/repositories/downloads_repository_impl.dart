import 'dart:io';

import '../../domain/entities/download_item.dart';
import '../../domain/entities/offline_watch_progress.dart';
import '../../domain/entities/storage_quota.dart';
import '../../domain/repositories/i_downloads_repository.dart';
import '../datasources/downloads_local_datasource.dart';
import '../services/download_queue_manager.dart';

/// Implementación del repositorio de descargas.
class DownloadsRepositoryImpl implements IDownloadsRepository {
  final DownloadsLocalDataSource localDataSource;
  final DownloadQueueManager queueManager;

  const DownloadsRepositoryImpl({
    required this.localDataSource,
    required this.queueManager,
  });

  @override
  Future<List<DownloadItem>> getAllDownloads() {
    return localDataSource.getDownloads();
  }

  @override
  Stream<List<DownloadItem>> watchDownloads() {
    return localDataSource.watchDownloads();
  }

  @override
  Future<DownloadItem?> getDownloadById(String id) {
    return localDataSource.getDownload(id);
  }

  @override
  Future<void> saveDownload(DownloadItem item) {
    return localDataSource.saveDownload(item);
  }

  @override
  Future<void> deleteDownload(String id) async {
    final item = await localDataSource.getDownload(id);
    if (item?.localEncryptedPath != null) {
      try {
        final file = File(item!.localEncryptedPath!);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
    await localDataSource.deleteDownload(id);
  }

  @override
  Future<StorageStats> getStorageStats(StorageQuotaConfig config) async {
    final downloads = await localDataSource.getDownloads();
    int usedBytes = 0;
    int completed = 0;
    int active = 0;
    int paused = 0;
    int expired = 0;

    for (final item in downloads) {
      usedBytes += item.downloadedBytes;
      if (item.isCompleted) completed++;
      if (item.isDownloading || item.status == DownloadStatus.queued) active++;
      if (item.isPaused) paused++;
      if (item.isExpired) expired++;
    }

    return StorageStats(
      maxStorageBytes: config.maxStorageBytes,
      usedStorageBytes: usedBytes,
      availableDeviceDiskBytes: 50 * 1024 * 1024 * 1024,
      completedDownloadsCount: completed,
      activeDownloadsCount: active,
      pausedDownloadsCount: paused,
      expiredItemsCount: expired,
    );
  }

  @override
  Future<int> purgeExpiredDownloads() {
    return queueManager.purgeExpired();
  }

  @override
  Future<void> saveOfflineWatchProgress(OfflineWatchProgress progress) {
    return localDataSource.saveOfflineProgress(progress);
  }

  @override
  Future<List<OfflineWatchProgress>> getPendingOfflineProgress() {
    return localDataSource.getPendingOfflineProgress();
  }

  @override
  Future<void> markProgressAsSynced(List<String> mediaIds) {
    return localDataSource.markProgressAsSynced(mediaIds);
  }
}
