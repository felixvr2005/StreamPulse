import 'dart:math' as math;
import 'package:flutter/foundation.dart';

import '../../../../core/image/domain/services/media_artwork_resolver.dart';
import '../../data/models/watch_progress.dart';
import '../../../sync/domain/entities/playback_sync_item.dart';

/// Constante de umbral milimétrico de completitud (98.0%).
/// Si un contenido se reproduce hasta el 98% o más, se considera completado
/// y se reubica automáticamente al final o se oculta según la configuración.
const double kCompletionThreshold = 0.98;

/// Mínimo de segundos de reproducción activa requeridos para considerar
/// un contenido en la lista de continuar viendo (evita aperturas accidentales).
const int kMinActivePositionSeconds = 5;

/// Modo de filtrado para contenidos completados (>= 98%) en la lista de continuar viendo.
enum ContinueWatchingFilter {
  /// Mueve los contenidos completados automáticamente al final de la lista,
  /// permitiendo que el usuario los reanude o vuelva a ver sin obstaculizar los activos.
  moveToEnd,

  /// Oculta completamente los contenidos completados de la lista de continuar viendo.
  hideCompleted,
}

/// Value Object inmutable que modela el progreso de visualización de alta precisión
/// para películas, series, episodios y directos en StreamPulse.
@immutable
class ContinueWatchingItem {
  final String streamUrl;
  final String title;
  final int positionInSeconds;
  final int durationInSeconds;
  final DateTime updatedAt;
  final String? posterUrl;
  final String? profileId;
  final String? mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final String? episodeTitle;

  const ContinueWatchingItem({
    required this.streamUrl,
    required this.title,
    required this.positionInSeconds,
    required this.durationInSeconds,
    required this.updatedAt,
    this.posterUrl,
    this.profileId,
    this.mediaType,
    this.seasonNumber,
    this.episodeNumber,
    this.episodeTitle,
  });

  /// Fracción de progreso de visualización en el rango [0.0, 1.0].
  /// Retorna 0.0 si la duración o posición no son válidas.
  double get progressFraction {
    if (durationInSeconds <= 0 || positionInSeconds <= 0) return 0.0;
    return (positionInSeconds / durationInSeconds).clamp(0.0, 1.0);
  }

  /// Porcentaje entero de progreso en el rango [0, 100].
  int get progressPercentage {
    return (progressFraction * 100).round().clamp(0, 100);
  }

  /// Indica si el contenido ha sido completado según el umbral milimétrico del 98%.
  bool get isCompleted => progressFraction >= kCompletionThreshold;

  /// Segundos restantes de reproducción, con límite mínimo en 0.
  int get remainingSeconds {
    if (durationInSeconds <= positionInSeconds) return 0;
    return math.max(0, durationInSeconds - positionInSeconds);
  }

  /// Formato legible del tiempo restante ("Quedan 14 min", "Queda 1h 15m", "Completado").
  String get formattedRemaining {
    if (isCompleted) return 'Completado';

    final rem = remainingSeconds;
    if (rem >= 3600) {
      final h = rem ~/ 3600;
      final m = (rem % 3600) ~/ 60;
      final prefix = h == 1 ? 'Queda 1h' : 'Quedan ${h}h';
      return m > 0 ? '$prefix ${m}m' : prefix;
    }
    if (rem >= 60) {
      final m = rem ~/ 60;
      return m == 1 ? 'Queda 1 min' : 'Quedan $m min';
    }
    return 'Queda < 1 min';
  }

  /// Posición formateada en HH:MM:SS (si horas > 0) o MM:SS.
  String get formattedPosition {
    final h = positionInSeconds ~/ 3600;
    final m = (positionInSeconds % 3600) ~/ 60;
    final s = positionInSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// Duración formateada en HH:MM:SS (si horas > 0) o MM:SS.
  String get formattedDuration {
    final h = durationInSeconds ~/ 3600;
    final m = (durationInSeconds % 3600) ~/ 60;
    final s = durationInSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  ContinueWatchingItem copyWith({
    String? streamUrl,
    String? title,
    int? positionInSeconds,
    int? durationInSeconds,
    DateTime? updatedAt,
    String? posterUrl,
    String? profileId,
    String? mediaType,
    int? seasonNumber,
    int? episodeNumber,
    String? episodeTitle,
  }) {
    return ContinueWatchingItem(
      streamUrl: streamUrl ?? this.streamUrl,
      title: title ?? this.title,
      positionInSeconds: positionInSeconds ?? this.positionInSeconds,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
      posterUrl: posterUrl ?? this.posterUrl,
      profileId: profileId ?? this.profileId,
      mediaType: mediaType ?? this.mediaType,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      episodeTitle: episodeTitle ?? this.episodeTitle,
    );
  }

  Map<String, dynamic> toJson() => {
        'streamUrl': streamUrl,
        'title': title,
        'positionInSeconds': positionInSeconds,
        'durationInSeconds': durationInSeconds,
        'updatedAt': updatedAt.toIso8601String(),
        'posterUrl': posterUrl,
        'profileId': profileId,
        'mediaType': mediaType,
        'seasonNumber': seasonNumber,
        'episodeNumber': episodeNumber,
        'episodeTitle': episodeTitle,
      };

  factory ContinueWatchingItem.fromJson(Map<String, dynamic> json) =>
      ContinueWatchingItem(
        streamUrl: json['streamUrl'] as String? ?? '',
        title: json['title'] as String? ?? '',
        positionInSeconds: (json['positionInSeconds'] as num?)?.toInt() ?? 0,
        durationInSeconds: (json['durationInSeconds'] as num?)?.toInt() ?? 0,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        posterUrl: json['posterUrl'] as String?,
        profileId: json['profileId'] as String?,
        mediaType: json['mediaType'] as String?,
        seasonNumber: (json['seasonNumber'] as num?)?.toInt(),
        episodeNumber: (json['episodeNumber'] as num?)?.toInt(),
        episodeTitle: json['episodeTitle'] as String?,
      );

  factory ContinueWatchingItem.fromWatchProgress(WatchProgress progress) =>
      ContinueWatchingItem(
        streamUrl: progress.streamUrl,
        title: progress.title,
        positionInSeconds: progress.positionInSeconds,
        durationInSeconds: progress.durationInSeconds,
        updatedAt: progress.updatedAt,
        posterUrl: MediaArtworkResolver.resolveArtwork(title: progress.title),
        profileId: progress.profileId,
      );

  factory ContinueWatchingItem.fromPlaybackSyncItem(PlaybackSyncItem item) =>
      ContinueWatchingItem(
        streamUrl: item.streamUrl,
        title: item.title,
        positionInSeconds: item.positionInSeconds,
        durationInSeconds: item.durationInSeconds,
        updatedAt: item.updatedAt,
        posterUrl: MediaArtworkResolver.resolveArtwork(
          title: item.title,
          currentUrl: item.posterUrl,
        ),
        profileId: item.profileId,
        mediaType: item.mediaType,
        seasonNumber: item.seasonNumber,
        episodeNumber: item.episodeNumber,
      );

  PlaybackSyncItem toPlaybackSyncItem({
    required String deviceId,
    required String deviceName,
    bool isPlayingNow = false,
  }) =>
      PlaybackSyncItem(
        streamUrl: streamUrl,
        title: title,
        positionInSeconds: positionInSeconds,
        durationInSeconds: durationInSeconds,
        profileId: profileId,
        updatedAtEpochMs: updatedAt.millisecondsSinceEpoch,
        deviceId: deviceId,
        deviceName: deviceName,
        posterUrl: posterUrl,
        mediaType: mediaType,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
        isPlayingNow: isPlayingNow,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContinueWatchingItem &&
          runtimeType == other.runtimeType &&
          streamUrl == other.streamUrl &&
          title == other.title &&
          positionInSeconds == other.positionInSeconds &&
          durationInSeconds == other.durationInSeconds &&
          updatedAt == other.updatedAt &&
          posterUrl == other.posterUrl &&
          profileId == other.profileId &&
          mediaType == other.mediaType &&
          seasonNumber == other.seasonNumber &&
          episodeNumber == other.episodeNumber &&
          episodeTitle == other.episodeTitle;

  @override
  int get hashCode =>
      streamUrl.hashCode ^
      title.hashCode ^
      positionInSeconds.hashCode ^
      durationInSeconds.hashCode ^
      updatedAt.hashCode ^
      posterUrl.hashCode ^
      profileId.hashCode ^
      mediaType.hashCode ^
      seasonNumber.hashCode ^
      episodeNumber.hashCode ^
      episodeTitle.hashCode;

  @override
  String toString() =>
      'ContinueWatchingItem(title: $title, position: $formattedPosition / $formattedDuration ($progressPercentage%), completed: $isCompleted)';
}
