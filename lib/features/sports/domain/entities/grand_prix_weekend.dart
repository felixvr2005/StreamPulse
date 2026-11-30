import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';

@immutable
class GpSession {
  final String name; // ej: "Clasificación", "Carrera", "Libres 2"
  final DateTime startTime;
  final List<StreamSource> cameraFeeds; // Principal, Onboard, Telemetría

  const GpSession({
    required this.name,
    required this.startTime,
    this.cameraFeeds = const [],
  });

  bool get isLive {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(startTime.add(const Duration(hours: 2)));
  }
}

@immutable
class GrandPrixWeekend {
  final String id;
  final String name; // ej: "Gran Premio de España"
  final String category; // "Fórmula 1" o "MotoGP"
  final String circuitName;
  final String countryFlag;
  final String? circuitLayoutUrl;
  final List<GpSession> sessions;

  const GrandPrixWeekend({
    required this.id,
    required this.name,
    required this.category,
    required this.circuitName,
    required this.countryFlag,
    this.circuitLayoutUrl,
    required this.sessions,
  });

  /// Obtiene la siguiente sesión o la que se está disputando en este momento
  GpSession? get currentOrNextSession {
    final now = DateTime.now();
    for (final s in sessions) {
      if (s.isLive || s.startTime.isAfter(now)) {
        return s;
      }
    }
    return sessions.lastOrNull;
  }
}
