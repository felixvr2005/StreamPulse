import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/addon_entity.dart';
import '../../domain/entities/addon_manifest.dart';
import '../../domain/entities/addon_permission.dart';

class AddonLocalDataSource {
  static const String _kStorageFileName = 'streampulse_installed_addons_v1.json';

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_kStorageFileName');
  }

  /// Lista de complementos oficiales predeterminados del sistema
  static List<AddonEntity> get defaultOfficialAddons => [
        AddonEntity(
          id: 'org.stremio.opensubtitlesv3',
          manifest: const AddonManifest(
            id: 'org.stremio.opensubtitlesv3',
            name: 'OpenSubtitles v3 Oficial',
            version: '1.0.0',
            description: 'Subtítulos automáticos multilingües (Castellano de España, Inglés, etc.) sincronizados en tiempo real.',
            logo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-1-es.png',
            resources: ['subtitles'],
            types: ['movie', 'series'],
            transportUrl: 'https://opensubtitles-v3.strem.io/manifest.json',
            requestedPermissions: {
              AddonPermission.subtitlesRead,
              AddonPermission.networkExternal,
            },
            isOfficial: true,
            category: 'Subtítulos',
          ),
          isEnabled: true,
          grantedPermissions: const {
            AddonPermission.subtitlesRead,
            AddonPermission.networkExternal,
          },
          installedAt: DateTime(2024, 1, 1),
        ),
        AddonEntity(
          id: 'community.anime.kitsu',
          manifest: const AddonManifest(
            id: 'community.anime.kitsu',
            name: 'Anime Kitsu & Shonen Hub',
            version: '0.0.10',
            description: 'Catálogo exhaustivo de anime, tendencias de temporada, episodios shonen y metadatos oficiales de Kitsu.io.',
            logo: 'https://image.tmdb.org/t/p/w500/9gpPRqhgPzxdhvgixODD8ox2JkS.png',
            resources: ['catalog', 'meta'],
            types: ['anime', 'series', 'movie'],
            catalogs: [
              {'id': 'kitsu-anime-popular', 'name': 'Anime Popular', 'type': 'anime'},
              {'id': 'kitsu-anime-trending', 'name': 'Tendencias Anime', 'type': 'anime'},
              {'id': 'kitsu-anime-airing', 'name': 'En Emisión', 'type': 'anime'},
            ],
            transportUrl: 'https://anime-kitsu.strem.fun/manifest.json',
            requestedPermissions: {
              AddonPermission.catalogRead,
              AddonPermission.metadataRead,
              AddonPermission.networkExternal,
            },
            isOfficial: true,
            category: 'Anime',
          ),
          isEnabled: true,
          grantedPermissions: const {
            AddonPermission.catalogRead,
            AddonPermission.metadataRead,
            AddonPermission.networkExternal,
          },
          installedAt: DateTime(2024, 1, 1),
        ),
        AddonEntity(
          id: 'com.linvo.cinemeta',
          manifest: const AddonManifest(
            id: 'com.linvo.cinemeta',
            name: 'Cinemeta Universal Cinema',
            version: '3.0.14',
            description: 'El catálogo oficial de películas y series de IMDb más grande del mundo, con carátulas, repartos y sinopsis.',
            logo: 'https://image.tmdb.org/t/p/w500/chw44B2VnLha8iiTdyZcIW0ZELC.png',
            resources: ['catalog', 'meta'],
            types: ['movie', 'series'],
            catalogs: [
              {'id': 'top', 'name': 'Populares', 'type': 'movie'},
              {'id': 'top', 'name': 'Series Populares', 'type': 'series'},
            ],
            transportUrl: 'https://v3-cinemeta.strem.io/manifest.json',
            requestedPermissions: {
              AddonPermission.catalogRead,
              AddonPermission.metadataRead,
              AddonPermission.networkExternal,
            },
            isOfficial: true,
            category: 'Catálogos',
          ),
          isEnabled: true,
          grantedPermissions: const {
            AddonPermission.catalogRead,
            AddonPermission.metadataRead,
            AddonPermission.networkExternal,
          },
          installedAt: DateTime(2024, 1, 1),
        ),
      ];

  /// Catálogo público de la tienda para 1-Click Install
  static List<AddonManifest> get availableStoreManifests => [
        const AddonManifest(
          id: 'org.stremio.opensubtitlesv3',
          name: 'OpenSubtitles v3 Oficial',
          version: '1.0.0',
          description: 'Subtítulos automáticos multilingües (Castellano de España, Inglés, etc.) sincronizados en tiempo real.',
          logo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-1-es.png',
          resources: ['subtitles'],
          types: ['movie', 'series'],
          transportUrl: 'https://opensubtitles-v3.strem.io/manifest.json',
          requestedPermissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.networkExternal,
          },
          isOfficial: true,
          category: 'Subtítulos',
        ),
        const AddonManifest(
          id: 'community.anime.kitsu',
          name: 'Anime Kitsu & Shonen Hub',
          version: '0.0.10',
          description: 'Catálogo exhaustivo de anime, tendencias de temporada, episodios shonen y metadatos oficiales de Kitsu.io.',
          logo: 'https://image.tmdb.org/t/p/w500/9gpPRqhgPzxdhvgixODD8ox2JkS.png',
          resources: ['catalog', 'meta'],
          types: ['anime', 'series', 'movie'],
          catalogs: [
            {'id': 'kitsu-anime-popular', 'name': 'Anime Popular', 'type': 'anime'},
            {'id': 'kitsu-anime-trending', 'name': 'Tendencias Anime', 'type': 'anime'},
            {'id': 'kitsu-anime-airing', 'name': 'En Emisión', 'type': 'anime'},
          ],
          transportUrl: 'https://anime-kitsu.strem.fun/manifest.json',
          requestedPermissions: {
            AddonPermission.catalogRead,
            AddonPermission.metadataRead,
            AddonPermission.networkExternal,
          },
          isOfficial: true,
          category: 'Anime',
        ),
        const AddonManifest(
          id: 'com.linvo.cinemeta',
          name: 'Cinemeta Universal Cinema',
          version: '3.0.14',
          description: 'El catálogo oficial de películas y series de IMDb más grande del mundo, con carátulas, repartos y sinopsis.',
          logo: 'https://image.tmdb.org/t/p/w500/chw44B2VnLha8iiTdyZcIW0ZELC.png',
          resources: ['catalog', 'meta'],
          types: ['movie', 'series'],
          catalogs: [
            {'id': 'top', 'name': 'Populares', 'type': 'movie'},
            {'id': 'top', 'name': 'Series Populares', 'type': 'series'},
          ],
          transportUrl: 'https://v3-cinemeta.strem.io/manifest.json',
          requestedPermissions: {
            AddonPermission.catalogRead,
            AddonPermission.metadataRead,
            AddonPermission.networkExternal,
          },
          isOfficial: true,
          category: 'Catálogos',
        ),
        const AddonManifest(
          id: 'com.comet.streams',
          name: 'Comet ElfHosted Multi-Streams',
          version: '2.0.0',
          description: 'Motor ElfHosted rápido para fuentes 1080p y 4K con audio en Castellano.',
          logo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/antena-3-es.png',
          resources: ['stream'],
          types: ['movie', 'series', 'anime'],
          transportUrl: 'https://comet.elfhosted.com/manifest.json',
          requestedPermissions: {
            AddonPermission.streamsRead,
            AddonPermission.networkExternal,
          },
          isOfficial: true,
          category: 'Fuentes de Vídeo',
        ),
        const AddonManifest(
          id: 'org.stremio.podcasts',
          name: 'OpenMedia Podcasts & Audio',
          version: '1.0.2',
          description: 'Inyección de canales de audio, noticias en directo y podcasts globales de actualidad.',
          logo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-2-es.png',
          resources: ['catalog', 'stream'],
          types: ['other', 'channel'],
          transportUrl: 'https://podcasts.strem.io/manifest.json',
          requestedPermissions: {
            AddonPermission.catalogRead,
            AddonPermission.streamsRead,
            AddonPermission.networkExternal,
          },
          isOfficial: false,
          category: 'Fuentes de Vídeo',
        ),
      ];

  Future<List<AddonEntity>> getInstalledAddons() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) {
        final defaults = defaultOfficialAddons;
        await saveInstalledAddons(defaults);
        return defaults;
      }

      final raw = await file.readAsString();
      if (raw.trim().isEmpty) {
        final defaults = defaultOfficialAddons;
        await saveInstalledAddons(defaults);
        return defaults;
      }

      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded.map((e) => AddonEntity.fromJson(e as Map<String, dynamic>)).toList();
      if (list.isEmpty) {
        return defaultOfficialAddons;
      }
      return list;
    } catch (e) {
      debugPrint('[AddonLocalDataSource] Error leyendo archivo de addons: $e');
      return defaultOfficialAddons;
    }
  }

  Future<void> saveInstalledAddons(List<AddonEntity> addons) async {
    try {
      final file = await _getFile();
      final encoded = jsonEncode(addons.map((a) => a.toJson()).toList());
      await file.writeAsString(encoded);
    } catch (e) {
      debugPrint('[AddonLocalDataSource] Error guardando archivo de addons: $e');
    }
  }
}
