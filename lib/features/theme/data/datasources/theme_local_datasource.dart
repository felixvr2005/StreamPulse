import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/app_theme_config.dart';

/// Fuente de datos local para la persistencia atómica de la configuración de tema.
class ThemeLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'app_theme_config.json';

  ThemeLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<AppThemeConfig> loadConfig() async {
    if (kIsWeb) {
      return const AppThemeConfig();
    }
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const AppThemeConfig();
      }
      final content = await file.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>;
      return AppThemeConfig.fromJson(map);
    } catch (e) {
      debugPrint('[ThemeLocalDataSource] Error cargando tema: $e. Usando defaults.');
      return const AppThemeConfig();
    }
  }

  Future<void> saveConfig(AppThemeConfig config) async {
    if (kIsWeb) {
      return;
    }
    try {
      final file = await _getTargetFile();
      final tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(config.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[ThemeLocalDataSource] Error guardando tema: $e');
    }
  }
}
