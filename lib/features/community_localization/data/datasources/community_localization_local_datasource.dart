import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/repositories/community_localization_repository.dart';
import '../../domain/services/translation_parser.dart';

class CommunityLocalizationLocalDataSource {
  final Directory? _injectedStorageDirectory;

  CommunityLocalizationLocalDataSource({Directory? storageDirectory})
      : _injectedStorageDirectory = storageDirectory;

  Future<Directory> _getLocalesDirectory() async {
    final baseDir = _injectedStorageDirectory ?? await getApplicationDocumentsDirectory();
    final localesDir = Directory('${baseDir.path}/locales');
    if (!await localesDir.exists()) {
      await localesDir.create(recursive: true);
    }
    return localesDir;
  }

  File _resolveLocalesFile(Directory localesDir, String languageCode, String fileFormat) {
    // Sanitización estricta contra Path Traversal (previene ../ o caracteres de control)
    final safeCode = languageCode.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '');
    if (safeCode.isEmpty) {
      throw ArgumentError('Invalid or insecure language code: $languageCode');
    }
    final fmtLower = fileFormat.toLowerCase();
    final safeFormat = (fmtLower == 'yaml' || fmtLower == 'yml') ? 'yaml' : 'json';
    return File('${localesDir.path}/$safeCode.$safeFormat');
  }

  Future<void> saveLanguagePackFile({
    required String languageCode,
    required String content,
    required String fileFormat,
    required String expectedSha256,
  }) async {
    // 1. Verificación obligatoria de integridad criptográfica SHA-256
    if (expectedSha256.trim().isEmpty) {
      throw const ChecksumMismatchException(
        'A valid SHA-256 checksum is mandatory for OTA language packs',
      );
    }
    final actualSha256 = sha256.convert(utf8.encode(content)).toString().toLowerCase();
    if (actualSha256 != expectedSha256.toLowerCase()) {
      throw ChecksumMismatchException(
        'Checksum verification failed. Expected $expectedSha256 but got $actualSha256',
      );
    }

    final localesDir = await _getLocalesDirectory();
    final targetFile = _resolveLocalesFile(localesDir, languageCode, fileFormat);
    final tmpFile = File('${targetFile.path}.tmp');

    try {
      // 2. Escritura atómica en archivo temporal aislado
      await tmpFile.writeAsString(content, flush: true);

      // 3. Reemplazo atómico
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tmpFile.rename(targetFile.path);
    } catch (e) {
      if (await tmpFile.exists()) {
        await tmpFile.delete();
      }
      rethrow;
    }
  }

  Future<Map<String, String>> loadTranslations({
    required String languageCode,
    required String fileFormat,
  }) async {
    final localesDir = await _getLocalesDirectory();
    final file = _resolveLocalesFile(localesDir, languageCode, fileFormat);
    if (!await file.exists()) {
      return <String, String>{};
    }

    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      return <String, String>{};
    }

    Map<String, String> parsed;
    if (fileFormat.toLowerCase() == 'yaml' || fileFormat.toLowerCase() == 'yml') {
      parsed = TranslationParser.parseYaml(content);
    } else {
      parsed = TranslationParser.parseJson(content);
    }

    // Si el contenido no era vacío pero falló el parseo (archivo corrupto), purgarlo
    if (parsed.isEmpty && content.trim().isNotEmpty) {
      try {
        await file.delete();
      } catch (_) {}
      return <String, String>{};
    }

    return parsed;
  }

  Future<void> deleteLanguagePackFile({
    required String languageCode,
    required String fileFormat,
  }) async {
    final localesDir = await _getLocalesDirectory();
    final file = _resolveLocalesFile(localesDir, languageCode, fileFormat);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String?> getActiveLanguageCode() async {
    final localesDir = await _getLocalesDirectory();
    final file = File('${localesDir.path}/active_language.txt');
    if (!await file.exists()) return null;
    final val = (await file.readAsString()).trim();
    return val.isEmpty ? null : val;
  }

  Future<void> setActiveLanguageCode(String languageCode) async {
    final localesDir = await _getLocalesDirectory();
    final file = File('${localesDir.path}/active_language.txt');
    await file.writeAsString(languageCode.trim(), flush: true);
  }

  Future<List<String>> getInstalledLanguageCodes() async {
    final localesDir = await _getLocalesDirectory();
    if (!await localesDir.exists()) return [];

    final codes = <String>{};
    final entities = await localesDir.list().toList();
    for (final entity in entities) {
      if (entity is File) {
        final name = entity.uri.pathSegments.last;
        if (name == 'active_language.txt' || name.endsWith('.tmp')) continue;
        if (name.endsWith('.json')) {
          codes.add(name.substring(0, name.length - 5));
        } else if (name.endsWith('.yaml')) {
          codes.add(name.substring(0, name.length - 5));
        } else if (name.endsWith('.yml')) {
          codes.add(name.substring(0, name.length - 4));
        }
      }
    }
    return codes.toList();
  }
}
