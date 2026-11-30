import 'package:flutter/foundation.dart';

enum SportsEventStateType { upcoming, live, finished, postponed }

enum SportsPeriod { firstHalf, halfTime, secondHalf, extraTime, penalties }

@immutable
class SportsEventStatus {
  final SportsEventStateType state;
  final SportsPeriod? period;
  final int? minute;
  final int? extraMinute;
  final DateTime? scheduledStartTime;
  final int? currentLap;
  final int? totalLaps;

  const SportsEventStatus._({
    required this.state,
    this.period,
    this.minute,
    this.extraMinute,
    this.scheduledStartTime,
    this.currentLap,
    this.totalLaps,
  });

  const SportsEventStatus.upcoming(DateTime scheduledStartTime)
      : this._(
          state: SportsEventStateType.upcoming,
          scheduledStartTime: scheduledStartTime,
        );

  const SportsEventStatus.live({
    SportsPeriod? period,
    int? minute,
    int? extraMinute,
  }) : this._(
          state: SportsEventStateType.live,
          period: period,
          minute: minute,
          extraMinute: extraMinute,
        );

  const SportsEventStatus.halfTime()
      : this._(
          state: SportsEventStateType.live,
          period: SportsPeriod.halfTime,
        );

  const SportsEventStatus.finished()
      : this._(state: SportsEventStateType.finished);

  const SportsEventStatus.postponed()
      : this._(state: SportsEventStateType.postponed);

  const SportsEventStatus.motorsportLive({
    required int currentLap,
    required int totalLaps,
  }) : this._(
          state: SportsEventStateType.live,
          currentLap: currentLap,
          totalLaps: totalLaps,
        );

  bool get isUpcoming => state == SportsEventStateType.upcoming;
  bool get isLive => state == SportsEventStateType.live;
  bool get isFinished => state == SportsEventStateType.finished;
  bool get isPostponed => state == SportsEventStateType.postponed;

  String get formattedDisplay {
    switch (state) {
      case SportsEventStateType.upcoming:
        if (scheduledStartTime != null) {
          final local = scheduledStartTime!.toLocal();
          final h = local.hour.toString().padLeft(2, '0');
          final m = local.minute.toString().padLeft(2, '0');
          return 'Próximo $h:$m';
        }
        return 'Próximo';
      case SportsEventStateType.live:
        if (period == SportsPeriod.halfTime) return 'HT';
        if (period == SportsPeriod.penalties) return 'PEN';
        if (currentLap != null && totalLaps != null) {
          return '$currentLap/$totalLaps';
        }
        if (minute != null) {
          if (extraMinute != null && extraMinute! > 0) {
            return '$minute+$extraMinute\'';
          }
          return '$minute\'';
        }
        return 'En Vivo';
      case SportsEventStateType.finished:
        return 'FT';
      case SportsEventStateType.postponed:
        return 'Aplazado';
    }
  }

  String? get formattedLapCounter {
    if (currentLap != null && totalLaps != null) {
      return '$currentLap/$totalLaps';
    }
    return null;
  }

  double get lapProgress {
    if (currentLap != null && totalLaps != null && totalLaps! > 0) {
      return (currentLap! / totalLaps!).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  SportsEventStatus copyWith({
    SportsEventStateType? state,
    SportsPeriod? period,
    int? minute,
    int? extraMinute,
    DateTime? scheduledStartTime,
    int? currentLap,
    int? totalLaps,
  }) {
    return SportsEventStatus._(
      state: state ?? this.state,
      period: period ?? this.period,
      minute: minute ?? this.minute,
      extraMinute: extraMinute ?? this.extraMinute,
      scheduledStartTime: scheduledStartTime ?? this.scheduledStartTime,
      currentLap: currentLap ?? this.currentLap,
      totalLaps: totalLaps ?? this.totalLaps,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SportsEventStatus &&
          runtimeType == other.runtimeType &&
          state == other.state &&
          period == other.period &&
          minute == other.minute &&
          extraMinute == other.extraMinute &&
          scheduledStartTime == other.scheduledStartTime &&
          currentLap == other.currentLap &&
          totalLaps == other.totalLaps;

  @override
  int get hashCode => Object.hash(
        state,
        period,
        minute,
        extraMinute,
        scheduledStartTime,
        currentLap,
        totalLaps,
      );
}
