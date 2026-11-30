/// Estados posibles de una tarea de descarga.
enum DownloadStatus {
  idle,
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

/// Entidad inmutable que representa un contenido multimedia descargado o en proceso de descarga.
class DownloadItem {
  final String id;
  final String url;
  final String title;
  final DownloadStatus status;
  final int totalBytes;
  final int downloadedBytes;
  final double speedBytesPerSec;
  final int? etaSeconds;
  final String encryptedFilePath;
  final String encryptionKeyId;
  final DateTime? expiryTimestamp;
  final String mimeType;
  final String? posterUrl;
  final String? profileId;
  final String? mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final String? platform;
  final String? failureReason;
  final DateTime createdAt;

  const DownloadItem({
    required this.id,
    required this.url,
    required this.title,
    this.status = DownloadStatus.idle,
    this.totalBytes = 0,
    this.downloadedBytes = 0,
    this.speedBytesPerSec = 0.0,
    this.etaSeconds,
    this.encryptedFilePath = '',
    this.encryptionKeyId = '',
    this.expiryTimestamp,
    this.mimeType = 'video/mp4',
    this.posterUrl,
    this.profileId,
    this.mediaType,
    this.seasonNumber,
    this.episodeNumber,
    this.platform,
    this.failureReason,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? const _DefaultEpoch();

  bool get isExpired =>
      expiryTimestamp != null && DateTime.now().isAfter(expiryTimestamp!);

  double get progress =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;

  bool get canResume =>
      status == DownloadStatus.paused || status == DownloadStatus.failed;

  bool get canPlay => status == DownloadStatus.completed && !isExpired;

  bool get isDownloading => status == DownloadStatus.downloading;

  bool get isCompleted => status == DownloadStatus.completed;

  bool get isPaused => status == DownloadStatus.paused;

  bool get isFailed => status == DownloadStatus.failed;

  bool get isQueued => status == DownloadStatus.queued;

  String? get errorMessage => failureReason;

  String? get localEncryptedPath => encryptedFilePath.isNotEmpty ? encryptedFilePath : null;

  String get remoteUrl => url;

  String get downloadSpeedFormatted => speedFormatted;

  String get downloadedBytesFormatted => downloadedSizeFormatted;

  String get totalBytesFormatted => totalSizeFormatted;

  String get speedFormatted {
    if (speedBytesPerSec <= 0) return '0 KB/s';
    if (speedBytesPerSec < 1024 * 1024) {
      return '${(speedBytesPerSec / 1024).toStringAsFixed(1)} KB/s';
    }
    return '${(speedBytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s';
  }

  String get etaFormatted {
    if (etaSeconds == null || etaSeconds! <= 0) return '--';
    if (etaSeconds! < 60) return '${etaSeconds}s';
    final minutes = etaSeconds! ~/ 60;
    final seconds = etaSeconds! % 60;
    return '${minutes}m ${seconds}s';
  }

  String get downloadedSizeFormatted {
    final mb = downloadedBytes / (1024 * 1024);
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  String get totalSizeFormatted {
    if (totalBytes <= 0) return '-- MB';
    final mb = totalBytes / (1024 * 1024);
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  DownloadItem copyWith({
    String? id,
    String? url,
    String? title,
    DownloadStatus? status,
    int? totalBytes,
    int? downloadedBytes,
    double? speedBytesPerSec,
    int? etaSeconds,
    String? encryptedFilePath,
    String? encryptionKeyId,
    DateTime? expiryTimestamp,
    String? mimeType,
    String? posterUrl,
    String? profileId,
    String? mediaType,
    int? seasonNumber,
    int? episodeNumber,
    String? platform,
    String? failureReason,
    DateTime? createdAt,
  }) {
    return DownloadItem(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      status: status ?? this.status,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      speedBytesPerSec: speedBytesPerSec ?? this.speedBytesPerSec,
      etaSeconds: etaSeconds ?? this.etaSeconds,
      encryptedFilePath: encryptedFilePath ?? this.encryptedFilePath,
      encryptionKeyId: encryptionKeyId ?? this.encryptionKeyId,
      expiryTimestamp: expiryTimestamp ?? this.expiryTimestamp,
      mimeType: mimeType ?? this.mimeType,
      posterUrl: posterUrl ?? this.posterUrl,
      profileId: profileId ?? this.profileId,
      mediaType: mediaType ?? this.mediaType,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      platform: platform ?? this.platform,
      failureReason: failureReason ?? this.failureReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'status': status.name,
      'totalBytes': totalBytes,
      'downloadedBytes': downloadedBytes,
      'speedBytesPerSec': speedBytesPerSec,
      'etaSeconds': etaSeconds,
      'encryptedFilePath': encryptedFilePath,
      'encryptionKeyId': encryptionKeyId,
      'expiryTimestamp': expiryTimestamp?.millisecondsSinceEpoch,
      'mimeType': mimeType,
      'posterUrl': posterUrl,
      'profileId': profileId,
      'mediaType': mediaType,
      'seasonNumber': seasonNumber,
      'episodeNumber': episodeNumber,
      'platform': platform,
      'failureReason': failureReason,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory DownloadItem.fromJson(Map<String, dynamic> json) {
    DownloadStatus status = DownloadStatus.idle;
    final statusName = json['status']?.toString();
    if (statusName != null) {
      for (final s in DownloadStatus.values) {
        if (s.name == statusName) {
          status = s;
          break;
        }
      }
    }

    DateTime? expiry;
    if (json['expiryTimestamp'] != null) {
      expiry = DateTime.fromMillisecondsSinceEpoch(
        json['expiryTimestamp'] as int,
      );
    }

    DateTime createdAt = DateTime.now();
    if (json['createdAt'] != null) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int);
    }

    return DownloadItem(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      title: json['title'] as String? ?? '',
      status: status,
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
      downloadedBytes: (json['downloadedBytes'] as num?)?.toInt() ?? 0,
      speedBytesPerSec:
          (json['speedBytesPerSec'] as num?)?.toDouble() ?? 0.0,
      etaSeconds: (json['etaSeconds'] as num?)?.toInt(),
      encryptedFilePath: json['encryptedFilePath'] as String? ?? '',
      encryptionKeyId: json['encryptionKeyId'] as String? ?? '',
      expiryTimestamp: expiry,
      mimeType: json['mimeType'] as String? ?? 'video/mp4',
      posterUrl: json['posterUrl'] as String?,
      profileId: json['profileId'] as String?,
      mediaType: json['mediaType'] as String?,
      seasonNumber: (json['seasonNumber'] as num?)?.toInt(),
      episodeNumber: (json['episodeNumber'] as num?)?.toInt(),
      platform: json['platform'] as String?,
      failureReason: json['failureReason'] as String?,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          status == other.status &&
          downloadedBytes == other.downloadedBytes &&
          totalBytes == other.totalBytes;

  @override
  int get hashCode =>
      id.hashCode ^
      status.hashCode ^
      downloadedBytes.hashCode ^
      totalBytes.hashCode;
}

class _DefaultEpoch implements DateTime {
  const _DefaultEpoch();

  @override
  bool isAfter(DateTime other) => microsecondsSinceEpoch > other.microsecondsSinceEpoch;
  @override
  bool isBefore(DateTime other) => microsecondsSinceEpoch < other.microsecondsSinceEpoch;
  @override
  bool isAtSameMomentAs(DateTime other) => microsecondsSinceEpoch == other.microsecondsSinceEpoch;
  @override
  int compareTo(DateTime other) => microsecondsSinceEpoch.compareTo(other.microsecondsSinceEpoch);
  @override
  DateTime toLocal() => this;
  @override
  DateTime toUtc() => this;
  @override
  String toIso8601String() => '1970-01-01T00:00:00.000Z';
  @override
  int get year => 1970;
  @override
  int get month => 1;
  @override
  int get day => 1;
  @override
  int get hour => 0;
  @override
  int get minute => 0;
  @override
  int get second => 0;
  @override
  int get millisecond => 0;
  @override
  int get microsecond => 0;
  @override
  int get weekday => 4;
  @override
  int get millisecondsSinceEpoch => 0;
  @override
  int get microsecondsSinceEpoch => 0;
  @override
  String get timeZoneName => 'UTC';
  @override
  Duration get timeZoneOffset => Duration.zero;
  @override
  DateTime add(Duration duration) => this;
  @override
  DateTime subtract(Duration duration) => this;
  @override
  Duration difference(DateTime other) => Duration.zero;
  @override
  bool get isUtc => true;
}
