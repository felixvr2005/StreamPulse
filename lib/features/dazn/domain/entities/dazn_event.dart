import 'package:flutter/foundation.dart';
import 'dazn_category.dart';
import 'dazn_event_status.dart';

@immutable
class DaznEvent {
  final String id;
  final String title;
  final String competition;
  final String? subtitle;
  final DaznCategory category;
  final DateTime startTime;
  final DateTime? endTime;
  final DaznEventStatus status;
  final String? channelCallsign;
  final String? thumbnailUrl;
  final String? bannerUrl;

  const DaznEvent({
    required this.id,
    required this.title,
    required this.competition,
    this.subtitle,
    required this.category,
    required this.startTime,
    this.endTime,
    this.status = DaznEventStatus.upcoming,
    this.channelCallsign,
    this.thumbnailUrl,
    this.bannerUrl,
  });

  bool get isLive => status == DaznEventStatus.live;
  bool get isUpcoming => status == DaznEventStatus.upcoming;
  bool get isOnDemand => status == DaznEventStatus.onDemand;

  bool get hasStarted => DateTime.now().isAfter(startTime);

  Duration get timeUntilStart {
    final diff = startTime.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  DaznEvent copyWith({
    String? id,
    String? title,
    String? competition,
    String? subtitle,
    DaznCategory? category,
    DateTime? startTime,
    DateTime? endTime,
    DaznEventStatus? status,
    String? channelCallsign,
    String? thumbnailUrl,
    String? bannerUrl,
  }) {
    return DaznEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      competition: competition ?? this.competition,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      channelCallsign: channelCallsign ?? this.channelCallsign,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DaznEvent &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          competition == other.competition &&
          subtitle == other.subtitle &&
          category == other.category &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          status == other.status &&
          channelCallsign == other.channelCallsign &&
          thumbnailUrl == other.thumbnailUrl &&
          bannerUrl == other.bannerUrl;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        competition,
        subtitle,
        category,
        startTime,
        endTime,
        status,
        channelCallsign,
        thumbnailUrl,
        bannerUrl,
      );
}
