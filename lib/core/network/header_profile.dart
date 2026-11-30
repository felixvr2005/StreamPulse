import 'package:flutter/foundation.dart';

@immutable
class HeaderProfile {
  final String name;
  final String userAgent;
  final String? referer;
  final String? origin;
  final Map<String, String> additionalHeaders;

  const HeaderProfile({
    required this.name,
    required this.userAgent,
    this.referer,
    this.origin,
    this.additionalHeaders = const {},
  });

  HeaderProfile copyWith({
    String? name,
    String? userAgent,
    String? referer,
    String? origin,
    Map<String, String>? additionalHeaders,
  }) {
    return HeaderProfile(
      name: name ?? this.name,
      userAgent: userAgent ?? this.userAgent,
      referer: referer ?? this.referer,
      origin: origin ?? this.origin,
      additionalHeaders: additionalHeaders ?? this.additionalHeaders,
    );
  }

  Map<String, String> toMap() {
    final map = <String, String>{
      'User-Agent': userAgent,
    };
    if (referer != null) map['Referer'] = referer!;
    if (origin != null) map['Origin'] = origin!;
    map.addAll(additionalHeaders);
    return map;
  }

  /// Perfil estándar simulando navegador Chrome moderno en macOS
  static const HeaderProfile standard = HeaderProfile(
    name: 'Standard Chrome',
    userAgent:
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  );

  /// Perfil para eventos deportivos (F1, Fútbol) compatible con CDNs globales
  static const HeaderProfile sportsLive = HeaderProfile(
    name: 'Sports Live Stream',
    userAgent:
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  );

  /// Perfil Smart TV / Android TV para streams IPTV que bloquean navegadores
  static const HeaderProfile smartTv = HeaderProfile(
    name: 'Smart TV OTT',
    userAgent:
        'Mozilla/5.0 (Linux; GoogleTV 12; BRAVIA 4K VH2) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/108.0.0.0 Safari/537.36',
  );

  /// Perfil VLC / Kodi para servidores IPTV estrictos
  static const HeaderProfile vlcMedia = HeaderProfile(
    name: 'VLC MediaPlayer',
    userAgent: 'VLC/3.0.18 LibVLC/3.0.18',
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HeaderProfile &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          userAgent == other.userAgent &&
          referer == other.referer &&
          origin == other.origin &&
          mapEquals(additionalHeaders, other.additionalHeaders);

  @override
  int get hashCode => Object.hash(
        name,
        userAgent,
        referer,
        origin,
        Object.hashAll(additionalHeaders.entries),
      );
}
