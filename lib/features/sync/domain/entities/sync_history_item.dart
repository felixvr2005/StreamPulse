import 'package:flutter/foundation.dart';

@immutable
class SyncHistoryItem {
  final String historyId;
  final String streamUrl;
  final String title;
  final String? category;
  final String? posterUrl;
  final int watchedAtUtcMs;
  final int positionInSeconds;
  final int durationInSeconds;
  final String? profileId;
  final bool isDeleted;
  final String originDeviceId;

  const SyncHistoryItem({
    required this.historyId,
    required this.streamUrl,
    required this.title,
    this.category,
    this.posterUrl,
    required this.watchedAtUtcMs,
    required this.positionInSeconds,
    required this.durationInSeconds,
    this.profileId,
    this.isDeleted = false,
    required this.originDeviceId,
  });

  SyncHistoryItem copyWith({
    String? historyId,
    String? streamUrl,
    String? title,
    String? category,
    String? posterUrl,
    int? watchedAtUtcMs,
    int? positionInSeconds,
    int? durationInSeconds,
    String? profileId,
    bool? isDeleted,
    String? originDeviceId,
  }) {
    return SyncHistoryItem(
      historyId: historyId ?? this.historyId,
      streamUrl: streamUrl ?? this.streamUrl,
      title: title ?? this.title,
      category: category ?? this.category,
      posterUrl: posterUrl ?? this.posterUrl,
      watchedAtUtcMs: watchedAtUtcMs ?? this.watchedAtUtcMs,
      positionInSeconds: positionInSeconds ?? this.positionInSeconds,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      profileId: profileId ?? this.profileId,
      isDeleted: isDeleted ?? this.isDeleted,
      originDeviceId: originDeviceId ?? this.originDeviceId,
    );
  }

  Map<String, dynamic> toJson() => {
        'historyId': historyId,
        'streamUrl': streamUrl,
        'title': title,
        'category': category,
        'posterUrl': posterUrl,
        'watchedAtUtcMs': watchedAtUtcMs,
        'positionInSeconds': positionInSeconds,
        'durationInSeconds': durationInSeconds,
        'profileId': profileId,
        'isDeleted': isDeleted,
        'originDeviceId': originDeviceId,
      };

  factory SyncHistoryItem.fromJson(Map<String, dynamic> json) =>
      SyncHistoryItem(
        historyId: json['historyId'] as String? ?? '',
        streamUrl: json['streamUrl'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String?,
        posterUrl: json['posterUrl'] as String?,
        watchedAtUtcMs: (json['watchedAtUtcMs'] as num?)?.toInt() ?? 0,
        positionInSeconds: (json['positionInSeconds'] as num?)?.toInt() ?? 0,
        durationInSeconds: (json['durationInSeconds'] as num?)?.toInt() ?? 0,
        profileId: json['profileId'] as String?,
        isDeleted: json['isDeleted'] == true,
        originDeviceId: json['originDeviceId'] as String? ?? 'unknown',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncHistoryItem &&
          runtimeType == other.runtimeType &&
          historyId == other.historyId &&
          streamUrl == other.streamUrl &&
          title == other.title &&
          category == other.category &&
          posterUrl == other.posterUrl &&
          watchedAtUtcMs == other.watchedAtUtcMs &&
          positionInSeconds == other.positionInSeconds &&
          durationInSeconds == other.durationInSeconds &&
          profileId == other.profileId &&
          isDeleted == other.isDeleted &&
          originDeviceId == other.originDeviceId;

  @override
  int get hashCode => Object.hash(
        historyId,
        streamUrl,
        title,
        category,
        posterUrl,
        watchedAtUtcMs,
        positionInSeconds,
        durationInSeconds,
        profileId,
        isDeleted,
        originDeviceId,
      );
}
