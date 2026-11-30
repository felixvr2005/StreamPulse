import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/localization/iso_639_normalizer.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';

void main() {
  group('Iso639LanguageNormalizer Tests', () {
    test('normalizes Castellano Spain variants to "es" and excludes Latino dialects', () {
      final variants = [
        'es',
        'es-es',
        'castellano',
        'spanish',
        'spa',
        'esp',
        'español',
        'espanol',
      ];
      for (final variant in variants) {
        expect(
          Iso639LanguageNormalizer.canonicalize(variant),
          equals('es'),
          reason: 'Failed for $variant',
        );
      }
      expect(Iso639LanguageNormalizer.isLatinoDialect('es-419'), isTrue);
      expect(Iso639LanguageNormalizer.isLatinoDialect('latino'), isTrue);
      expect(Iso639LanguageNormalizer.isLatinoDialect('hispano'), isTrue);
      expect(Iso639LanguageNormalizer.isLatinoDialect('es-ES'), isFalse);
      expect(Iso639LanguageNormalizer.toIso639_1('latino'), isNull);
    });

    test('normalizes English variants and dialects to canonical "en"', () {
      final variants = [
        'en',
        'en-us',
        'en-gb',
        'english',
        'eng',
        'inglés',
        'ingles',
        'anglais',
        'englisch',
      ];
      for (final variant in variants) {
        expect(
          Iso639LanguageNormalizer.canonicalize(variant),
          equals('en'),
          reason: 'Failed for $variant',
        );
      }
    });

    test('normalizes French variants and dialects to canonical "fr"', () {
      final variants = [
        'fr',
        'fr-fr',
        'fr-ca',
        'french',
        'fra',
        'fre',
        'français',
        'francais',
        'v.f.',
        'vf',
        'vff',
        'vfq',
      ];
      for (final variant in variants) {
        expect(
          Iso639LanguageNormalizer.canonicalize(variant),
          equals('fr'),
          reason: 'Failed for $variant',
        );
      }
    });

    test('normalizes German variants and dialects to canonical "de"', () {
      final variants = [
        'de',
        'de-de',
        'de-at',
        'german',
        'deu',
        'ger',
        'deutsch',
        'alemán',
        'aleman',
        'allemand',
      ];
      for (final variant in variants) {
        expect(
          Iso639LanguageNormalizer.canonicalize(variant),
          equals('de'),
          reason: 'Failed for $variant',
        );
      }
    });

    test('strips diacritics and case sensitivity correctly', () {
      expect(Iso639LanguageNormalizer.canonicalize('  ESPAÑOL  '), equals('es'));
      expect(Iso639LanguageNormalizer.canonicalize('Français'), equals('fr'));
      expect(Iso639LanguageNormalizer.canonicalize('ALEMÁN'), equals('de'));
      expect(Iso639LanguageNormalizer.canonicalize('Inglés'), equals('en'));
    });

    test('identifies original audio (VO) tags', () {
      final voTags = ['v.o.', 'vo', 'qaa', 'original', 'und', 'v.o.s.', 'vos'];
      for (final tag in voTags) {
        expect(
          Iso639LanguageNormalizer.isOriginalAudio(tag),
          isTrue,
          reason: 'Expected $tag to be recognized as original audio',
        );
      }

      expect(Iso639LanguageNormalizer.isOriginalAudio('es'), isFalse);
      expect(Iso639LanguageNormalizer.isOriginalAudio('english'), isFalse);
      expect(Iso639LanguageNormalizer.isOriginalAudio(null), isFalse);
    });

    test('falls back safely for unknown or null inputs', () {
      expect(Iso639LanguageNormalizer.canonicalize(null), equals('es'));
      expect(Iso639LanguageNormalizer.canonicalize(''), equals('es'));
      expect(
        Iso639LanguageNormalizer.canonicalize('unknown_lang_xyz', fallback: 'en'),
        equals('en'),
      );
      expect(
        Iso639LanguageNormalizer.toIso639_1('unknown_lang_xyz'),
        isNull,
      );
    });

    test('MediaLanguagePreferences.matchesLanguage leverages Iso639LanguageNormalizer', () {
      expect(
        MediaLanguagePreferences.matchesLanguage('es-419', 'Película Latino', ['es']),
        isFalse,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('es-ES', 'Audio España', ['es']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('Castellano', null, ['es']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('en-US', 'English audio', ['en']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('de-DE', 'Deutscher Ton', ['de']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('fr-FR', 'Piste Française', ['fr']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('ja', 'Anime Original [qaa]', ['ja']),
        isTrue,
      );
    });
  });
}
