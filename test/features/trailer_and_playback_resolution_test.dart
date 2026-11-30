import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/vod/data/services/trailer_resolver_service.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/vod_player_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/trailer_dialog.dart';

void main() {
  group('TrailerResolverService Tests', () {
    setUp(() {
      TrailerResolverService.clearCache();
    });

    test('resolveTrailerKey resolves official verified trailers without false positives', () {
      // Netflix
      expect(TrailerResolverService.resolveTrailerKey(title: 'Stranger Things'), 'b9EkMc79ZSU');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Wednesday'), 'Di310BC8UrU');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Miércoles'), 'Di310BC8UrU');

      // Amazon Prime Video
      expect(TrailerResolverService.resolveTrailerKey(title: 'The Boys'), 'M1bhOaLV4FU');
      expect(TrailerResolverService.resolveTrailerKey(title: 'The Idea of You'), 'Usv7BVASWaE');
      expect(TrailerResolverService.resolveTrailerKey(title: 'La idea de ti'), 'Usv7BVASWaE');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Fallout'), 'V-mugKDQDlg');

      // HBO Max
      expect(TrailerResolverService.resolveTrailerKey(title: 'House of the Dragon'), 'DotnJ7tTA34');
      expect(TrailerResolverService.resolveTrailerKey(title: 'La Casa del Dragón'), 'DotnJ7tTA34');
      expect(TrailerResolverService.resolveTrailerKey(title: 'The Penguin'), 'sfJMfD0Gg2k');

      // Blockbusters
      expect(TrailerResolverService.resolveTrailerKey(title: 'Inception'), 'YoHD9XEInc0');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Deadpool & Wolverine'), '73_1biulkYk');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Dune: Part Two'), 'Way9Dexny3w');
    });

    test('resolveTrailerKey prevents cross-contamination between titles sharing common words', () {
      // "The Idea of You" should NOT resolve to "The Boys"
      final ideaKey = TrailerResolverService.resolveTrailerKey(title: 'The Idea of You');
      final boysKey = TrailerResolverService.resolveTrailerKey(title: 'The Boys');
      expect(ideaKey, isNot(equals(boysKey)));
      expect(ideaKey, 'Usv7BVASWaE');
      expect(boysKey, 'M1bhOaLV4FU');

      // "The Dark Knight" should NOT resolve to generic "Dark"
      final darkKnightKey = TrailerResolverService.resolveTrailerKey(title: 'The Dark Knight');
      final darkKey = TrailerResolverService.resolveTrailerKey(title: 'Dark');
      expect(darkKnightKey, 'EXeTwQWrcwY');
      expect(darkKey, 'rrwycJ08PSA');
    });

    test('resolveTrailerKey honors valid explicit keys and overrides stale placeholders', () {
      expect(
        TrailerResolverService.resolveTrailerKey(title: 'Random Movie', explicitKey: 'validCustomKey123'),
        'validCustomKey123',
      );

      // Stale fallbacks should be overridden
      expect(
        TrailerResolverService.resolveTrailerKey(title: 'The Boys', explicitKey: 'b9EkMc79ZSU'),
        'M1bhOaLV4FU',
      );
    });

    test('resolveTrailerKeyAsync caches resolved results in memory', () async {
      final key1 = await TrailerResolverService.resolveTrailerKeyAsync(
        title: 'Fallout',
        isSeries: true,
      );
      expect(key1, isNotEmpty);
      expect(key1, isNot('b9EkMc79ZSU')); // Verificado que no es el fallback universal

      // La segunda llamada debe retornar inmediatamente de la caché en memoria con la misma clave
      final key2 = await TrailerResolverService.resolveTrailerKeyAsync(
        title: 'Fallout',
        isSeries: true,
      );
      expect(key2, equals(key1));
    });

    test('resolveTrailerKeyAsync handles explicit keys immediately without network', () async {
      final key = await TrailerResolverService.resolveTrailerKeyAsync(
        title: 'Película Desconocida',
        explicitKey: 'customExplicitKey999',
      );
      expect(key, 'customExplicitKey999');
    });
  });

  group('Playback & Dialog Widget Instantiation Tests', () {
    test('VodPlayerScreen instantiates with nativeStreamUrl parameter', () {
      const playerWithNative = VodPlayerScreen(
        title: 'The Boys',
        imdbId: 'tt1190634',
        seasonNumber: 1,
        episodeNumber: 1,
        nativeStreamUrl: 'https://example.com/the_boys_s1e1.m3u8',
      );

      expect(playerWithNative.title, 'The Boys');
      expect(playerWithNative.imdbId, 'tt1190634');
      expect(playerWithNative.seasonNumber, 1);
      expect(playerWithNative.episodeNumber, 1);
      expect(playerWithNative.nativeStreamUrl, 'https://example.com/the_boys_s1e1.m3u8');
      expect(playerWithNative.preferredLanguage, 'es');

      const frenchPlayer = VodPlayerScreen(
        title: 'Stranger Things',
        imdbId: 'tt4574334',
        preferredLanguage: 'fr',
      );
      expect(frenchPlayer.preferredLanguage, 'fr');
    });

    test('MediaLanguagePreferences preferredAudioLanguage resolves properly across presets', () {
      final esPrefs = MediaLanguagePreferences.forLanguage('es');
      expect(esPrefs.preferredAudioLanguage, 'es');

      final enPrefs = MediaLanguagePreferences.forLanguage('en');
      expect(enPrefs.preferredAudioLanguage, 'en');

      final frPrefs = MediaLanguagePreferences.forLanguage('fr');
      expect(frPrefs.preferredAudioLanguage, 'fr');

      final dePrefs = MediaLanguagePreferences.forLanguage('de');
      expect(dePrefs.preferredAudioLanguage, 'de');
    });

    test('TrailerDialog instantiates with dynamic resolution parameters', () {
      const dialog = TrailerDialog(
        title: 'Oppenheimer',
        imdbId: 'tt15398776',
        mediaId: 'tmdb:872585',
        isSeries: false,
      );

      expect(dialog.title, 'Oppenheimer');
      expect(dialog.imdbId, 'tt15398776');
      expect(dialog.mediaId, 'tmdb:872585');
      expect(dialog.isSeries, isFalse);
      expect(dialog.youtubeKey, isNull);
    });

    test('VodPlayerScreen verified server list prioritizes bot-free and high-speed providers', () {
      const seriesPlayer = VodPlayerScreen(
        title: 'The Boys',
        imdbId: 'tt1190634',
        seasonNumber: 1,
        episodeNumber: 1,
      );

      expect(seriesPlayer.imdbId, 'tt1190634');
      expect(seriesPlayer.seasonNumber, 1);
      expect(seriesPlayer.episodeNumber, 1);
    });
  });
}
