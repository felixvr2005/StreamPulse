import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/playback_recovery_session.dart';

class StatePersistenceLocalDataSource {
  final Directory? _injectedStorageDirectory;
  static const String _sessionFileName = 'app_state_session.json';

  StatePersistenceLocalDataSource({Directory? storageDirectory})
      : _injectedStorageDirectory = storageDirectory;

  Future<Directory> _getBaseDirectory() async {
    if (_injectedStorageDirectory != null) {
      return _injectedStorageDirectory;
    }
    try {
      return await getApplicationSupportDirectory();
    } catch (_) {
      return await getApplicationDocumentsDirectory();
    }
  }

  File getSessionFile() {
    if (_injectedStorageDirectory != null) {
      return File('${_injectedStorageDirectory.path}/session_recovery/$_sessionFileName');
    }
    // Para rutas asíncronas se usa _resolveSessionFile()
    throw UnsupportedError(
      'Usa resolveSessionFile() cuando el directorio de almacenamiento es asíncrono',
    );
  }

  Future<File> resolveSessionFile() async {
    final baseDir = await _getBaseDirectory();
    final recoveryDir = Directory('${baseDir.path}/session_recovery');
    if (!await recoveryDir.exists()) {
      await recoveryDir.create(recursive: true);
    }
    return File('${recoveryDir.path}/$_sessionFileName');
  }

  Future<void> saveSession(PlaybackRecoverySession session) async {
    final sessionFile = _injectedStorageDirectory != null
        ? getSessionFile()
        : await resolveSessionFile();

    final parentDir = sessionFile.parent;
    if (!await parentDir.exists()) {
      await parentDir.create(recursive: true);
    }

    final tmpFile = File('${sessionFile.path}.tmp');
    final jsonContent = jsonEncode(session.toJson());

    try {
      // 1. Escritura atómica en buffer temporal con flush a disco
      await tmpFile.writeAsString(jsonContent, flush: true);

      // 2. Renombrado atómico
      if (await sessionFile.exists()) {
        await sessionFile.delete();
      }
      await tmpFile.rename(sessionFile.path);
    } catch (e) {
      if (await tmpFile.exists()) {
        try {
          await tmpFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<PlaybackRecoverySession?> getSavedSession() async {
    final sessionFile = _injectedStorageDirectory != null
        ? getSessionFile()
        : await resolveSessionFile();

    if (!await sessionFile.exists()) {
      return null;
    }

    try {
      final rawContent = await sessionFile.readAsString();
      if (rawContent.trim().isEmpty) {
        await clearSession();
        return null;
      }

      final decoded = jsonDecode(rawContent);
      if (decoded is! Map<String, dynamic>) {
        await clearSession();
        return null;
      }

      return PlaybackRecoverySession.fromJson(decoded);
    } catch (_) {
      // Archivo corrupto o JSON truncado: purgar para evitar fallos en cadena
      try {
        if (await sessionFile.exists()) {
          await sessionFile.delete();
        }
      } catch (_) {}
      return null;
    }
  }

  Future<bool> hasSavedSession() async {
    final session = await getSavedSession();
    return session != null;
  }

  Future<void> clearSession() async {
    final sessionFile = _injectedStorageDirectory != null
        ? getSessionFile()
        : await resolveSessionFile();

    if (await sessionFile.exists()) {
      try {
        await sessionFile.delete();
      } catch (_) {}
    }

    final tmpFile = File('${sessionFile.path}.tmp');
    if (await tmpFile.exists()) {
      try {
        await tmpFile.delete();
      } catch (_) {}
    }
  }
}
