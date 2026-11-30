import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../vod/domain/entities/media_entity.dart';
import '../../data/repositories/addon_repository_impl.dart';
import '../../domain/entities/addon_entity.dart';
import '../../domain/entities/addon_manifest.dart';
import '../../domain/entities/addon_permission.dart';
import '../../domain/entities/subtitle_track.dart';
import '../../domain/services/addon_sandbox_runtime.dart';

class AddonManagerNotifier extends AsyncNotifier<List<AddonEntity>> {
  @override
  FutureOr<List<AddonEntity>> build() async {
    final repository = ref.watch(addonRepositoryProvider);
    return repository.getInstalledAddons();
  }

  Future<void> loadAddons() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(addonRepositoryProvider);
      return repository.getInstalledAddons();
    });
  }

  Future<AddonEntity> installAddon(AddonManifest manifest, {Set<AddonPermission>? permissions}) async {
    final repository = ref.read(addonRepositoryProvider);
    final installed = await repository.installAddon(manifest, permissions: permissions);
    await loadAddons();
    return installed;
  }

  Future<AddonEntity> installFromUrl(String url, {Set<AddonPermission>? permissions}) async {
    final repository = ref.read(addonRepositoryProvider);
    final manifest = await repository.fetchManifestFromUrl(url);
    final installed = await repository.installAddon(manifest, permissions: permissions);
    await loadAddons();
    return installed;
  }

  Future<void> toggleAddon(String id, bool isEnabled) async {
    final repository = ref.read(addonRepositoryProvider);
    await repository.toggleAddon(id, isEnabled);
    await loadAddons();
  }

  Future<void> updatePermissions(String id, Set<AddonPermission> permissions) async {
    final repository = ref.read(addonRepositoryProvider);
    await repository.updateAddonPermissions(id, permissions);
    await loadAddons();
  }

  Future<void> uninstallAddon(String id) async {
    final repository = ref.read(addonRepositoryProvider);
    await repository.uninstallAddon(id);
    await loadAddons();
  }
}

final installedAddonsProvider =
    AsyncNotifierProvider<AddonManagerNotifier, List<AddonEntity>>(AddonManagerNotifier.new);

final storeAddonsProvider = FutureProvider<List<AddonManifest>>((ref) {
  final repo = ref.watch(addonRepositoryProvider);
  return repo.getStoreAddons();
});

class SubtitleQueryParams {
  final String type; // 'movie' o 'series'
  final String id; // IMDb ID (tt...) o hash
  final String? lang;

  const SubtitleQueryParams({
    required this.type,
    required this.id,
    this.lang,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtitleQueryParams &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          id == other.id &&
          lang == other.lang;

  @override
  int get hashCode => type.hashCode ^ id.hashCode ^ lang.hashCode;
}

/// Inyección Dinámica de Subtítulos de todos los Addons con permiso subtitlesRead
final addonSubtitlesProvider =
    FutureProvider.family<List<SubtitleTrack>, SubtitleQueryParams>((ref, params) async {
  final addonsAsync = ref.watch(installedAddonsProvider);
  final addons = addonsAsync.asData?.value ?? [];

  // Filtrar addons activos con permiso de subtítulos
  final subtitleAddons = addons.where((a) => a.hasPermission(AddonPermission.subtitlesRead)).toList();

  if (subtitleAddons.isEmpty) return [];

  final sandbox = ref.watch(addonSandboxRuntimeProvider);
  final allTracks = await sandbox.fetchSubtitlesParallel(
    addons: subtitleAddons,
    type: params.type,
    id: params.id,
    lang: params.lang,
  );

  // Priorizar estrictamente Español (España • Castellano) > Español neutro > Inglés > resto (Latam al final)
  allTracks.sort((a, b) {
    int rankTrack(SubtitleTrack t) {
      final low = t.label.toLowerCase();
      if (low.contains('castellano') || low.contains('españa')) return 0;
      if (low.contains('latam') || low.contains('latino')) return 3;
      if (t.langCode.startsWith('es') || t.langCode == 'spa') return 1;
      if (t.langCode.startsWith('en') || t.langCode == 'eng') return 2;
      return 4;
    }

    final cmp = rankTrack(a).compareTo(rankTrack(b));
    return cmp != 0 ? cmp : a.label.compareTo(b.label);
  });

  return allTracks;
});

/// Inyección Dinámica de Catálogos de Anime desde addons autorizados (Kitsu, etc.)
final addonDynamicAnimeCatalogProvider = FutureProvider<List<MediaEntity>>((ref) async {
  final addonsAsync = ref.watch(installedAddonsProvider);
  final addons = addonsAsync.asData?.value ?? [];

  final animeAddons = addons.where((a) =>
      a.hasPermission(AddonPermission.catalogRead) &&
      (a.manifest.category == 'Anime' || a.manifest.types.contains('anime'))).toList();

  if (animeAddons.isEmpty) return [];

  final sandbox = ref.watch(addonSandboxRuntimeProvider);
  return sandbox.queryAddonsParallel<MediaEntity>(
    addons: animeAddons,
    queryFn: (addon) async {
      final items = <MediaEntity>[];
      for (final cat in addon.manifest.catalogs) {
        final catId = cat['id']?.toString() ?? 'kitsu-anime-popular';
        final catType = cat['type']?.toString() ?? 'anime';

        final result = await sandbox.fetchCatalog(
          addon,
          type: catType,
          catalogId: catId,
        );
        items.addAll(result);
      }
      return items;
    },
  );
});
