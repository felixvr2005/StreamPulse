import 'package:flutter/foundation.dart';

/// Configuración remota para habilitar/deshabilitar plataformas y calibrar
/// los límites de sincronización y almacenamiento local.
@immutable
class CatalogRemoteConfig {
  final List<String> enabledPlatforms;
  final int intervalMinutes;
  final bool deepExpansionWifiOnly;
  final int maxDatabaseMb;
  final int maxItemsPerPlatform;

  const CatalogRemoteConfig({
    required this.enabledPlatforms,
    this.intervalMinutes = 60,
    this.deepExpansionWifiOnly = true,
    this.maxDatabaseMb = 256,
    this.maxItemsPerPlatform = 1000,
  });

  const CatalogRemoteConfig.defaults()
      : enabledPlatforms = const [
          'netflix',
          'prime_video',
          'disney_plus',
          'cinema',
          'iptv',
          'dazn',
        ],
        intervalMinutes = 60,
        deepExpansionWifiOnly = true,
        maxDatabaseMb = 256,
        maxItemsPerPlatform = 1000;

  bool isPlatformEnabled(String platformId) {
    return enabledPlatforms.contains(platformId.toLowerCase().trim());
  }

  CatalogRemoteConfig copyWith({
    List<String>? enabledPlatforms,
    int? intervalMinutes,
    bool? deepExpansionWifiOnly,
    int? maxDatabaseMb,
    int? maxItemsPerPlatform,
  }) {
    return CatalogRemoteConfig(
      enabledPlatforms: enabledPlatforms != null
          ? List.unmodifiable(enabledPlatforms)
          : this.enabledPlatforms,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      deepExpansionWifiOnly:
          deepExpansionWifiOnly ?? this.deepExpansionWifiOnly,
      maxDatabaseMb: maxDatabaseMb ?? this.maxDatabaseMb,
      maxItemsPerPlatform: maxItemsPerPlatform ?? this.maxItemsPerPlatform,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabledPlatforms': enabledPlatforms,
        'intervalMinutes': intervalMinutes,
        'deepExpansionWifiOnly': deepExpansionWifiOnly,
        'maxDatabaseMb': maxDatabaseMb,
        'maxItemsPerPlatform': maxItemsPerPlatform,
      };

  factory CatalogRemoteConfig.fromJson(Map<String, dynamic> json) {
    return CatalogRemoteConfig(
      enabledPlatforms: (json['enabledPlatforms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [
            'netflix',
            'prime_video',
            'disney_plus',
            'cinema',
            'iptv',
            'dazn',
          ],
      intervalMinutes: json['intervalMinutes'] as int? ?? 60,
      deepExpansionWifiOnly: json['deepExpansionWifiOnly'] as bool? ?? true,
      maxDatabaseMb: json['maxDatabaseMb'] as int? ?? 256,
      maxItemsPerPlatform: json['maxItemsPerPlatform'] as int? ?? 1000,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogRemoteConfig &&
          runtimeType == other.runtimeType &&
          listEquals(enabledPlatforms, other.enabledPlatforms) &&
          intervalMinutes == other.intervalMinutes &&
          deepExpansionWifiOnly == other.deepExpansionWifiOnly &&
          maxDatabaseMb == other.maxDatabaseMb &&
          maxItemsPerPlatform == other.maxItemsPerPlatform;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(enabledPlatforms),
        intervalMinutes,
        deepExpansionWifiOnly,
        maxDatabaseMb,
        maxItemsPerPlatform,
      );
}
