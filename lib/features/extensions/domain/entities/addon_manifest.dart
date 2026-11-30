import 'package:flutter/foundation.dart';
import 'addon_permission.dart';

/// Manifiesto Oficial de un Addon / Extensión
/// Compatible con el estándar universal de Addons Stremio v3 y extensiones personalizadas.
@immutable
class AddonManifest {
  final String id;
  final String name;
  final String version;
  final String description;
  final String? logo;
  final String? background;
  final List<String> types; // 'movie', 'series', 'anime', 'subtitles', 'other'
  final List<String> resources; // 'catalog', 'meta', 'stream', 'subtitles'
  final List<Map<String, dynamic>> catalogs;
  final String transportUrl;
  final Set<AddonPermission> requestedPermissions;
  final bool isOfficial;
  final String category; // 'Subtítulos', 'Anime', 'Catálogos', 'Fuentes de Vídeo', 'Metadatos'

  const AddonManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    this.logo,
    this.background,
    this.types = const [],
    this.resources = const [],
    this.catalogs = const [],
    required this.transportUrl,
    required this.requestedPermissions,
    this.isOfficial = false,
    this.category = 'General',
  });

  bool get supportsCatalogs => resources.contains('catalog');
  bool get supportsMetadata => resources.contains('meta');
  bool get supportsStreams => resources.contains('stream');
  bool get supportsSubtitles => resources.contains('subtitles');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'description': description,
        'logo': logo,
        'background': background,
        'types': types,
        'resources': resources,
        'catalogs': catalogs,
        'transportUrl': transportUrl,
        'requestedPermissions': requestedPermissions.map((p) => p.name).toList(),
        'isOfficial': isOfficial,
        'category': category,
      };

  factory AddonManifest.fromJson(Map<String, dynamic> json, {String? transportUrl}) {
    final permissionsList = (json['requestedPermissions'] as List<dynamic>?)
            ?.map((p) => AddonPermission.values.firstWhere(
                  (v) => v.name == p.toString(),
                  orElse: () => AddonPermission.networkExternal,
                ))
            .toSet() ??
        _inferPermissionsFromResources(
          (json['resources'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        );

    final resources = (json['resources'] as List<dynamic>?)
            ?.map((e) => e is String ? e : (e as Map<String, dynamic>)['name']?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];

    final rawCatalogs = (json['catalogs'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];

    final inferredCategory = _inferCategory(resources, json['types'] as List<dynamic>?);

    return AddonManifest(
      id: json['id'] as String? ?? 'unknown.addon',
      name: json['name'] as String? ?? 'Addon Sin Nombre',
      version: json['version'] as String? ?? '1.0.0',
      description: json['description'] as String? ?? '',
      logo: json['logo'] as String?,
      background: json['background'] as String?,
      types: (json['types'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      resources: resources,
      catalogs: rawCatalogs,
      transportUrl: transportUrl ?? json['transportUrl'] as String? ?? '',
      requestedPermissions: permissionsList,
      isOfficial: json['isOfficial'] as bool? ?? false,
      category: json['category'] as String? ?? inferredCategory,
    );
  }

  static Set<AddonPermission> _inferPermissionsFromResources(List<String> resources) {
    final perms = <AddonPermission>{AddonPermission.networkExternal};
    if (resources.contains('catalog')) perms.add(AddonPermission.catalogRead);
    if (resources.contains('meta')) perms.add(AddonPermission.metadataRead);
    if (resources.contains('subtitles')) perms.add(AddonPermission.subtitlesRead);
    if (resources.contains('stream')) perms.add(AddonPermission.streamsRead);
    return perms;
  }

  static String _inferCategory(List<String> resources, List<dynamic>? types) {
    final typeStrings = types?.map((e) => e.toString().toLowerCase()).toList() ?? [];
    if (typeStrings.contains('anime')) return 'Anime';
    if (resources.contains('subtitles')) return 'Subtítulos';
    if (resources.contains('stream')) return 'Fuentes de Vídeo';
    if (resources.contains('catalog')) return 'Catálogos';
    return 'Metadatos';
  }
}
