import '../../domain/entities/download_item.dart';
import '../../domain/entities/storage_quota.dart';

/// Estado global del módulo de descargas y seguridad offline.
class DownloadsState {
  final List<DownloadItem> downloads;
  final StorageStats storageStats;
  final StorageQuotaConfig quotaConfig;
  final bool isLoading;
  final String? errorMessage;

  const DownloadsState({
    this.downloads = const [],
    this.storageStats = const StorageStats(),
    this.quotaConfig = const StorageQuotaConfig(),
    this.isLoading = false,
    this.errorMessage,
  });

  DownloadsState copyWith({
    List<DownloadItem>? downloads,
    StorageStats? storageStats,
    StorageQuotaConfig? quotaConfig,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DownloadsState(
      downloads: downloads ?? this.downloads,
      storageStats: storageStats ?? this.storageStats,
      quotaConfig: quotaConfig ?? this.quotaConfig,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
