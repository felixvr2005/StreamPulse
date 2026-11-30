import '../entities/community_language_pack.dart';
import '../entities/dynamic_translations.dart';

class BuiltInLanguageProtectedException implements Exception {
  final String message;
  const BuiltInLanguageProtectedException(this.message);

  @override
  String toString() => 'BuiltInLanguageProtectedException: $message';
}

class ChecksumMismatchException implements Exception {
  final String message;
  const ChecksumMismatchException(this.message);

  @override
  String toString() => 'ChecksumMismatchException: $message';
}

abstract class CommunityLocalizationRepository {
  Future<List<CommunityLanguagePack>> getAvailablePacks();
  Future<DynamicTranslations> loadTranslationsForLanguage(String languageCode);
  Future<void> downloadAndInstallPack(
    CommunityLanguagePack pack, {
    void Function(double progress)? onProgress,
  });
  Future<void> uninstallPack(String languageCode);
  Future<String?> getActiveLanguageCode();
  Future<void> setActiveLanguageCode(String languageCode);
  Future<List<String>> checkForUpdates();
}
