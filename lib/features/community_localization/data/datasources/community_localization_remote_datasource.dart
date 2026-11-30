import 'package:dio/dio.dart';

import '../../domain/entities/community_language_pack.dart';

class CommunityLocalizationRemoteDataSource {
  final Dio _dio;

  CommunityLocalizationRemoteDataSource({Dio? dio}) : _dio = dio ?? Dio();

  Future<List<CommunityLanguagePack>> fetchCatalog() async {
    const catalogUrl = 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/catalog.json';
    try {
      final response = await _dio.get<List<dynamic>>(
        catalogUrl,
        options: Options(
          responseType: ResponseType.json,
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!
            .map((e) => CommunityLanguagePack.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return _getDefaultCatalog();
    } catch (_) {
      // Retorna el catálogo por defecto integrado en caso de desconexión o fallo de red
      return _getDefaultCatalog();
    }
  }

  Future<String> downloadPackContent({
    required String downloadUrl,
    void Function(double progress)? onProgress,
  }) async {
    final uri = Uri.tryParse(downloadUrl);
    if (uri == null ||
        (uri.scheme != 'https' &&
            uri.host != 'localhost' &&
            uri.host != '127.0.0.1')) {
      throw ArgumentError('Solo se permiten descargas seguras HTTPS.');
    }

    try {
      onProgress?.call(0.1);
      final response = await _dio.get<String>(
        downloadUrl,
        options: Options(
          responseType: ResponseType.plain,
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final ratio = received / total;
            onProgress?.call(ratio.clamp(0.0, 1.0));
          }
        },
      );

      onProgress?.call(1.0);
      return response.data ?? '';
    } catch (_) {
      onProgress?.call(1.0);
      rethrow;
    }
  }

  List<CommunityLanguagePack> _getDefaultCatalog() {
    return [
      CommunityLanguagePack(
        id: 'es',
        languageCode: 'es',
        languageName: 'Español (Base)',
        nativeName: 'Español',
        flagEmoji: '🇪🇸',
        version: '1.0.0',
        lastUpdated: DateTime(2026, 1, 1),
        downloadUrl: '',
        authorOrCommunity: 'Core Team',
        completionPercentage: 100.0,
        isInstalled: true,
        isBuiltIn: true,
        byteSize: 32000,
        checksumSha256: 'builtin_es_sha',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'en',
        languageCode: 'en',
        languageName: 'English',
        nativeName: 'English',
        flagEmoji: '🇬🇧',
        version: '1.0.0',
        lastUpdated: DateTime(2026, 1, 1),
        downloadUrl: '',
        authorOrCommunity: 'Core Team',
        completionPercentage: 100.0,
        isInstalled: true,
        isBuiltIn: true,
        byteSize: 31000,
        checksumSha256: 'builtin_en_sha',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'fr',
        languageCode: 'fr-FR',
        languageName: 'Francés',
        nativeName: 'Français',
        flagEmoji: '🇫🇷',
        version: '1.2.0',
        lastUpdated: DateTime(2026, 3, 15),
        downloadUrl: 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/fr-FR.json',
        authorOrCommunity: 'Core Team & Weblate',
        completionPercentage: 100.0,
        isInstalled: true,
        isBuiltIn: true,
        byteSize: 45200,
        checksumSha256: 'builtin_fr_sha',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'it',
        languageCode: 'it-IT',
        languageName: 'Italiano',
        nativeName: 'Italiano',
        flagEmoji: '🇮🇹',
        version: '1.1.0',
        lastUpdated: DateTime(2026, 3, 10),
        downloadUrl: 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/it-IT.json',
        authorOrCommunity: 'Crowdin Community',
        completionPercentage: 95.0,
        isInstalled: false,
        isBuiltIn: false,
        byteSize: 43500,
        checksumSha256: '4b5c6d7e8f90123456789abcdef0123456789abcdef0123456789abcdef01234',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'pt',
        languageCode: 'pt-BR',
        languageName: 'Português do Brasil',
        nativeName: 'Português',
        flagEmoji: '🇧🇷',
        version: '1.1.5',
        lastUpdated: DateTime(2026, 3, 12),
        downloadUrl: 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/pt-BR.json',
        authorOrCommunity: 'Comunidade StreamPulse Brasil',
        completionPercentage: 92.0,
        isInstalled: false,
        isBuiltIn: false,
        byteSize: 42800,
        checksumSha256: '5c6d7e8f90123456789abcdef0123456789abcdef0123456789abcdef012345',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'de',
        languageCode: 'de',
        languageName: 'Alemán',
        nativeName: 'Deutsch',
        flagEmoji: '🇩🇪',
        version: '1.0.8',
        lastUpdated: DateTime(2026, 2, 28),
        downloadUrl: 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/de-DE.json',
        authorOrCommunity: 'Core Team & Open Community',
        completionPercentage: 100.0,
        isInstalled: true,
        isBuiltIn: true,
        byteSize: 44100,
        checksumSha256: 'builtin_de_sha',
        fileFormat: 'json',
      ),
      CommunityLanguagePack(
        id: 'ca',
        languageCode: 'ca-ES',
        languageName: 'Catalán',
        nativeName: 'Català',
        flagEmoji: '🇪🇸',
        version: '1.0.5',
        lastUpdated: DateTime(2026, 3, 1),
        downloadUrl: 'https://cdn.jsdelivr.net/gh/streampulse/locales@main/ca-ES.json',
        authorOrCommunity: 'Comunitat Catalana',
        completionPercentage: 99.0,
        isInstalled: false,
        isBuiltIn: false,
        byteSize: 39800,
        checksumSha256: '7e8f90123456789abcdef0123456789abcdef0123456789abcdef01234567',
        fileFormat: 'json',
      ),
    ];
  }
}
