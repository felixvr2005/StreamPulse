import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/metadata_language_config.dart';

/// Fuente de datos local para la persistencia atómica de la preferencia de idioma de metadatos.
class MetadataLanguageLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'streampulse_metadata_language.json';

  MetadataLanguageLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<MetadataLanguageConfig> loadConfig() async {
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const MetadataLanguageConfig();
      }
      final content = await file.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>;
      return MetadataLanguageConfig.fromJson(map);
    } catch (e) {
      debugPrint('[MetadataLanguageLocalDataSource] Error cargando idioma de metadatos: $e. Usando defaults.');
      return const MetadataLanguageConfig();
    }
  }

  Future<void> saveConfig(MetadataLanguageConfig config) async {
    try {
      final file = await _getTargetFile();
      final tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(config.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[MetadataLanguageLocalDataSource] Error guardando idioma de metadatos: $e');
    }
  }
}
