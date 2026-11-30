import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../domain/entities/download_item.dart';
import '../../domain/entities/offline_watch_progress.dart';
import '../../domain/entities/storage_quota.dart';
import '../../domain/repositories/i_downloads_repository.dart';
import '../../domain/services/i_local_streaming_server.dart';
import '../../domain/services/i_media_cipher_service.dart';
import '../../data/datasources/downloads_local_datasource.dart';
import '../../data/repositories/downloads_repository_impl.dart';
import '../../data/services/download_queue_manager.dart';
import '../../data/services/local_streaming_decryption_server.dart';
import '../../data/services/media_aes_cipher_service.dart';
import '../../data/services/offline_progress_sync_service.dart';
import '../../data/services/storage_disk_manager.dart';
import 'downloads_state.dart';

final storageDiskManagerProvider = Provider<StorageDiskManager>((ref) {
  return StorageDiskManager();
});

final mediaCipherServiceProvider = Provider<IMediaCipherService>((ref) {
  return const MediaAesCipherService();
});

final downloadsLocalDataSourceProvider = Provider<DownloadsLocalDataSource>((ref) {
  final dataSource = DownloadsLocalDataSource();
  ref.onDispose(dataSource.dispose);
  return dataSource;
});

final downloadQueueManagerProvider = Provider<DownloadQueueManager>((ref) {
  final dio = ref.watch(dioProvider);
  final cipherService = ref.watch(mediaCipherServiceProvider);
  final localDataSource = ref.watch(downloadsLocalDataSourceProvider);
  final cloudSync = ref.watch(cloudSyncServiceProvider);
  final diskManager = ref.watch(storageDiskManagerProvider);

  return DownloadQueueManager(
    dio: dio,
    cipherService: cipherService,
    localDataSource: localDataSource,
    diskManager: diskManager,
    deviceIdProvider: () => cloudSync.deviceId.isNotEmpty ? cloudSync.deviceId : 'default-device-id',
  );
});

final localStreamingServerProvider = Provider<ILocalStreamingServer>((ref) {
  final cipherService = ref.watch(mediaCipherServiceProvider);
  final localDataSource = ref.watch(downloadsLocalDataSourceProvider);
  final cloudSync = ref.watch(cloudSyncServiceProvider);

  final server = LocalStreamingDecryptionServer(
    cipherService: cipherService,
    itemLookup: (id) => localDataSource.getDownload(id),
    deviceIdProvider: () => cloudSync.deviceId.isNotEmpty ? cloudSync.deviceId : 'default-device-id',
  );

  ref.onDispose(() {
    server.stop();
  });

  return server;
});

final downloadsRepositoryProvider = Provider<IDownloadsRepository>((ref) {
  final localDataSource = ref.watch(downloadsLocalDataSourceProvider);
  final queueManager = ref.watch(downloadQueueManagerProvider);
  return DownloadsRepositoryImpl(
    localDataSource: localDataSource,
    queueManager: queueManager,
  );
});

final offlineProgressSyncServiceProvider = Provider<OfflineProgressSyncService>((ref) {
  final localDataSource = ref.watch(downloadsLocalDataSourceProvider);
  final cloudSync = ref.watch(cloudSyncServiceProvider);

  return OfflineProgressSyncService(
    localDataSource: localDataSource,
    syncDispatcher: (progress) async {
      cloudSync.broadcastProgressUpdate(
        streamUrl: progress.streamUrl,
        title: progress.title,
        positionInSeconds: progress.positionInSeconds,
        durationInSeconds: progress.durationInSeconds,
      );
      return true;
    },
  );
});

class DownloadsNotifier extends Notifier<DownloadsState> {
  StreamSubscription<List<DownloadItem>>? _downloadsSub;

  @override
  DownloadsState build() {
    ref.onDispose(() {
      _downloadsSub?.cancel();
    });
    _init();
    return const DownloadsState(isLoading: true);
  }

  Future<void> _init() async {
    final repository = ref.read(downloadsRepositoryProvider);
    final localDataSource = ref.read(downloadsLocalDataSourceProvider);
    final streamingServer = ref.read(localStreamingServerProvider);

    if (!streamingServer.isRunning) {
      await streamingServer.start();
    }

    final initialDownloads = await repository.getAllDownloads();
    final stats = await repository.getStorageStats(state.quotaConfig);

    state = state.copyWith(
      downloads: initialDownloads,
      storageStats: stats,
      isLoading: false,
    );

    _downloadsSub?.cancel();
    _downloadsSub = localDataSource.watchDownloads().listen((items) async {
      final updatedStats = await repository.getStorageStats(state.quotaConfig);
      state = state.copyWith(
        downloads: items,
        storageStats: updatedStats,
      );
    });

    // Sincronizar progresos pendientes al inicio
    await ref.read(offlineProgressSyncServiceProvider).syncPendingProgress();

    // Limpieza de archivos .part / temporales huérfanos al arrancar
    final diskManager = ref.read(storageDiskManagerProvider);
    final knownIds = initialDownloads.map((d) => d.id).toList();
    unawaited(diskManager.cleanupOrphanedFiles(knownDownloadIds: knownIds));
  }

  Future<void> enqueueDownload(DownloadItem item) async {
    await ref.read(downloadQueueManagerProvider).enqueueDownload(item);
  }

  Future<void> pauseDownload(String id) async {
    await ref.read(downloadQueueManagerProvider).pauseDownload(id);
  }

  Future<void> resumeDownload(String id) async {
    await ref.read(downloadQueueManagerProvider).resumeDownload(id);
  }

  Future<void> cancelDownload(String id) async {
    await ref.read(downloadQueueManagerProvider).cancelDownload(id);
  }

  Future<void> deleteDownload(String id) async {
    await ref.read(downloadsRepositoryProvider).deleteDownload(id);
  }

  Future<int> purgeExpired() async {
    final count = await ref.read(downloadsRepositoryProvider).purgeExpiredDownloads();
    final stats = await ref.read(downloadsRepositoryProvider).getStorageStats(state.quotaConfig);
    state = state.copyWith(storageStats: stats);
    return count;
  }

  void updateQuotaConfig(StorageQuotaConfig config) {
    ref.read(downloadQueueManagerProvider).updateQuotaConfig(config);
    state = state.copyWith(quotaConfig: config);
  }

  Future<String> getPlaybackUrl(DownloadItem item) async {
    final server = ref.read(localStreamingServerProvider);
    if (!server.isRunning) {
      await server.start();
    }
    return server.getStreamingUrl(item);
  }

  Future<void> recordOfflinePlayback({
    required String mediaId,
    required String title,
    required String streamUrl,
    required int positionInSeconds,
    required int durationInSeconds,
  }) async {
    final progress = OfflineWatchProgress(
      mediaId: mediaId,
      title: title,
      positionSeconds: positionInSeconds,
      durationSeconds: durationInSeconds,
      timestamp: DateTime.now(),
      isSyncedToCloud: false,
    );

    await ref.read(offlineProgressSyncServiceProvider).recordOfflineProgress(progress);
  }
}

final downloadsNotifierProvider = NotifierProvider<DownloadsNotifier, DownloadsState>(
  DownloadsNotifier.new,
);
