/// Estados de reproducción remota en la pantalla receptora.
enum RemotePlayerStatus {
  idle,
  connecting,
  buffering,
  playing,
  paused,
  stopped,
  error,
}

/// Estado inmutable de reproducción remota transmitida hacia una pantalla externa.
class RemotePlaybackState {
  final RemotePlayerStatus status;
  final Duration currentPosition;
  final Duration totalDuration;
  final double volume; // 0.0 a 1.0
  final bool isMuted;
  final String? mediaUrl;
  final String? mediaTitle;
  final int syncLatencyMs;
  final DateTime lastSyncTimestamp;
  final String? errorMessage;

  const RemotePlaybackState({
    this.status = RemotePlayerStatus.idle,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    this.volume = 1.0,
    this.isMuted = false,
    this.mediaUrl,
    this.mediaTitle,
    this.syncLatencyMs = 0,
    required this.lastSyncTimestamp,
    this.errorMessage,
  });

  bool get isPlaying => status == RemotePlayerStatus.playing;
  bool get isPaused => status == RemotePlayerStatus.paused;
  bool get isBuffering => status == RemotePlayerStatus.buffering;
  bool get hasActiveMedia => mediaUrl != null && mediaUrl!.isNotEmpty;

  double get progressPercent {
    if (totalDuration.inMilliseconds <= 0) return 0.0;
    final percent = currentPosition.inMilliseconds / totalDuration.inMilliseconds;
    return percent.clamp(0.0, 1.0);
  }

  String get positionFormatted => _formatDuration(currentPosition);
  String get durationFormatted => _formatDuration(totalDuration);

  static String _formatDuration(Duration d) {
    if (d.inHours > 0) {
      final hours = d.inHours.toString().padLeft(2, '0');
      final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    }
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  RemotePlaybackState copyWith({
    RemotePlayerStatus? status,
    Duration? currentPosition,
    Duration? totalDuration,
    double? volume,
    bool? isMuted,
    String? mediaUrl,
    String? mediaTitle,
    int? syncLatencyMs,
    DateTime? lastSyncTimestamp,
    String? errorMessage,
  }) {
    return RemotePlaybackState(
      status: status ?? this.status,
      currentPosition: currentPosition ?? this.currentPosition,
      totalDuration: totalDuration ?? this.totalDuration,
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
      isMuted: isMuted ?? this.isMuted,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaTitle: mediaTitle ?? this.mediaTitle,
      syncLatencyMs: syncLatencyMs ?? this.syncLatencyMs,
      lastSyncTimestamp: lastSyncTimestamp ?? this.lastSyncTimestamp,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status.name,
        'currentPositionMs': currentPosition.inMilliseconds,
        'totalDurationMs': totalDuration.inMilliseconds,
        'volume': volume,
        'isMuted': isMuted,
        'mediaUrl': mediaUrl,
        'mediaTitle': mediaTitle,
        'syncLatencyMs': syncLatencyMs,
        'lastSyncTimestamp': lastSyncTimestamp.millisecondsSinceEpoch,
        'errorMessage': errorMessage,
      };

  factory RemotePlaybackState.fromJson(Map<String, dynamic> json) {
    return RemotePlaybackState(
      status: RemotePlayerStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RemotePlayerStatus.idle,
      ),
      currentPosition: Duration(milliseconds: (json['currentPositionMs'] as num?)?.toInt() ?? 0),
      totalDuration: Duration(milliseconds: (json['totalDurationMs'] as num?)?.toInt() ?? 0),
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      isMuted: json['isMuted'] as bool? ?? false,
      mediaUrl: json['mediaUrl'] as String?,
      mediaTitle: json['mediaTitle'] as String?,
      syncLatencyMs: (json['syncLatencyMs'] as num?)?.toInt() ?? 0,
      lastSyncTimestamp: json['lastSyncTimestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastSyncTimestamp'] as int)
          : DateTime.now(),
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RemotePlaybackState &&
          status == other.status &&
          currentPosition == other.currentPosition &&
          totalDuration == other.totalDuration &&
          volume == other.volume &&
          isMuted == other.isMuted &&
          mediaUrl == other.mediaUrl &&
          syncLatencyMs == other.syncLatencyMs;

  @override
  int get hashCode => Object.hash(
        status,
        currentPosition,
        totalDuration,
        volume,
        isMuted,
        mediaUrl,
        syncLatencyMs,
      );

  @override
  String toString() =>
      'RemotePlaybackState(status: $status, pos: $positionFormatted/$durationFormatted, vol: ${(volume * 100).round()}%, latency: ${syncLatencyMs}ms)';
}
