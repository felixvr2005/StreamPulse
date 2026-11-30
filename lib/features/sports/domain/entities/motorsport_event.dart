import 'package:flutter/foundation.dart';
import 'camera_feed_entity.dart';
import 'sports_competition.dart';

enum MotorsportSessionType {
  fp1,
  fp2,
  fp3,
  sprintQualy,
  sprint,
  qualifying,
  race,
}

@immutable
class MotorsportSession {
  final String id;
  final String name;
  final MotorsportSessionType type;
  final DateTime startTime;
  final DateTime? endTime;
  final int? totalLaps;
  final List<CameraFeedEntity> cameraFeeds;
  final bool isLive;
  final bool isFinished;

  const MotorsportSession({
    required this.id,
    required this.name,
    required this.type,
    required this.startTime,
    this.endTime,
    this.totalLaps,
    this.cameraFeeds = const [],
    this.isLive = false,
    this.isFinished = false,
  });

  MotorsportSession copyWith({
    String? id,
    String? name,
    MotorsportSessionType? type,
    DateTime? startTime,
    DateTime? endTime,
    int? totalLaps,
    List<CameraFeedEntity>? cameraFeeds,
    bool? isLive,
    bool? isFinished,
  }) {
    return MotorsportSession(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalLaps: totalLaps ?? this.totalLaps,
      cameraFeeds: cameraFeeds ?? this.cameraFeeds,
      isLive: isLive ?? this.isLive,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotorsportSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          totalLaps == other.totalLaps &&
          isLive == other.isLive &&
          isFinished == other.isFinished &&
          listEquals(cameraFeeds, other.cameraFeeds);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        type,
        startTime,
        endTime,
        totalLaps,
        isLive,
        isFinished,
      );
}

@immutable
class MotorsportEvent {
  final String id;
  final String name;
  final SportsCompetition competition;
  final String circuitName;
  final String country;
  final String countryFlag;
  final List<MotorsportSession> sessions;
  final int? totalLaps;

  const MotorsportEvent({
    required this.id,
    required this.name,
    required this.competition,
    required this.circuitName,
    required this.country,
    required this.countryFlag,
    required this.sessions,
    this.totalLaps,
  });

  bool get isLive => sessions.any((s) => s.isLive);

  MotorsportSession? get currentSession {
    for (final s in sessions) {
      if (s.isLive) return s;
    }
    return null;
  }

  MotorsportSession? get nextSession {
    for (final s in sessions) {
      if (!s.isFinished && !s.isLive) return s;
    }
    return null;
  }

  MotorsportSession? get currentOrNextSession {
    return currentSession ?? nextSession ?? (sessions.isNotEmpty ? sessions.last : null);
  }

  MotorsportEvent copyWith({
    String? id,
    String? name,
    SportsCompetition? competition,
    String? circuitName,
    String? country,
    String? countryFlag,
    List<MotorsportSession>? sessions,
    int? totalLaps,
  }) {
    return MotorsportEvent(
      id: id ?? this.id,
      name: name ?? this.name,
      competition: competition ?? this.competition,
      circuitName: circuitName ?? this.circuitName,
      country: country ?? this.country,
      countryFlag: countryFlag ?? this.countryFlag,
      sessions: sessions ?? this.sessions,
      totalLaps: totalLaps ?? this.totalLaps,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotorsportEvent &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          competition == other.competition &&
          circuitName == other.circuitName &&
          country == other.country &&
          countryFlag == other.countryFlag &&
          totalLaps == other.totalLaps &&
          listEquals(sessions, other.sessions);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        competition,
        circuitName,
        country,
        countryFlag,
        totalLaps,
      );
}
