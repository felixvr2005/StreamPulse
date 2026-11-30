import 'package:isar/isar.dart';

part 'vod_remote_config_model.g.dart';

/// Modelo Isar para almacenar en caché la configuración remota de servidores VOD.
@collection
class VodRemoteConfigModel {
  Id id = 1;

  late String jsonRaw;

  late DateTime cachedAt;
}
