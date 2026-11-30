/// Configuración de cuotas de almacenamiento y políticas de retención temporal.
class StorageQuotaConfig {
  /// Límite máximo de almacenamiento asignado a descargas (por defecto 10 GB).
  final int maxStorageBytes;

  /// Si es true, purga automáticamente el contenido expirado cuando se alcanza el 90% de cuota.
  final bool autoPurgeExpired;

  /// Umbral de alerta de espacio crítico en disco físico del dispositivo (por defecto 500 MB).
  final int lowDiskSpaceWarningThresholdBytes;

  const StorageQuotaConfig({
    this.maxStorageBytes = 10 * 1024 * 1024 * 1024, // 10 GB
    this.autoPurgeExpired = true,
    this.lowDiskSpaceWarningThresholdBytes = 500 * 1024 * 1024, // 500 MB
  });

  String get maxStorageBytesFormatted {
    final gb = maxStorageBytes / (1024 * 1024 * 1024);
    return '${gb.toStringAsFixed(0)} GB';
  }

  StorageQuotaConfig copyWith({
    int? maxStorageBytes,
    bool? autoPurgeExpired,
    int? lowDiskSpaceWarningThresholdBytes,
  }) {
    return StorageQuotaConfig(
      maxStorageBytes: maxStorageBytes ?? this.maxStorageBytes,
      autoPurgeExpired: autoPurgeExpired ?? this.autoPurgeExpired,
      lowDiskSpaceWarningThresholdBytes: lowDiskSpaceWarningThresholdBytes ??
          this.lowDiskSpaceWarningThresholdBytes,
    );
  }

  Map<String, dynamic> toJson() => {
        'maxStorageBytes': maxStorageBytes,
        'autoPurgeExpired': autoPurgeExpired,
        'lowDiskSpaceWarningThresholdBytes': lowDiskSpaceWarningThresholdBytes,
      };

  factory StorageQuotaConfig.fromJson(Map<String, dynamic> json) =>
      StorageQuotaConfig(
        maxStorageBytes: (json['maxStorageBytes'] as num?)?.toInt() ??
            10 * 1024 * 1024 * 1024,
        autoPurgeExpired: json['autoPurgeExpired'] as bool? ?? true,
        lowDiskSpaceWarningThresholdBytes:
            (json['lowDiskSpaceWarningThresholdBytes'] as num?)?.toInt() ??
                500 * 1024 * 1024,
      );
}

/// Estadísticas en tiempo real del uso de almacenamiento offline.
class StorageStats {
  final int maxStorageBytes;
  final int usedStorageBytes;
  final int availableDeviceDiskBytes;
  final int completedDownloadsCount;
  final int activeDownloadsCount;
  final int pausedDownloadsCount;
  final int expiredItemsCount;

  const StorageStats({
    this.maxStorageBytes = 10 * 1024 * 1024 * 1024,
    this.usedStorageBytes = 0,
    this.availableDeviceDiskBytes = 50 * 1024 * 1024 * 1024,
    this.completedDownloadsCount = 0,
    this.activeDownloadsCount = 0,
    this.pausedDownloadsCount = 0,
    this.expiredItemsCount = 0,
  });

  int get availableQuotaBytes =>
      (maxStorageBytes - usedStorageBytes).clamp(0, maxStorageBytes);

  double get quotaUsagePercentage => maxStorageBytes > 0
      ? (usedStorageBytes / maxStorageBytes).clamp(0.0, 1.0)
      : 0.0;

  double get usedRatio => quotaUsagePercentage;

  bool get isQuotaExceeded => usedStorageBytes >= maxStorageBytes;

  bool get isFull => isQuotaExceeded;

  bool get isNearFull => quotaUsagePercentage >= 0.85;

  bool get isDeviceDiskLow => availableDeviceDiskBytes < 500 * 1024 * 1024;

  int get expiredCount => expiredItemsCount;

  int get completedCount => completedDownloadsCount;

  int get activeCount => activeDownloadsCount;

  int get pausedCount => pausedDownloadsCount;

  String get usedFormatted {
    final mb = usedStorageBytes / (1024 * 1024);
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  String get usedBytesFormatted => usedFormatted;

  String get maxFormatted {
    final gb = maxStorageBytes / (1024 * 1024 * 1024);
    return '${gb.toStringAsFixed(0)} GB';
  }

  String get maxStorageBytesFormatted => maxFormatted;

  String get availableFormatted {
    final mb = availableQuotaBytes / (1024 * 1024);
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  String get freeBytesFormatted => availableFormatted;
}
