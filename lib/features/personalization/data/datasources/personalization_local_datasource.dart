import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/app_personalization_config.dart';

/// Fuente de datos local atómica para persistir la personalización del usuario.
class PersonalizationLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'app_personalization_config.json';

  PersonalizationLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<AppPersonalizationConfig> loadConfig() async {
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const AppPersonalizationConfig();
      }
      final content = await file.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>;
      return AppPersonalizationConfig.fromJson(map);
    } catch (e) {
      debugPrint('[PersonalizationLocalDataSource] Error cargando configuración: $e');
      return const AppPersonalizationConfig();
    }
  }

  Future<void> saveConfig(AppPersonalizationConfig config) async {
    try {
      final file = await _getTargetFile();
      final tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(config.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[PersonalizationLocalDataSource] Error guardando configuración: $e');
    }
  }
}
