/// Registro inmutable de progreso de visualización generado sin conexión a internet.
class OfflineWatchProgress {
  final String mediaId;
  final String title;
  final int positionSeconds;
  final int durationSeconds;
  final DateTime timestamp;
  final bool isSyncedToCloud;
  final String? profileId;

  const OfflineWatchProgress({
    required this.mediaId,
    required this.title,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.timestamp,
    this.isSyncedToCloud = false,
    this.profileId,
  });

  int get positionInSeconds => positionSeconds;
  int get durationInSeconds => durationSeconds;
  String get streamUrl => mediaId;
  DateTime get lastWatchedAt => timestamp;

  OfflineWatchProgress copyWith({
    String? mediaId,
    String? title,
    int? positionSeconds,
    int? durationSeconds,
    DateTime? timestamp,
    bool? isSyncedToCloud,
    String? profileId,
  }) {
    return OfflineWatchProgress(
      mediaId: mediaId ?? this.mediaId,
      title: title ?? this.title,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      timestamp: timestamp ?? this.timestamp,
      isSyncedToCloud: isSyncedToCloud ?? this.isSyncedToCloud,
      profileId: profileId ?? this.profileId,
    );
  }

  Map<String, dynamic> toJson() => {
        'mediaId': mediaId,
        'title': title,
        'positionSeconds': positionSeconds,
        'durationSeconds': durationSeconds,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'isSyncedToCloud': isSyncedToCloud,
        'profileId': profileId,
      };

  factory OfflineWatchProgress.fromJson(Map<String, dynamic> json) =>
      OfflineWatchProgress(
        mediaId: json['mediaId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (json['timestamp'] as num?)?.toInt() ?? 0,
        ),
        isSyncedToCloud: json['isSyncedToCloud'] as bool? ?? false,
        profileId: json['profileId'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineWatchProgress &&
          runtimeType == other.runtimeType &&
          mediaId == other.mediaId &&
          positionSeconds == other.positionSeconds &&
          isSyncedToCloud == other.isSyncedToCloud;

  @override
  int get hashCode =>
      mediaId.hashCode ^ positionSeconds.hashCode ^ isSyncedToCloud.hashCode;
}
