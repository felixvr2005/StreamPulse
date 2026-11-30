import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/iptv_source_entity.dart';

const List<IptvSourceEntity> defaultCuratedSources = [
  IptvSourceEntity(
    id: 'iptv-org-es',
    name: 'IPTV-Org España TDT & Autonómicas',
    description: 'Canales españoles verificados generalistas, informativos, autonómicos y deportes.',
    url: 'https://iptv-org.github.io/iptv/countries/es.m3u',
    type: IptvSourceType.m3u,
    category: 'Nacional (España)',
    isEnabled: true,
    channelCount: 310,
  ),
  IptvSourceEntity(
    id: 'iptv-org-sports',
    name: 'IPTV-Org Deportes & Fútbol Internacional',
    description: 'Transmisiones de fútbol mundial, polideportivo y directos de ligas.',
    url: 'https://iptv-org.github.io/iptv/categories/sports.m3u',
    type: IptvSourceType.m3u,
    category: 'Deportes & Fútbol',
    isEnabled: true,
    channelCount: 160,
  ),
  IptvSourceEntity(
    id: 'motorsport-f1-hub',
    name: 'Motor Hub (F1, MotoGP & Rallies)',
    description: 'Canales de velocidad, automovilismo y deportes de motor mundiales.',
    url: 'https://iptv-org.github.io/iptv/categories/auto.m3u',
    type: IptvSourceType.m3u,
    category: 'Motor (F1 & MotoGP)',
    isEnabled: true,
    channelCount: 45,
  ),
  IptvSourceEntity(
    id: 'pluto-fast-movies',
    name: 'FAST Cinema & Películas 24/7',
    description: 'Películas de estreno, cine de acción, comedias y documentales.',
    url: 'https://iptv-org.github.io/iptv/categories/movies.m3u',
    type: IptvSourceType.fastPluto,
    category: 'Cine & Películas',
    isEnabled: true,
    channelCount: 88,
  ),
  IptvSourceEntity(
    id: 'stremio-cinemeta-mod',
    name: 'Stremio Cinemeta Addon V3',
    description: 'Catálogo universal de películas y series de todas las plataformas.',
    url: 'https://v3-cinemeta.strem.io/manifest.json',
    type: IptvSourceType.stremioAddon,
    category: 'Addons & Mods',
    isEnabled: true,
    channelCount: 1000,
  ),
  IptvSourceEntity(
    id: 'stremio-kitsu-mod',
    name: 'Kitsu Anime & Crunchyroll Mod',
    description: 'Anime simulcast, series japonesas y películas de animación.',
    url: 'https://anime-kitsu.strem.fun/manifest.json',
    type: IptvSourceType.stremioAddon,
    category: 'Anime & Mods',
    isEnabled: true,
    channelCount: 500,
  ),
];

class IptvSourcesNotifier extends Notifier<List<IptvSourceEntity>> {
  @override
  List<IptvSourceEntity> build() {
    _loadFromStorage();
    return defaultCuratedSources;
  }

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/custom_iptv_sources_v1.json');
  }

  Future<void> _loadFromStorage() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.isNotEmpty) {
          final decoded = jsonDecode(raw) as List<dynamic>;
          final storedList = decoded
              .map((item) => IptvSourceEntity.fromJson(item as Map<String, dynamic>))
              .toList();

          // Combinar fuentes por defecto con fuentes personalizadas o modificadas
          final merged = <IptvSourceEntity>[];
          for (final def in defaultCuratedSources) {
            final existing = storedList.firstWhere(
              (s) => s.id == def.id,
              orElse: () => def,
            );
            merged.add(existing);
          }

          // Agregar las que sean personalizadas (isCustom)
          for (final item in storedList) {
            if (item.isCustom && !merged.any((s) => s.id == item.id)) {
              merged.add(item);
            }
          }
          state = merged;
        }
      }
    } catch (_) {}
  }

  Future<void> _saveToStorage() async {
    try {
      final file = await _getFile();
      final listJson = state.map((s) => s.toJson()).toList();
      await file.writeAsString(jsonEncode(listJson));
    } catch (_) {}
  }

  void toggleSource(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isEnabled: !s.isEnabled) else s,
    ];
    _saveToStorage();
  }

  void addCustomSource({
    required String name,
    required String url,
    required IptvSourceType type,
    String category = 'Mis Listas / Mods',
    String description = 'Lista personalizada añadida por el usuario',
  }) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;

    final id = 'custom-${DateTime.now().millisecondsSinceEpoch}';
    final newSource = IptvSourceEntity(
      id: id,
      name: name.trim().isEmpty ? 'Lista Personalizada' : name.trim(),
      description: description,
      url: cleanUrl,
      type: type,
      category: category,
      isEnabled: true,
      isCustom: true,
    );

    state = [...state, newSource];
    _saveToStorage();
  }

  void removeCustomSource(String id) {
    state = state.where((s) => s.id != id || !s.isCustom).toList();
    _saveToStorage();
  }

  void resetToDefaults() {
    state = defaultCuratedSources;
    _saveToStorage();
  }
}

final iptvSourcesProvider =
    NotifierProvider<IptvSourcesNotifier, List<IptvSourceEntity>>(
  IptvSourcesNotifier.new,
);
