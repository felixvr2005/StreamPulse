import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/subtitle_style_config.dart';

final subtitleStylePreferencesLocalDataSourceProvider =
    Provider<SubtitleStylePreferencesLocalDataSource>((ref) {
  return SubtitleStylePreferencesLocalDataSource();
});

/// Fuente de datos local para la persistencia atómica de la configuración visual
/// y personalización de subtítulos (ASS/SRT/WebVTT).
class SubtitleStylePreferencesLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'streampulse_subtitle_style_preferences.json';

  SubtitleStylePreferencesLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/$_fileName');
  }

  /// Carga la configuración de estilo de subtítulos guardada en almacenamiento persistente.
  Future<SubtitleStyleConfig> loadStyle() async {
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const SubtitleStyleConfig();
      }
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        return const SubtitleStyleConfig();
      }
      final map = jsonDecode(content) as Map<String, dynamic>;
      return SubtitleStyleConfig.fromJson(map);
    } catch (e) {
      debugPrint('[SubtitleStylePreferencesLocalDataSource] Error cargando estilo: $e. Usando defaults.');
      return const SubtitleStyleConfig();
    }
  }

  /// Guarda la configuración de estilo de subtítulos de forma atómica.
  Future<void> saveStyle(SubtitleStyleConfig style) async {
    File? tmpFile;
    try {
      final file = await _getTargetFile();
      tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(style.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[SubtitleStylePreferencesLocalDataSource] Error guardando estilo: $e');
      if (tmpFile != null && await tmpFile.exists()) {
        try {
          await tmpFile.delete();
        } catch (_) {}
      }
    }
  }

  /// Restablece la configuración de estilo en disco a los valores por defecto.
  Future<void> clearStyle() async {
    try {
      final file = await _getTargetFile();
      if (await file.exists()) {
        await file.delete();
      }
      final tmpFile = File('${file.path}.tmp');
      if (await tmpFile.exists()) {
        await tmpFile.delete();
      }
    } catch (e) {
      debugPrint('[SubtitleStylePreferencesLocalDataSource] Error eliminando estilo: $e');
    }
  }
}
