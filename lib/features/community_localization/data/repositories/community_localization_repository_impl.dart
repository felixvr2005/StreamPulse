import '../../domain/entities/community_language_pack.dart';
import '../../domain/entities/dynamic_translations.dart';
import '../../domain/repositories/community_localization_repository.dart';
import '../datasources/builtin_translations.dart';
import '../datasources/community_localization_local_datasource.dart';
import '../datasources/community_localization_remote_datasource.dart';

class CommunityLocalizationRepositoryImpl implements CommunityLocalizationRepository {
  final CommunityLocalizationLocalDataSource localDataSource;
  final CommunityLocalizationRemoteDataSource remoteDataSource;

  CommunityLocalizationRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<CommunityLanguagePack>> getAvailablePacks() async {
    final catalog = await remoteDataSource.fetchCatalog();
    final installedCodes = await localDataSource.getInstalledLanguageCodes();

    return catalog.map((pack) {
      if (pack.isBuiltIn) {
        return pack.copyWith(isInstalled: true);
      }

      final isInstalled = installedCodes.contains(pack.languageCode) ||
          installedCodes.contains(pack.id) ||
          installedCodes.any((c) => pack.languageCode.startsWith('$c-') || c.startsWith('${pack.languageCode}-'));

      return pack.copyWith(isInstalled: isInstalled);
    }).toList();
  }

  @override
  Future<DynamicTranslations> loadTranslationsForLanguage(String languageCode) async {
    final baseSpanish = BuiltInTranslations.spanish;
    final normalized = languageCode.toLowerCase().trim().replaceAll('_', '-').split('-').first;

    if (normalized == 'es') {
      return DynamicTranslations(
        translations: baseSpanish,
        fallbackTranslations: baseSpanish,
      );
    }

    if (normalized == 'en') {
      return DynamicTranslations(
        translations: BuiltInTranslations.english,
        fallbackTranslations: baseSpanish,
      );
    }

    if (normalized == 'fr') {
      return DynamicTranslations(
        translations: BuiltInTranslations.french,
        fallbackTranslations: baseSpanish,
      );
    }

    if (normalized == 'de') {
      return DynamicTranslations(
        translations: BuiltInTranslations.german,
        fallbackTranslations: baseSpanish,
      );
    }

    // Carga de paquete comunitario desde almacenamiento local
    var translations = await localDataSource.loadTranslations(
      languageCode: languageCode,
      fileFormat: 'json',
    );

    if (translations.isEmpty) {
      translations = await localDataSource.loadTranslations(
        languageCode: languageCode,
        fileFormat: 'yaml',
      );
    }

    // Búsqueda por prefijo si es código compuesto (ej. fr para fr-FR)
    if (translations.isEmpty && languageCode.contains('-')) {
      final prefix = languageCode.split('-').first;
      translations = await localDataSource.loadTranslations(
        languageCode: prefix,
        fileFormat: 'json',
      );
      if (translations.isEmpty) {
        translations = await localDataSource.loadTranslations(
          languageCode: prefix,
          fileFormat: 'yaml',
        );
      }
    }

    return DynamicTranslations(
      translations: translations,
      fallbackTranslations: baseSpanish,
    );
  }

  @override
  Future<void> downloadAndInstallPack(
    CommunityLanguagePack pack, {
    void Function(double progress)? onProgress,
  }) async {
    final content = await remoteDataSource.downloadPackContent(
      downloadUrl: pack.downloadUrl,
      onProgress: onProgress,
    );

    await localDataSource.saveLanguagePackFile(
      languageCode: pack.languageCode,
      content: content,
      fileFormat: pack.fileFormat,
      expectedSha256: pack.checksumSha256,
    );
  }

  @override
  Future<void> uninstallPack(String languageCodeOrId) async {
    final normalized = languageCodeOrId.toLowerCase().split('-').first;
    if (normalized == 'es' ||
        normalized == 'en' ||
        normalized == 'fr' ||
        normalized == 'de') {
      throw const BuiltInLanguageProtectedException(
        'Cannot uninstall built-in language pack',
      );
    }

    final codesToDelete = <String>{languageCodeOrId};
    if (languageCodeOrId.contains('-')) {
      codesToDelete.add(languageCodeOrId.split('-').first);
    }

    try {
      final catalog = await remoteDataSource.fetchCatalog();
      for (final p in catalog) {
        if (p.id == languageCodeOrId || p.languageCode == languageCodeOrId) {
          codesToDelete.add(p.id);
          codesToDelete.add(p.languageCode);
          if (p.languageCode.contains('-')) {
            codesToDelete.add(p.languageCode.split('-').first);
          }
        }
      }
    } catch (_) {}

    for (final code in codesToDelete) {
      await localDataSource.deleteLanguagePackFile(
        languageCode: code,
        fileFormat: 'json',
      );
      await localDataSource.deleteLanguagePackFile(
        languageCode: code,
        fileFormat: 'yaml',
      );
    }

    final active = await localDataSource.getActiveLanguageCode();
    if (active != null &&
        (codesToDelete.contains(active) || codesToDelete.any((c) => active.startsWith('$c-')))) {
      await localDataSource.setActiveLanguageCode('es');
    }
  }

  @override
  Future<String?> getActiveLanguageCode() async {
    return localDataSource.getActiveLanguageCode();
  }

  @override
  Future<void> setActiveLanguageCode(String languageCode) async {
    await localDataSource.setActiveLanguageCode(languageCode);
  }

  @override
  Future<List<String>> checkForUpdates() async {
    final packs = await getAvailablePacks();
    final updates = <String>[];
    for (final pack in packs) {
      if (pack.isInstalled && !pack.isBuiltIn) {
        // En un entorno real se compara la versión local guardada con el catálogo remoto
      }
    }
    return updates;
  }
}
