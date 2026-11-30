import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/entities/addon_entity.dart';
import '../../domain/entities/addon_manifest.dart';
import '../../domain/entities/addon_permission.dart';
import '../datasources/addon_local_datasource.dart';

abstract class AddonRepository {
  Future<List<AddonEntity>> getInstalledAddons();
  Future<List<AddonManifest>> getStoreAddons();
  Future<AddonManifest> fetchManifestFromUrl(String url);
  Future<AddonEntity> installAddon(AddonManifest manifest, {Set<AddonPermission>? permissions});
  Future<void> uninstallAddon(String id);
  Future<void> toggleAddon(String id, bool isEnabled);
  Future<void> updateAddonPermissions(String id, Set<AddonPermission> permissions);
}

class AddonRepositoryImpl implements AddonRepository {
  final AddonLocalDataSource localDataSource;
  final Dio dio;

  AddonRepositoryImpl({
    required this.localDataSource,
    required this.dio,
  });

  @override
  Future<List<AddonEntity>> getInstalledAddons() => localDataSource.getInstalledAddons();

  @override
  Future<List<AddonManifest>> getStoreAddons() async => AddonLocalDataSource.availableStoreManifests;

  @override
  Future<AddonManifest> fetchManifestFromUrl(String url) async {
    var cleanUrl = url.trim();
    if (cleanUrl.startsWith('stremio://')) {
      cleanUrl = cleanUrl.replaceFirst('stremio://', 'https://');
    }
    if (!cleanUrl.endsWith('/manifest.json')) {
      if (cleanUrl.endsWith('/')) {
        cleanUrl = '${cleanUrl}manifest.json';
      } else {
        cleanUrl = '$cleanUrl/manifest.json';
      }
    }

    try {
      final res = await dio.get<Map<String, dynamic>>(
        cleanUrl,
        options: Options(
          receiveTimeout: const Duration(seconds: 8),
          headers: {'User-Agent': 'Mozilla/5.0 (StreamPulse Extensions Platform)'},
        ),
      );

      final data = res.data;
      if (data == null || data['id'] == null) {
        throw Exception('El manifiesto devuelto no es válido o está incompleto.');
      }

      return AddonManifest.fromJson(data, transportUrl: cleanUrl);
    } catch (e) {
      debugPrint('[AddonRepository] Error al obtener manifiesto desde $cleanUrl: $e');
      throw Exception('No se pudo conectar con el complemento: $e');
    }
  }

  @override
  Future<AddonEntity> installAddon(AddonManifest manifest, {Set<AddonPermission>? permissions}) async {
    final installed = await localDataSource.getInstalledAddons();

    // Eliminar si ya existía una versión previa
    installed.removeWhere((a) => a.id == manifest.id);

    final granted = permissions ?? manifest.requestedPermissions;

    final newEntity = AddonEntity(
      id: manifest.id,
      manifest: manifest,
      isEnabled: true,
      grantedPermissions: granted,
      installedAt: DateTime.now(),
    );

    installed.insert(0, newEntity);
    await localDataSource.saveInstalledAddons(installed);
    return newEntity;
  }

  @override
  Future<void> uninstallAddon(String id) async {
    final installed = await localDataSource.getInstalledAddons();
    installed.removeWhere((a) => a.id == id);
    await localDataSource.saveInstalledAddons(installed);
  }

  @override
  Future<void> toggleAddon(String id, bool isEnabled) async {
    final installed = await localDataSource.getInstalledAddons();
    final index = installed.indexWhere((a) => a.id == id);
    if (index != -1) {
      installed[index] = installed[index].copyWith(isEnabled: isEnabled);
      await localDataSource.saveInstalledAddons(installed);
    }
  }

  @override
  Future<void> updateAddonPermissions(String id, Set<AddonPermission> permissions) async {
    final installed = await localDataSource.getInstalledAddons();
    final index = installed.indexWhere((a) => a.id == id);
    if (index != -1) {
      installed[index] = installed[index].copyWith(grantedPermissions: permissions);
      await localDataSource.saveInstalledAddons(installed);
    }
  }
}

final addonLocalDataSourceProvider = Provider<AddonLocalDataSource>((ref) {
  return AddonLocalDataSource();
});

final addonRepositoryProvider = Provider<AddonRepository>((ref) {
  final local = ref.watch(addonLocalDataSourceProvider);
  final dio = ref.watch(dioProvider);
  return AddonRepositoryImpl(localDataSource: local, dio: dio);
});
