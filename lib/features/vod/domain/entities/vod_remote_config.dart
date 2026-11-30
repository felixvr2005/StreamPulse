import 'package:flutter/foundation.dart';

/// Configuración de servidor VOD individual.
@immutable
class VodServerConfig {
  final String name;
  final String shortName;
  final String movieUrlTemplate;
  final String tvUrlTemplate;
  final int priority;
  final bool enabled;

  const VodServerConfig({
    required this.name,
    required this.shortName,
    required this.movieUrlTemplate,
    required this.tvUrlTemplate,
    this.priority = 100,
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'shortName': shortName,
        'movieUrlTemplate': movieUrlTemplate,
        'tvUrlTemplate': tvUrlTemplate,
        'priority': priority,
        'enabled': enabled,
      };

  factory VodServerConfig.fromJson(Map<String, dynamic> json) {
    return VodServerConfig(
      name: json['name'] as String? ?? 'VOD Server',
      shortName: json['shortName'] as String? ?? 'Server',
      movieUrlTemplate: json['movieUrlTemplate'] as String? ?? '',
      tvUrlTemplate: json['tvUrlTemplate'] as String? ?? '',
      priority: (json['priority'] as num?)?.toInt() ?? 100,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VodServerConfig &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          shortName == other.shortName &&
          movieUrlTemplate == other.movieUrlTemplate &&
          tvUrlTemplate == other.tvUrlTemplate &&
          priority == other.priority &&
          enabled == other.enabled;

  @override
  int get hashCode => Object.hash(
        name,
        shortName,
        movieUrlTemplate,
        tvUrlTemplate,
        priority,
        enabled,
      );
}

/// Configuración remota para orquestación de servidores VOD y filtrado AdShield.
@immutable
class VodRemoteConfig {
  final List<VodServerConfig> servers;
  final List<String> adShieldBlockedDomains;
  final int version;
  final DateTime updatedAt;

  const VodRemoteConfig({
    required this.servers,
    this.adShieldBlockedDomains = const [],
    this.version = 1,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'updatedAt': updatedAt.toIso8601String(),
        'servers': servers.map((s) => s.toJson()).toList(),
        'adShieldBlockedDomains': adShieldBlockedDomains,
      };

  factory VodRemoteConfig.fromJson(Map<String, dynamic> json) {
    final rawServers = json['servers'] as List<dynamic>? ?? [];
    final serversList = rawServers
        .map((s) => VodServerConfig.fromJson(s as Map<String, dynamic>))
        .toList();

    final rawDomains = json['adShieldBlockedDomains'] as List<dynamic>? ?? [];
    final domainsList = rawDomains.map((d) => d.toString()).toList();

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(
        json['updatedAt']?.toString() ?? '',
      );
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return VodRemoteConfig(
      version: (json['version'] as num?)?.toInt() ?? 1,
      updatedAt: parsedDate,
      servers: List.unmodifiable(serversList),
      adShieldBlockedDomains: List.unmodifiable(domainsList),
    );
  }

  /// Valores por defecto empaquetados con flota verificada (HTTP 200 rápidos + Castellano España).
  static VodRemoteConfig defaults() {
    return VodRemoteConfig(
      version: 2,
      updatedAt: DateTime(2026, 11, 28),
      servers: const [
        VodServerConfig(
          name: 'Embed69 ESP (Castellano España Directo)',
          shortName: 'Embed69 ESP',
          movieUrlTemplate: 'https://embed69.org/f/{imdb}',
          tvUrlTemplate: 'https://embed69.org/f/{imdb}-{season}x{episode}',
          priority: 600,
        ),
        VodServerConfig(
          name: 'UnlimPlay ES (Audio España Alta Velocidad)',
          shortName: 'UnlimPlay ES',
          movieUrlTemplate: 'https://unlimplay.com/embed/movie/{imdb}?lang=espa%C3%B1ol',
          tvUrlTemplate: 'https://unlimplay.com/embed/tv/{imdb}/{season}/{episode}?lang=espa%C3%B1ol',
          priority: 580,
        ),
        VodServerConfig(
          name: 'AutoEmbed Fast (Multi-Audio Rápido)',
          shortName: 'AutoEmbed Fast',
          movieUrlTemplate: 'https://player.autoembed.me/embed/movie/{imdb}',
          tvUrlTemplate: 'https://player.autoembed.me/embed/tv/{imdb}/{season}/{episode}/',
          priority: 520,
        ),
        VodServerConfig(
          name: 'VidSrc Mirror (HD 1080p)',
          shortName: 'VidSrc',
          movieUrlTemplate: 'https://vidsrc.to/embed/movie/{imdb}',
          tvUrlTemplate: 'https://vidsrc.to/embed/tv/{imdb}/{season}/{episode}',
          priority: 490,
        ),
        VodServerConfig(
          name: 'VidPrime Cinema (CDN Global)',
          shortName: 'VidPrime',
          movieUrlTemplate: 'https://vidprime.top/movie/{imdb}',
          tvUrlTemplate: 'https://vidprime.top/tv/{imdb}/{season}/{episode}',
          priority: 460,
        ),
        VodServerConfig(
          name: 'VidSrc Su (Espejo Ultrarrápido)',
          shortName: 'VidSrc Su',
          movieUrlTemplate: 'https://vidsrc.su/embed/movie/{imdb}',
          tvUrlTemplate: 'https://vidsrc.su/embed/tv/{imdb}/{season}/{episode}',
          priority: 430,
        ),
        VodServerConfig(
          name: 'MoviesAPI (Backup HD)',
          shortName: 'MoviesAPI',
          movieUrlTemplate: 'https://moviesapi.to/movie/{imdb}',
          tvUrlTemplate: 'https://moviesapi.to/tv/{imdb}-{season}-{episode}',
          priority: 400,
        ),
      ],
      adShieldBlockedDomains: const [
        'popads.net',
        'adsterra.com',
        'bet365.com',
        'onclickads.net',
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VodRemoteConfig &&
          runtimeType == other.runtimeType &&
          version == other.version &&
          updatedAt == other.updatedAt &&
          listEquals(servers, other.servers) &&
          listEquals(adShieldBlockedDomains, other.adShieldBlockedDomains);

  @override
  int get hashCode => Object.hash(
        version,
        updatedAt,
        Object.hashAll(servers),
        Object.hashAll(adShieldBlockedDomains),
      );
}
