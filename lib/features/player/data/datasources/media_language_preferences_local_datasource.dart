import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/media_language_preferences.dart';

final mediaLanguagePreferencesLocalDataSourceProvider =
    Provider<MediaLanguagePreferencesLocalDataSource>((ref) {
  return MediaLanguagePreferencesLocalDataSource();
});

/// Fuente de datos local para la persistencia atómica de las preferencias de idioma
/// de audio y activación inteligente de subtítulos.
class MediaLanguagePreferencesLocalDataSource {
  final Future<Directory> Function()? directoryProvider;
  static const String _fileName = 'streampulse_media_language_preferences.json';

  MediaLanguagePreferencesLocalDataSource({this.directoryProvider});

  Future<File> _getTargetFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/$_fileName');
  }

  /// Carga las preferencias guardadas en almacenamiento persistente.
  Future<MediaLanguagePreferences> loadPreferences() async {
    try {
      final file = await _getTargetFile();
      if (!await file.exists()) {
        return const MediaLanguagePreferences();
      }
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        return const MediaLanguagePreferences();
      }
      final map = jsonDecode(content) as Map<String, dynamic>;
      return MediaLanguagePreferences.fromJson(map);
    } catch (e) {
      debugPrint('[MediaLanguagePreferencesLocalDataSource] Error cargando preferencias: $e. Usando defaults.');
      return const MediaLanguagePreferences();
    }
  }

  /// Guarda las preferencias en almacenamiento persistente de forma atómica.
  Future<void> savePreferences(MediaLanguagePreferences preferences) async {
    File? tmpFile;
    try {
      final file = await _getTargetFile();
      tmpFile = File('${file.path}.tmp');
      final jsonStr = jsonEncode(preferences.toJson());
      await tmpFile.writeAsString(jsonStr, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tmpFile.rename(file.path);
    } catch (e) {
      debugPrint('[MediaLanguagePreferencesLocalDataSource] Error guardando preferencias: $e');
      if (tmpFile != null && await tmpFile.exists()) {
        try {
          await tmpFile.delete();
        } catch (_) {}
      }
    }
  }

  /// Limpia las preferencias almacenadas en disco.
  Future<void> clearPreferences() async {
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
      debugPrint('[MediaLanguagePreferencesLocalDataSource] Error eliminando preferencias: $e');
    }
  }
}
