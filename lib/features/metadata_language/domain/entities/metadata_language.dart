/// Catálogo de idiomas soportados para metadatos, sinopsis y fichas técnicas.
enum MetadataLanguage {
  spanishSpain(
    code: 'es-ES',
    displayName: 'Español (España)',
    nativeName: 'Español (España)',
    flagEmoji: '🇪🇸',
  ),
  englishUs(
    code: 'en-US',
    displayName: 'Inglés (EE. UU.)',
    nativeName: 'English (US)',
    flagEmoji: '🇺🇸',
  ),
  englishUk(
    code: 'en-GB',
    displayName: 'Inglés (Reino Unido)',
    nativeName: 'English (UK)',
    flagEmoji: '🇬🇧',
  ),
  french(
    code: 'fr-FR',
    displayName: 'Francés',
    nativeName: 'Français',
    flagEmoji: '🇫🇷',
  ),
  german(
    code: 'de-DE',
    displayName: 'Alemán',
    nativeName: 'Deutsch',
    flagEmoji: '🇩🇪',
  ),
  italian(
    code: 'it-IT',
    displayName: 'Italiano',
    nativeName: 'Italiano',
    flagEmoji: '🇮🇹',
  ),
  portugueseBrazil(
    code: 'pt-BR',
    displayName: 'Portugués (Brasil)',
    nativeName: 'Português (BR)',
    flagEmoji: '🇧🇷',
  ),
  portuguesePortugal(
    code: 'pt-PT',
    displayName: 'Portugués (Portugal)',
    nativeName: 'Português (PT)',
    flagEmoji: '🇵🇹',
  ),
  japanese(
    code: 'ja-JP',
    displayName: 'Japonés',
    nativeName: '日本語',
    flagEmoji: '🇯🇵',
  ),
  korean(
    code: 'ko-KR',
    displayName: 'Coreano',
    nativeName: '한국어',
    flagEmoji: '🇰🇷',
  );

  final String code;
  final String displayName;
  final String nativeName;
  final String flagEmoji;

  const MetadataLanguage({
    required this.code,
    required this.displayName,
    required this.nativeName,
    required this.flagEmoji,
  });

  /// Resuelve el idioma a partir de su código BCP 47 / ISO, con fallback seguro a español.
  static MetadataLanguage fromCode(String? code) {
    if (code == null || code.trim().isEmpty) {
      return MetadataLanguage.spanishSpain;
    }
    final normalized = code.trim().toLowerCase().replaceAll('_', '-');
    for (final lang in MetadataLanguage.values) {
      if (lang.code.toLowerCase() == normalized) {
        return lang;
      }
    }

    // Coincidencia por prefijo (ej. 'es' -> 'es-ES', 'en' -> 'en-US', 'fr' -> 'fr-FR')
    final prefix = normalized.split('-').first;
    for (final lang in MetadataLanguage.values) {
      if (lang.code.toLowerCase().startsWith(prefix)) {
        return lang;
      }
    }

    return MetadataLanguage.spanishSpain;
  }
}
