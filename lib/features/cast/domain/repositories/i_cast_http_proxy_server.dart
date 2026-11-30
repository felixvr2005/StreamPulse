import 'package:flutter/foundation.dart';
import '../../../../core/network/header_profile.dart';

@immutable
class ProxyStreamSession {
  final String sessionId;
  final String originalUrl;
  final HeaderProfile headerProfile;
  final DateTime createdAt;
  final String? customContentType;

  const ProxyStreamSession({
    required this.sessionId,
    required this.originalUrl,
    required this.headerProfile,
    required this.createdAt,
    this.customContentType,
  });

  ProxyStreamSession copyWith({
    String? sessionId,
    String? originalUrl,
    HeaderProfile? headerProfile,
    DateTime? createdAt,
    String? customContentType,
  }) {
    return ProxyStreamSession(
      sessionId: sessionId ?? this.sessionId,
      originalUrl: originalUrl ?? this.originalUrl,
      headerProfile: headerProfile ?? this.headerProfile,
      createdAt: createdAt ?? this.createdAt,
      customContentType: customContentType ?? this.customContentType,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProxyStreamSession &&
          runtimeType == other.runtimeType &&
          sessionId == other.sessionId &&
          originalUrl == other.originalUrl &&
          headerProfile == other.headerProfile &&
          createdAt == other.createdAt &&
          customContentType == other.customContentType;

  @override
  int get hashCode => Object.hash(
        sessionId,
        originalUrl,
        headerProfile,
        createdAt,
        customContentType,
      );
}

abstract class ICastHttpProxyServer {
  bool get isRunning;
  int? get activePort;
  String? get serverBaseUrl;

  Future<bool> start({int preferredPort = 8554});
  Future<void> stop();
  Future<String> registerStream({
    required String originalUrl,
    required HeaderProfile headerProfile,
    String? customContentType,
  });
  void unregisterSession(String sessionId);
  Future<String?> getRoutableLanIp();
}
