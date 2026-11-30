import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:iptv_stream_app/features/community_localization/data/datasources/builtin_translations.dart';
import 'package:iptv_stream_app/features/community_localization/data/datasources/community_localization_local_datasource.dart';
import 'package:iptv_stream_app/features/community_localization/data/datasources/community_localization_remote_datasource.dart';
import 'package:iptv_stream_app/features/community_localization/data/repositories/community_localization_repository_impl.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/player/domain/services/track_selector_service.dart';

void main() {
  group('Prompt 89: 4 Native Languages (ES, EN, FR, DE) Built-in Translations', () {
    test('BuiltInTranslations defines full dictionaries for Spanish, English, French and German', () {
      expect(BuiltInTranslations.spanish, isNotEmpty);
      expect(BuiltInTranslations.english, isNotEmpty);
      expect(BuiltInTranslations.french, isNotEmpty);
      expect(BuiltInTranslations.german, isNotEmpty);

      const requiredKeys = [
        'app.title',
        'home.title',
        'home.drawer.catalog',
        'home.drawer.settings',
        'home.drawer.live_tv',
        'home.drawer.movies',
        'home.drawer.series',
        'search.hint',
        'common.cancel',
        'common.confirm',
        'common.save',
        'player.play',
        'player.pause',
        'player.subtitles',
        'player.audio_tracks',
      ];

      for (final key in requiredKeys) {
        expect(BuiltInTranslations.spanish.containsKey(key), isTrue,
            reason: 'Spanish missing key: $key');
        expect(BuiltInTranslations.english.containsKey(key), isTrue,
            reason: 'English missing key: $key');
        expect(BuiltInTranslations.french.containsKey(key), isTrue,
            reason: 'French missing key: $key');
        expect(BuiltInTranslations.german.containsKey(key), isTrue,
            reason: 'German missing key: $key');
      }
    });

    test('CommunityLocalizationRepositoryImpl loads all 4 languages natively offline', () async {
      final repo = CommunityLocalizationRepositoryImpl(
        localDataSource: CommunityLocalizationLocalDataSource(),
        remoteDataSource: CommunityLocalizationRemoteDataSource(),
      );

      final esTranslations = await repo.loadTranslationsForLanguage('es');
      expect(esTranslations.translate('home.title'), equals('Inicio'));

      final enTranslations = await repo.loadTranslationsForLanguage('en');
      expect(enTranslations.translate('home.title'), equals('Home'));

      final frTranslations = await repo.loadTranslationsForLanguage('fr');
      expect(frTranslations.translate('home.title'), equals('Accueil'));

      final deTranslations = await repo.loadTranslationsForLanguage('de');
      expect(deTranslations.translate('home.title'), equals('Startseite'));

      // Regional & dialect normalization tolerance (e.g. en-US, es_ES, fr_FR, de-DE)
      final enUsTranslations = await repo.loadTranslationsForLanguage('en-US');
      expect(enUsTranslations.translate('home.title'), equals('Home'));

      final esEsTranslations = await repo.loadTranslationsForLanguage('es_ES');
      expect(esEsTranslations.translate('home.title'), equals('Inicio'));

      final frFrTranslations = await repo.loadTranslationsForLanguage('fr_FR');
      expect(frFrTranslations.translate('home.title'), equals('Accueil'));

      final deDeTranslations = await repo.loadTranslationsForLanguage('de-DE');
      expect(deDeTranslations.translate('home.title'), equals('Startseite'));
    });
  });

  group('Prompt 89: Robust Audio Track Language Matching (Zero Random Audio)', () {
    test('matchesLanguage accurately identifies Spanish tracks with accents and dialects', () {
      expect(MediaLanguagePreferences.matchesLanguage('spa', null, ['es']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('es', null, ['es']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Español (España)', ['es']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Audio Castellano 5.1', ['es']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Spanish [Stereo]', ['es']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Latino (Audio 2)', ['es']), isFalse);
      expect(MediaLanguagePreferences.matchesLanguage('es-419', 'Audio Latino', ['es']), isFalse);
    });

    test('matchesLanguage accurately identifies English tracks', () {
      expect(MediaLanguagePreferences.matchesLanguage('eng', null, ['en']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('en-US', null, ['en']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'English Original Audio', ['en']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Audio Inglés', ['en']), isTrue);
    });

    test('matchesLanguage accurately identifies French tracks with accents and diacritics', () {
      expect(MediaLanguagePreferences.matchesLanguage('fre', null, ['fr']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('fra', null, ['fr']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('fr-FR', null, ['fr']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Français (V.O.)', ['fr']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'French Audio Track', ['fr']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Version Française', ['fr']), isTrue);
    });

    test('matchesLanguage accurately identifies German tracks', () {
      expect(MediaLanguagePreferences.matchesLanguage('ger', null, ['de']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('deu', null, ['de']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage('de-DE', null, ['de']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Deutsch 5.1 Surround', ['de']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'German Audio', ['de']), isTrue);
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Audio Alemán', ['de']), isTrue);
    });

    test('matchesLanguage rejects false positives on common words containing 3-letter codes', () {
      // 'Spatial Audio 5.1' contains 'spa', but must not be identified as Spanish
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Spatial Audio 5.1', ['es']), isFalse);

      // 'High Frequency Stereo' contains 'fre', but must not be identified as French
      expect(MediaLanguagePreferences.matchesLanguage(null, 'High Frequency Stereo', ['fr']), isFalse);

      // 'Danger Zone Soundtrack' contains 'ger', but must not be identified as German
      expect(MediaLanguagePreferences.matchesLanguage(null, 'Danger Zone Soundtrack', ['de']), isFalse);
    });
  });

  group('Prompt 89: TrackSelectorService Deterministic Audio Auto-Selection', () {
    const selector = TrackSelectorService();

    final testTracks = [
      const AudioTrack('1', 'English [Original]', 'eng'),
      const AudioTrack('2', 'Español (Castellano)', 'spa'),
      const AudioTrack('3', 'Français (Doublage)', 'fra'),
      const AudioTrack('4', 'Deutsch (Synchron)', 'deu'),
    ];

    test('selects Spanish track deterministically when Spanish is preferred even if English is track 1', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es', 'spa', 'castellano', 'en'],
      );

      final selected = selector.selectBestAudioTrack(testTracks, prefs);
      expect(selected, isNotNull);
      expect(selected!.id, equals('2'));
      expect(selected.language, equals('spa'));
    });

    test('selects French track deterministically when French is preferred', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['fr', 'fra', 'french', 'en', 'es'],
      );

      final selected = selector.selectBestAudioTrack(testTracks, prefs);
      expect(selected, isNotNull);
      expect(selected!.id, equals('3'));
      expect(selected.language, equals('fra'));
    });

    test('selects German track deterministically when German is preferred', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['de', 'deu', 'german', 'en', 'es'],
      );

      final selected = selector.selectBestAudioTrack(testTracks, prefs);
      expect(selected, isNotNull);
      expect(selected!.id, equals('4'));
      expect(selected.language, equals('deu'));
    });

    test('selects English track deterministically when English is preferred', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['en', 'eng', 'english', 'es'],
      );

      final selected = selector.selectBestAudioTrack(testTracks, prefs);
      expect(selected, isNotNull);
      expect(selected!.id, equals('1'));
      expect(selected.language, equals('eng'));
    });

    test('matches tracks with missing language tag using title accurately', () {
      final tracksWithoutLang = [
        const AudioTrack('10', 'Audio 1 - English Stereo', null),
        const AudioTrack('20', 'Audio 2 - Español 5.1', null),
        const AudioTrack('30', 'Audio 3 - Français', null),
        const AudioTrack('40', 'Audio 4 - Deutsch', null),
      ];

      const spanishPrefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es', 'spa', 'castellano'],
      );
      expect(selector.selectBestAudioTrack(tracksWithoutLang, spanishPrefs)?.id, equals('20'));

      const germanPrefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['de', 'deu', 'german'],
      );
      expect(selector.selectBestAudioTrack(tracksWithoutLang, germanPrefs)?.id, equals('40'));

      const frenchPrefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['fr', 'fra', 'french'],
      );
      expect(selector.selectBestAudioTrack(tracksWithoutLang, frenchPrefs)?.id, equals('30'));
    });
  });
}
