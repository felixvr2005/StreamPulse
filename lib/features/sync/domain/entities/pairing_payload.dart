import 'dart:convert';
import 'package:flutter/foundation.dart';

@immutable
class PairingPayload {
  final int version;
  final String deviceId;
  final String deviceName;
  final List<String> localIps;
  final int port;
  final String pairingToken;
  final String publicKeyHex;
  final int expiresAtEpochMs;

  const PairingPayload({
    this.version = 1,
    required this.deviceId,
    required this.deviceName,
    required this.localIps,
    required this.port,
    required this.pairingToken,
    required this.publicKeyHex,
    required this.expiresAtEpochMs,
  });

  bool get isExpired =>
      DateTime.now().millisecondsSinceEpoch > expiresAtEpochMs;

  PairingPayload copyWith({
    int? version,
    String? deviceId,
    String? deviceName,
    List<String>? localIps,
    int? port,
    String? pairingToken,
    String? publicKeyHex,
    int? expiresAtEpochMs,
  }) {
    return PairingPayload(
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      localIps: localIps ?? this.localIps,
      port: port ?? this.port,
      pairingToken: pairingToken ?? this.pairingToken,
      publicKeyHex: publicKeyHex ?? this.publicKeyHex,
      expiresAtEpochMs: expiresAtEpochMs ?? this.expiresAtEpochMs,
    );
  }

  Map<String, dynamic> toMap() => {
        'v': version,
        'devId': deviceId,
        'name': deviceName,
        'ips': localIps,
        'port': port,
        'token': pairingToken,
        'pubKey': publicKeyHex,
        'exp': expiresAtEpochMs,
      };

  factory PairingPayload.fromMap(Map<String, dynamic> map) {
    return PairingPayload(
      version: (map['v'] as num?)?.toInt() ?? 1,
      deviceId: map['devId'] as String? ?? '',
      deviceName: map['name'] as String? ?? 'Dispositivo Remoto',
      localIps: (map['ips'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      port: (map['port'] as num?)?.toInt() ?? 7890,
      pairingToken: map['token'] as String? ?? '',
      publicKeyHex: map['pubKey'] as String? ?? '',
      expiresAtEpochMs: (map['exp'] as num?)?.toInt() ?? 0,
    );
  }

  String toQrString() {
    final encoded = base64Url.encode(utf8.encode(jsonEncode(toMap())));
    return 'streampulse://pair?d=$encoded';
  }

  static PairingPayload? tryParseQrString(String qrData) {
    try {
      final uri = Uri.parse(qrData);
      if (uri.scheme != 'streampulse' || uri.host != 'pair') return null;
      final rawParam = uri.queryParameters['d'];
      if (rawParam == null) return null;
      final decodedJson = jsonDecode(
        utf8.decode(base64Url.decode(rawParam)),
      ) as Map<String, dynamic>;
      return PairingPayload.fromMap(decodedJson);
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PairingPayload &&
          runtimeType == other.runtimeType &&
          version == other.version &&
          deviceId == other.deviceId &&
          deviceName == other.deviceName &&
          listEquals(localIps, other.localIps) &&
          port == other.port &&
          pairingToken == other.pairingToken &&
          publicKeyHex == other.publicKeyHex &&
          expiresAtEpochMs == other.expiresAtEpochMs;

  @override
  int get hashCode => Object.hash(
        version,
        deviceId,
        deviceName,
        Object.hashAll(localIps),
        port,
        pairingToken,
        publicKeyHex,
        expiresAtEpochMs,
      );
}
