class PlaybackSyncItem {
  final String streamUrl;
  final String title;
  final int positionInSeconds;
  final int durationInSeconds;
  final String? profileId;
  final int updatedAtEpochMs;
  final String deviceId;
  final String deviceName;
  final String? posterUrl;
  final String? mediaType; // 'movie', 'series', 'channel'
  final int? seasonNumber;
  final int? episodeNumber;
  final String? imdbId;
  final String? platform;
  final bool isPlayingNow;

  const PlaybackSyncItem({
    required this.streamUrl,
    required this.title,
    required this.positionInSeconds,
    required this.durationInSeconds,
    this.profileId,
    required this.updatedAtEpochMs,
    required this.deviceId,
    required this.deviceName,
    this.posterUrl,
    this.mediaType,
    this.seasonNumber,
    this.episodeNumber,
    this.imdbId,
    this.platform,
    this.isPlayingNow = false,
  });

  double get playbackFraction {
    if (durationInSeconds <= 0) return 0.0;
    return (positionInSeconds / durationInSeconds).clamp(0.0, 1.0);
  }

  DateTime get updatedAt => DateTime.fromMillisecondsSinceEpoch(updatedAtEpochMs);

  String get formattedPosition {
    final h = positionInSeconds ~/ 3600;
    final m = (positionInSeconds % 3600) ~/ 60;
    final s = positionInSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  PlaybackSyncItem copyWith({
    String? streamUrl,
    String? title,
    int? positionInSeconds,
    int? durationInSeconds,
    String? profileId,
    int? updatedAtEpochMs,
    String? deviceId,
    String? deviceName,
    String? posterUrl,
    String? mediaType,
    int? seasonNumber,
    int? episodeNumber,
    String? imdbId,
    String? platform,
    bool? isPlayingNow,
  }) {
    return PlaybackSyncItem(
      streamUrl: streamUrl ?? this.streamUrl,
      title: title ?? this.title,
      positionInSeconds: positionInSeconds ?? this.positionInSeconds,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      profileId: profileId ?? this.profileId,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      posterUrl: posterUrl ?? this.posterUrl,
      mediaType: mediaType ?? this.mediaType,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      imdbId: imdbId ?? this.imdbId,
      platform: platform ?? this.platform,
      isPlayingNow: isPlayingNow ?? this.isPlayingNow,
    );
  }

  Map<String, dynamic> toJson() => {
        'streamUrl': streamUrl,
        'title': title,
        'positionInSeconds': positionInSeconds,
        'durationInSeconds': durationInSeconds,
        'profileId': profileId,
        'updatedAtEpochMs': updatedAtEpochMs,
        'deviceId': deviceId,
        'deviceName': deviceName,
        'posterUrl': posterUrl,
        'mediaType': mediaType,
        'seasonNumber': seasonNumber,
        'episodeNumber': episodeNumber,
        'imdbId': imdbId,
        'platform': platform,
        'isPlayingNow': isPlayingNow,
      };

  factory PlaybackSyncItem.fromJson(Map<String, dynamic> json) {
    return PlaybackSyncItem(
      streamUrl: json['streamUrl'] as String? ?? '',
      title: json['title'] as String? ?? 'Sin Título',
      positionInSeconds: (json['positionInSeconds'] as num?)?.toInt() ?? 0,
      durationInSeconds: (json['durationInSeconds'] as num?)?.toInt() ?? 0,
      profileId: json['profileId'] as String?,
      updatedAtEpochMs: (json['updatedAtEpochMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      deviceId: json['deviceId'] as String? ?? 'unknown-device',
      deviceName: json['deviceName'] as String? ?? 'Dispositivo Remoto',
      posterUrl: json['posterUrl'] as String?,
      mediaType: json['mediaType'] as String?,
      seasonNumber: (json['seasonNumber'] as num?)?.toInt(),
      episodeNumber: (json['episodeNumber'] as num?)?.toInt(),
      imdbId: json['imdbId'] as String?,
      platform: json['platform'] as String?,
      isPlayingNow: json['isPlayingNow'] as bool? ?? false,
    );
  }
}
