import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../../core/storage/isar_service.dart';
import '../../domain/entities/vod_remote_config.dart';
import '../models/vod_remote_config_model.dart';

final vodRemoteConfigLocalDataSourceProvider =
    Provider<VodRemoteConfigLocalDataSource>((ref) {
  try {
    final isar = ref.watch(isarProvider);
    return VodRemoteConfigIsarLocalDataSource(isar: isar);
  } catch (_) {
    return const VodRemoteConfigInMemoryLocalDataSource();
  }
});

/// Contrato para almacenamiento local en caché de la configuración VOD remota.
abstract class VodRemoteConfigLocalDataSource {
  Future<VodRemoteConfig?> loadCachedConfig();
  Future<void> saveConfig(VodRemoteConfig config);
}

/// Implementación basada en Isar NoSQL local.
class VodRemoteConfigIsarLocalDataSource implements VodRemoteConfigLocalDataSource {
  final Isar? isar;

  const VodRemoteConfigIsarLocalDataSource({this.isar});

  @override
  Future<VodRemoteConfig?> loadCachedConfig() async {
    if (isar == null) return null;
    try {
      final model = await isar!.vodRemoteConfigModels.get(1);
      if (model == null || model.jsonRaw.trim().isEmpty) return null;
      final map = jsonDecode(model.jsonRaw) as Map<String, dynamic>;
      return VodRemoteConfig.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveConfig(VodRemoteConfig config) async {
    if (isar == null) return;
    try {
      final raw = jsonEncode(config.toJson());
      await isar!.writeTxn(() async {
        final model = VodRemoteConfigModel()
          ..id = 1
          ..jsonRaw = raw
          ..cachedAt = DateTime.now();
        await isar!.vodRemoteConfigModels.put(model);
      });
    } catch (_) {}
  }
}

/// Implementación en memoria para entornos de prueba sin motor nativo Isar.
class VodRemoteConfigInMemoryLocalDataSource
    implements VodRemoteConfigLocalDataSource {
  static VodRemoteConfig? _memoryCache;

  const VodRemoteConfigInMemoryLocalDataSource();

  @override
  Future<VodRemoteConfig?> loadCachedConfig() async => _memoryCache;

  @override
  Future<void> saveConfig(VodRemoteConfig config) async {
    _memoryCache = config;
  }
}
