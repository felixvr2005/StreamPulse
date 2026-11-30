enum SyncEventType {
  playbackUpdate,
  favoriteToggle,
  fullSnapshotRequest,
  fullSnapshotResponse,
  deviceAnnounce,
  heartbeat,
  unknown;

  static SyncEventType fromString(String val) {
    return SyncEventType.values.firstWhere(
      (e) => e.name == val,
      orElse: () => SyncEventType.unknown,
    );
  }
}

class SyncEvent {
  final SyncEventType type;
  final String senderDeviceId;
  final String senderDeviceName;
  final int timestampEpochMs;
  final String? profileId;
  final Map<String, dynamic> payload;

  const SyncEvent({
    required this.type,
    required this.senderDeviceId,
    required this.senderDeviceName,
    required this.timestampEpochMs,
    this.profileId,
    required this.payload,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'senderDeviceId': senderDeviceId,
        'senderDeviceName': senderDeviceName,
        'timestampEpochMs': timestampEpochMs,
        'profileId': profileId,
        'payload': payload,
      };

  factory SyncEvent.fromJson(Map<String, dynamic> json) {
    return SyncEvent(
      type: SyncEventType.fromString(json['type'] as String? ?? ''),
      senderDeviceId: json['senderDeviceId'] as String? ?? 'unknown-sender',
      senderDeviceName: json['senderDeviceName'] as String? ?? 'Dispositivo',
      timestampEpochMs: (json['timestampEpochMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      profileId: json['profileId'] as String?,
      payload: json['payload'] is Map ? Map<String, dynamic>.from(json['payload'] as Map) : {},
    );
  }
}
