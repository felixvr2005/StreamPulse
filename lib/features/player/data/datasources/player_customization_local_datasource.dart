import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/player_customization_config.dart';

final playerCustomizationLocalDataSourceProvider =
    Provider<PlayerCustomizationLocalDataSource>((ref) {
  return PlayerCustomizationLocalDataSource();
});

/// Fuente de datos local para la persistencia atómica de la personalización visual y táctil del reproductor.
class PlayerCustomizationLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'streampulse_player_customization_preferences.json';

  PlayerCustomizationLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/$_fileName');
  }

  /// Carga la configuración guardada o devuelve la predeterminada.
  Future<PlayerCustomizationConfig> loadConfig() async {
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const PlayerCustomizationConfig();
      }
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        return const PlayerCustomizationConfig();
      }
      final map = jsonDecode(content) as Map<String, dynamic>;
      return PlayerCustomizationConfig.fromJson(map);
    } catch (e) {
      debugPrint('[PlayerCustomizationLocalDataSource] Error al cargar: $e. Usando defaults.');
      return const PlayerCustomizationConfig();
    }
  }

  /// Guarda la configuración de forma segura y atómica.
  Future<void> saveConfig(PlayerCustomizationConfig config) async {
    File? tmpFile;
    try {
      final file = await _getTargetFile();
      tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(config.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[PlayerCustomizationLocalDataSource] Error al guardar: $e');
      if (tmpFile != null && await tmpFile.exists()) {
        try {
          await tmpFile.delete();
        } catch (_) {}
      }
    }
  }
}
