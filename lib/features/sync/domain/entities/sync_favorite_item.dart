import 'package:flutter/foundation.dart';

@immutable
class SyncFavoriteItem {
  final String channelId;
  final String name;
  final String streamUrl;
  final String? logoUrl;
  final String? category;
  final String? profileId;
  final bool isDeleted;
  final int updatedAtUtcMs;
  final String originDeviceId;

  const SyncFavoriteItem({
    required this.channelId,
    required this.name,
    required this.streamUrl,
    this.logoUrl,
    this.category,
    this.profileId,
    this.isDeleted = false,
    required this.updatedAtUtcMs,
    required this.originDeviceId,
  });

  SyncFavoriteItem copyWith({
    String? channelId,
    String? name,
    String? streamUrl,
    String? logoUrl,
    String? category,
    String? profileId,
    bool? isDeleted,
    int? updatedAtUtcMs,
    String? originDeviceId,
  }) {
    return SyncFavoriteItem(
      channelId: channelId ?? this.channelId,
      name: name ?? this.name,
      streamUrl: streamUrl ?? this.streamUrl,
      logoUrl: logoUrl ?? this.logoUrl,
      category: category ?? this.category,
      profileId: profileId ?? this.profileId,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAtUtcMs: updatedAtUtcMs ?? this.updatedAtUtcMs,
      originDeviceId: originDeviceId ?? this.originDeviceId,
    );
  }

  Map<String, dynamic> toJson() => {
        'channelId': channelId,
        'name': name,
        'streamUrl': streamUrl,
        'logoUrl': logoUrl,
        'category': category,
        'profileId': profileId,
        'isDeleted': isDeleted,
        'updatedAtUtcMs': updatedAtUtcMs,
        'originDeviceId': originDeviceId,
      };

  factory SyncFavoriteItem.fromJson(Map<String, dynamic> json) =>
      SyncFavoriteItem(
        channelId: json['channelId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        streamUrl: json['streamUrl'] as String? ?? '',
        logoUrl: json['logoUrl'] as String?,
        category: json['category'] as String?,
        profileId: json['profileId'] as String?,
        isDeleted: json['isDeleted'] == true,
        updatedAtUtcMs: (json['updatedAtUtcMs'] as num?)?.toInt() ?? 0,
        originDeviceId: json['originDeviceId'] as String? ?? 'unknown',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncFavoriteItem &&
          runtimeType == other.runtimeType &&
          channelId == other.channelId &&
          name == other.name &&
          streamUrl == other.streamUrl &&
          logoUrl == other.logoUrl &&
          category == other.category &&
          profileId == other.profileId &&
          isDeleted == other.isDeleted &&
          updatedAtUtcMs == other.updatedAtUtcMs &&
          originDeviceId == other.originDeviceId;

  @override
  int get hashCode => Object.hash(
        channelId,
        name,
        streamUrl,
        logoUrl,
        category,
        profileId,
        isDeleted,
        updatedAtUtcMs,
        originDeviceId,
      );
}
