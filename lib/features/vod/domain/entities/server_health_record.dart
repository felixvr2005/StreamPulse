import 'package:flutter/foundation.dart';

/// Registro inmutable del estado de salud de un servidor de streaming VOD.
@immutable
class ServerHealthRecord {
  final String serverKey;
  final int consecutiveFailures;
  final DateTime? openUntil;

  const ServerHealthRecord({
    required this.serverKey,
    this.consecutiveFailures = 0,
    this.openUntil,
  });

  /// Determina si el circuito está abierto (servidor temporalmente degradado).
  bool get isOpen {
    if (openUntil == null) return false;
    return DateTime.now().isBefore(openUntil!);
  }

  ServerHealthRecord copyWith({
    String? serverKey,
    int? consecutiveFailures,
    DateTime? openUntil,
    bool clearOpenUntil = false,
  }) {
    return ServerHealthRecord(
      serverKey: serverKey ?? this.serverKey,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      openUntil: clearOpenUntil ? null : (openUntil ?? this.openUntil),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServerHealthRecord &&
          runtimeType == other.runtimeType &&
          serverKey == other.serverKey &&
          consecutiveFailures == other.consecutiveFailures &&
          openUntil == other.openUntil;

  @override
  int get hashCode => Object.hash(serverKey, consecutiveFailures, openUntil);
}
