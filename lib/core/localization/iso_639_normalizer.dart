/// Normalizador canónico de idiomas según el estándar ISO-639.
/// Resuelve variantes lingüísticas, dialectos regionales y etiquetas de audio original (VO).
class Iso639LanguageNormalizer {
  const Iso639LanguageNormalizer._();

  static const Set<String> _voTags = {
    'v.o.',
    'vo',
    'v.o.s.',
    'vos',
    'qaa',
    'original',
    'und',
    'ov',
    'o.v.',
  };

  static const Map<String, List<String>> _equivalentLanguageCodes = {
    'es': [
      'es', 'spa', 'esp', 'castellano', 'spanish', 'es-es',
      'español', 'espanol', 'spain'
    ],
    'en': [
      'en', 'eng', 'english', 'inglés', 'ingles', 'anglais', 'englisch',
      'en-us', 'en-gb', 'en-au', 'en-ca'
    ],
    'fr': [
      'fr', 'fra', 'fre', 'french', 'français', 'francais', 'v.f.', 'vf',
      'vff', 'vfq', 'doublage', 'france', 'fr-fr', 'fr-ca'
    ],
    'de': [
      'de', 'deu', 'ger', 'german', 'deutsch', 'alemán', 'aleman', 'allemand',
      'synchron', 'germany', 'de-de', 'de-at', 'de-ch'
    ],
    'it': [
      'it', 'ita', 'italian', 'italiano', 'italien', 'italienisch', 'it-it'
    ],
    'pt': [
      'pt', 'por', 'portuguese', 'português', 'portugues', 'brasil', 'brazil',
      'pt-br', 'pt-pt'
    ],
    'ja': [
      'ja', 'jpn', 'japanese', 'jap', 'japonés', 'japones', 'japonais',
      'japanisch', 'anime', 'ja-jp'
    ],
    'ru': ['ru', 'rus', 'russian', 'ruso', 'russisch', 'ru-ru'],
    'zh': ['zh', 'chi', 'zho', 'chinese', 'chino', 'zh-cn', 'zh-tw'],
    'ko': ['ko', 'kor', 'korean', 'coreano', 'ko-kr'],
  };

  static final RegExp _regexA = RegExp(r'[áàäâã]');
  static final RegExp _regexE = RegExp(r'[éèëê]');
  static final RegExp _regexI = RegExp(r'[íìïî]');
  static final RegExp _regexO = RegExp(r'[óòöôõ]');
  static final RegExp _regexU = RegExp(r'[úùüû]');

  /// Limpia diacríticos y acentos de un texto para búsquedas homogéneas.
  static String cleanDiacritics(String text) {
    return text
        .toLowerCase()
        .replaceAll(_regexA, 'a')
        .replaceAll(_regexE, 'e')
        .replaceAll(_regexI, 'i')
        .replaceAll(_regexO, 'o')
        .replaceAll(_regexU, 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('ç', 'c')
        .replaceAll('ß', 'ss');
  }

  /// Determina si un código o título corresponde a una pista en Versión Original (VO).
  static bool isOriginalAudio(String? input) {
    if (input == null) return false;
    final cleaned = cleanDiacritics(input.trim());
    if (cleaned.isEmpty) return false;

    if (_voTags.contains(cleaned)) return true;

    final tokens = cleaned
        .split(RegExp(r'[^a-z0-9.]+'))
        .where((t) => t.isNotEmpty);
    return tokens.any(_voTags.contains);
  }

  /// Retorna el código ISO-639-1 canónico de 2 letras, o `null` si no es reconocido.
  static String? toIso639_1(String? input) {
    if (input == null) return null;
    final raw = input.toLowerCase().trim();
    if (raw.isEmpty) return null;

    final clean = cleanDiacritics(raw);

    for (final entry in _equivalentLanguageCodes.entries) {
      final canonical = entry.key;
      for (final alias in entry.value) {
        final aliasClean = cleanDiacritics(alias);
        if (raw == alias ||
            clean == aliasClean ||
            raw.startsWith('$alias-') ||
            clean.startsWith('$aliasClean-') ||
            raw.startsWith('${alias}_') ||
            clean.startsWith('${aliasClean}_')) {
          return canonical;
        }
      }
    }

    if (clean.length == 2 && RegExp(r'^[a-z]{2}$').hasMatch(clean)) {
      return clean;
    }

    return null;
  }

  /// Retorna el código canónico garantizado, aplicando fallback si es desconocido.
  static String canonicalize(String? input, {String fallback = 'es'}) {
    final resolved = toIso639_1(input);
    if (resolved != null) return resolved;
    return toIso639_1(fallback) ?? fallback;
  }

  /// Determina si un código o título corresponde explícitamente a dialecto Latinoamericano.
  static bool isLatinoDialect(String? input) {
    if (input == null) return false;
    final clean = cleanDiacritics(input.trim());
    if (clean.isEmpty) return false;
    return clean.contains('latino') ||
        clean.contains('latam') ||
        clean.contains('es-419') ||
        clean.contains('es-mx') ||
        clean.contains('mexico') ||
        clean.contains('hispano') ||
        clean == 'lat';
  }

  /// Evalúa si un idioma o título coincide con un idioma objetivo canónico.
  static bool matches(String? candidateLang, String? candidateTitle, String targetLang) {
    final targetCanonical = toIso639_1(targetLang) ?? targetLang.toLowerCase().trim();
    final candidateLangCanonical = toIso639_1(candidateLang);

    if (candidateLangCanonical != null && candidateLangCanonical == targetCanonical) {
      return true;
    }

    final titleRaw = candidateTitle?.toLowerCase().trim() ?? '';
    if (titleRaw.isEmpty) return false;

    final titleClean = cleanDiacritics(titleRaw);
    final titleTokens = titleClean
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.isNotEmpty)
        .toSet();

    final equivalents = _equivalentLanguageCodes[targetCanonical] ?? [targetCanonical];
    for (final eq in equivalents) {
      final eqClean = cleanDiacritics(eq);
      if (titleTokens.contains(eq) || titleTokens.contains(eqClean)) {
        return true;
      }
      if (eq.length >= 5 && (titleRaw.contains(eq) || titleClean.contains(eqClean))) {
        return true;
      }
    }

    return false;
  }
}
