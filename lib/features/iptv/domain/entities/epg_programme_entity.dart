import 'package:flutter/foundation.dart';

@immutable
class EpgProgrammeEntity {
  final String channelId;
  final String title;
  final String? description;
  final DateTime start;
  final DateTime stop;
  final String? category;
  final String? iconUrl;

  const EpgProgrammeEntity({
    required this.channelId,
    required this.title,
    this.description,
    required this.start,
    required this.stop,
    this.category,
    this.iconUrl,
  });

  /// Indica si el programa se está emitiendo en este momento
  bool get isLiveNow {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(stop);
  }

  /// Progreso de la emisión actual entre 0.0 (inicio) y 1.0 (finalizado)
  double get progress {
    final now = DateTime.now();
    if (now.isBefore(start)) return 0.0;
    if (now.isAfter(stop)) return 1.0;
    final totalDuration = stop.difference(start).inMilliseconds;
    if (totalDuration <= 0) return 1.0;
    final elapsed = now.difference(start).inMilliseconds;
    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }

  /// Minutos restantes del programa
  int get remainingMinutes {
    final now = DateTime.now();
    if (now.isAfter(stop)) return 0;
    return stop.difference(now).inMinutes;
  }

  /// Cadena con el rango horario local (ej. 15:30 - 17:15)
  String get formattedTimeRange {
    final startLocal = start.toLocal();
    final stopLocal = stop.toLocal();
    final startStr =
        '${startLocal.hour.toString().padLeft(2, '0')}:${startLocal.minute.toString().padLeft(2, '0')}';
    final stopStr =
        '${stopLocal.hour.toString().padLeft(2, '0')}:${stopLocal.minute.toString().padLeft(2, '0')}';
    return '$startStr - $stopStr';
  }

  EpgProgrammeEntity copyWith({
    String? channelId,
    String? title,
    String? description,
    DateTime? start,
    DateTime? stop,
    String? category,
    String? iconUrl,
  }) {
    return EpgProgrammeEntity(
      channelId: channelId ?? this.channelId,
      title: title ?? this.title,
      description: description ?? this.description,
      start: start ?? this.start,
      stop: stop ?? this.stop,
      category: category ?? this.category,
      iconUrl: iconUrl ?? this.iconUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channelId': channelId,
      'title': title,
      'description': description,
      'start': start.toIso8601String(),
      'stop': stop.toIso8601String(),
      'category': category,
      'iconUrl': iconUrl,
    };
  }

  factory EpgProgrammeEntity.fromJson(Map<String, dynamic> json) {
    return EpgProgrammeEntity(
      channelId: json['channelId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      start: DateTime.parse(json['start'] as String),
      stop: DateTime.parse(json['stop'] as String),
      category: json['category'] as String?,
      iconUrl: json['iconUrl'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EpgProgrammeEntity &&
          runtimeType == other.runtimeType &&
          channelId == other.channelId &&
          title == other.title &&
          start == other.start &&
          stop == other.stop;

  @override
  int get hashCode =>
      channelId.hashCode ^ title.hashCode ^ start.hashCode ^ stop.hashCode;

  @override
  String toString() {
    return 'EpgProgrammeEntity(title: $title, channel: $channelId, start: $start, stop: $stop)';
  }
}
