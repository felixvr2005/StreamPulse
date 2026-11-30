import 'dart:io';

enum DeviceType {
  mobile,
  tablet,
  desktop,
  tv,
  unknown;

  static DeviceType fromPlatform() {
    if (Platform.isAndroid || Platform.isIOS) {
      return DeviceType.mobile;
    }
    if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
      return DeviceType.desktop;
    }
    return DeviceType.unknown;
  }
}

class SyncDevice {
  final String id;
  final String name;
  final DeviceType type;
  final String platform;
  final DateTime lastSeen;
  final bool isCurrentDevice;

  const SyncDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.platform,
    required this.lastSeen,
    this.isCurrentDevice = false,
  });

  SyncDevice copyWith({
    String? id,
    String? name,
    DeviceType? type,
    String? platform,
    DateTime? lastSeen,
    bool? isCurrentDevice,
  }) {
    return SyncDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      platform: platform ?? this.platform,
      lastSeen: lastSeen ?? this.lastSeen,
      isCurrentDevice: isCurrentDevice ?? this.isCurrentDevice,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'platform': platform,
        'lastSeen': lastSeen.toIso8601String(),
      };

  factory SyncDevice.fromJson(Map<String, dynamic> json, {bool isCurrentDevice = false}) {
    return SyncDevice(
      id: json['id'] as String? ?? 'unknown-device',
      name: json['name'] as String? ?? 'Dispositivo Desconocido',
      type: DeviceType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => DeviceType.unknown,
      ),
      platform: json['platform'] as String? ?? Platform.operatingSystem,
      lastSeen: DateTime.tryParse(json['lastSeen'] as String? ?? '') ?? DateTime.now(),
      isCurrentDevice: isCurrentDevice,
    );
  }
}
