import 'package:flutter/foundation.dart';

@immutable
class PlaybackRecoverySession {
  final String sessionId;
  final String streamUrl;
  final String title;
  final String currentScreen;
  final int positionInSeconds;
  final int durationInSeconds;
  final DateTime savedAt;
  final bool isCleanExit;
  final String? channelOrCategory;
  final String? posterUrl;
  final String? mediaId;
  final String? activeServer;
  final int? audioTrackIndex;
  final int? subtitleTrackIndex;
  final double playbackRate;

  const PlaybackRecoverySession({
    required this.sessionId,
    required this.streamUrl,
    required this.title,
    required this.currentScreen,
    required this.positionInSeconds,
    required this.durationInSeconds,
    required this.savedAt,
    this.isCleanExit = false,
    this.channelOrCategory,
    this.posterUrl,
    this.mediaId,
    this.activeServer,
    this.audioTrackIndex,
    this.subtitleTrackIndex,
    this.playbackRate = 1.0,
  });

  String get formattedPosition => _formatTime(positionInSeconds);

  String get formattedDuration => _formatTime(durationInSeconds);

  double get playbackFraction {
    if (durationInSeconds <= 0) return 0.0;
    if (positionInSeconds <= 0) return 0.0;
    return (positionInSeconds / durationInSeconds).clamp(0.0, 1.0);
  }

  double get progressPercentage => playbackFraction * 100.0;

  String get formattedProgress => '${progressPercentage.toInt()}%';

  static String _formatTime(int totalSeconds) {
    if (totalSeconds <= 0) return '00:00';
    final duration = Duration(seconds: totalSeconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      final hStr = hours.toString().padLeft(2, '0');
      return '$hStr:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  PlaybackRecoverySession copyWith({
    String? sessionId,
    String? streamUrl,
    String? title,
    String? currentScreen,
    int? positionInSeconds,
    int? durationInSeconds,
    DateTime? savedAt,
    bool? isCleanExit,
    String? channelOrCategory,
    String? posterUrl,
    String? mediaId,
    String? activeServer,
    int? audioTrackIndex,
    int? subtitleTrackIndex,
    bool clearSubtitleTrack = false,
    double? playbackRate,
  }) {
    return PlaybackRecoverySession(
      sessionId: sessionId ?? this.sessionId,
      streamUrl: streamUrl ?? this.streamUrl,
      title: title ?? this.title,
      currentScreen: currentScreen ?? this.currentScreen,
      positionInSeconds: positionInSeconds ?? this.positionInSeconds,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      savedAt: savedAt ?? this.savedAt,
      isCleanExit: isCleanExit ?? this.isCleanExit,
      channelOrCategory: channelOrCategory ?? this.channelOrCategory,
      posterUrl: posterUrl ?? this.posterUrl,
      mediaId: mediaId ?? this.mediaId,
      activeServer: activeServer ?? this.activeServer,
      audioTrackIndex: audioTrackIndex ?? this.audioTrackIndex,
      subtitleTrackIndex: clearSubtitleTrack
          ? null
          : (subtitleTrackIndex ?? this.subtitleTrackIndex),
      playbackRate: playbackRate ?? this.playbackRate,
    );
  }

  static String sanitizeStreamUrl(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.userInfo.isNotEmpty) {
        return uri.replace(userInfo: '***:***').toString();
      }
    } catch (_) {}
    return url;
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'streamUrl': sanitizeStreamUrl(streamUrl),
      'title': title,
      'currentScreen': currentScreen,
      'positionInSeconds': positionInSeconds,
      'durationInSeconds': durationInSeconds,
      'savedAt': savedAt.toIso8601String(),
      'isCleanExit': isCleanExit,
      'channelOrCategory': channelOrCategory,
      'posterUrl': posterUrl,
      'mediaId': mediaId,
      'activeServer': activeServer,
      'audioTrackIndex': audioTrackIndex,
      'subtitleTrackIndex': subtitleTrackIndex,
      'playbackRate': playbackRate,
    };
  }

  factory PlaybackRecoverySession.fromJson(Map<String, dynamic> json) {
    int parseSafeInt(dynamic val, [int fallback = 0]) {
      if (val is int) return val;
      if (val is num) return val.toInt();
      if (val is String) {
        final parsed = double.tryParse(val);
        if (parsed != null) return parsed.toInt();
      }
      return fallback;
    }

    double parseSafeDouble(dynamic val, [double fallback = 1.0]) {
      if (val is double) return val;
      if (val is num) return val.toDouble();
      if (val is String) {
        final parsed = double.tryParse(val);
        if (parsed != null) return parsed;
      }
      return fallback;
    }

    int? parseSafeNullableInt(dynamic val) {
      if (val is int) return val;
      if (val is num) return val.toInt();
      if (val is String) {
        return int.tryParse(val) ?? double.tryParse(val)?.toInt();
      }
      return null;
    }

    DateTime parseSafeDate(dynamic val) {
      if (val is DateTime) return val;
      if (val is String) {
        final parsed = DateTime.tryParse(val);
        if (parsed != null) return parsed;
      }
      return DateTime.now();
    }

    return PlaybackRecoverySession(
      sessionId: (json['sessionId'] as String?) ?? '',
      streamUrl: (json['streamUrl'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      currentScreen: (json['currentScreen'] as String?) ?? 'player',
      positionInSeconds: parseSafeInt(json['positionInSeconds'], 0),
      durationInSeconds: parseSafeInt(json['durationInSeconds'], 0),
      savedAt: parseSafeDate(json['savedAt']),
      isCleanExit: (json['isCleanExit'] as bool?) ?? false,
      channelOrCategory: json['channelOrCategory'] as String?,
      posterUrl: json['posterUrl'] as String?,
      mediaId: json['mediaId'] as String?,
      activeServer: json['activeServer'] as String?,
      audioTrackIndex: parseSafeNullableInt(json['audioTrackIndex']),
      subtitleTrackIndex: parseSafeNullableInt(json['subtitleTrackIndex']),
      playbackRate: parseSafeDouble(json['playbackRate'], 1.0),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackRecoverySession &&
          runtimeType == other.runtimeType &&
          sessionId == other.sessionId &&
          streamUrl == other.streamUrl &&
          title == other.title &&
          currentScreen == other.currentScreen &&
          positionInSeconds == other.positionInSeconds &&
          durationInSeconds == other.durationInSeconds &&
          savedAt == other.savedAt &&
          isCleanExit == other.isCleanExit &&
          channelOrCategory == other.channelOrCategory &&
          posterUrl == other.posterUrl &&
          mediaId == other.mediaId &&
          activeServer == other.activeServer &&
          audioTrackIndex == other.audioTrackIndex &&
          subtitleTrackIndex == other.subtitleTrackIndex &&
          playbackRate == other.playbackRate;

  @override
  int get hashCode => Object.hashAll([
        sessionId,
        streamUrl,
        title,
        currentScreen,
        positionInSeconds,
        durationInSeconds,
        savedAt,
        isCleanExit,
        channelOrCategory,
        posterUrl,
        mediaId,
        activeServer,
        audioTrackIndex,
        subtitleTrackIndex,
        playbackRate,
      ]);
}
