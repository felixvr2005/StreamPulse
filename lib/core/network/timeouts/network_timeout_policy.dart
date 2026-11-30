import 'package:flutter/foundation.dart';

@immutable
class NetworkTimeoutPolicy {
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;

  const NetworkTimeoutPolicy({
    required this.connectTimeout,
    required this.sendTimeout,
    required this.receiveTimeout,
  });

  /// Timeout agresivo (3s - 5s) para APIs REST rápidas (TMDB, perfiles, etc.)
  static const NetworkTimeoutPolicy api = NetworkTimeoutPolicy(
    connectTimeout: Duration(seconds: 3),
    sendTimeout: Duration(seconds: 3),
    receiveTimeout: Duration(seconds: 5),
  );

  /// Timeout moderado para listas IPTV M3U de tamaño mediano/grande
  static const NetworkTimeoutPolicy iptvPlaylist = NetworkTimeoutPolicy(
    connectTimeout: Duration(seconds: 10),
    sendTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 60),
  );

  /// Timeout extendido para guías EPG XMLTV pesadas (50MB+ o conexiones lentas)
  static const NetworkTimeoutPolicy epgXml = NetworkTimeoutPolicy(
    connectTimeout: Duration(seconds: 15),
    sendTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 120),
  );

  /// Timeout de sondeo rápido para verificar disponibilidad de streams
  static const NetworkTimeoutPolicy streamProbe = NetworkTimeoutPolicy(
    connectTimeout: Duration(seconds: 4),
    sendTimeout: Duration(seconds: 4),
    receiveTimeout: Duration(seconds: 8),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetworkTimeoutPolicy &&
          runtimeType == other.runtimeType &&
          connectTimeout == other.connectTimeout &&
          sendTimeout == other.sendTimeout &&
          receiveTimeout == other.receiveTimeout;

  @override
  int get hashCode => Object.hash(connectTimeout, sendTimeout, receiveTimeout);
}
