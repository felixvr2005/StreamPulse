import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/vod/data/services/ad_shield_engine.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/vod_player_isolation_helper.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/vod_server_resolver_helper.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/vod_player_overlays.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/vod_web_player_fallback.dart';

void main() {
  group('VodServerResolverHelper Unit Tests', () {
    final adShield = AdShieldEngine();

    test('isKnownAd identifies known malicious/ad domains', () {
      expect(VodServerResolverHelper.isKnownAd('https://adsterra.com/pop'), isTrue);
      expect(VodServerResolverHelper.isKnownAd('https://lizalive.com/watch'), isTrue);
      expect(VodServerResolverHelper.isKnownAd('https://bet365.com/landing'), isTrue);
      expect(VodServerResolverHelper.isKnownAd('https://vidlink.pro/movie/tt1234567'), isFalse);
    });

    test('isRealHlsStream detects valid .m3u8 streams and filters ads', () {
      expect(
        VodServerResolverHelper.isRealHlsStream('https://cdn.streampulse.tv/hls/master.m3u8', adShield),
        isTrue,
      );
      expect(
        VodServerResolverHelper.isRealHlsStream('https://adsterra.com/stream.m3u8', adShield),
        isFalse,
      );
      expect(
        VodServerResolverHelper.isRealHlsStream('https://cdn.streampulse.tv/video.mp4', adShield),
        isFalse,
      );
    });

    test('getLanguageFlag and getLanguageName force es-419 to strict Castellano Spain', () {
      expect(VodServerResolverHelper.getLanguageFlag('es'), '🇪🇸');
      expect(VodServerResolverHelper.getLanguageFlag('es-419'), '🇪🇸');
      expect(VodServerResolverHelper.getLanguageFlag('en'), '🇬🇧');
      expect(VodServerResolverHelper.getLanguageFlag('fr'), '🇫🇷');
      expect(VodServerResolverHelper.getLanguageFlag('de'), '🇩🇪');
      expect(VodServerResolverHelper.getLanguageFlag('it'), '🇮🇹');
      expect(VodServerResolverHelper.getLanguageFlag('pt'), '🇵🇹');
      expect(VodServerResolverHelper.getLanguageFlag('ja'), '🇯🇵');

      expect(VodServerResolverHelper.getLanguageName('es'), 'Español (España • Castellano)');
      expect(VodServerResolverHelper.getLanguageName('es-419'), 'Español (España • Castellano)');
      expect(VodServerResolverHelper.getLanguageName('en'), 'English (V.O.)');
      expect(VodServerResolverHelper.getLanguageName('fr'), 'Français');
      expect(VodServerResolverHelper.getLanguageName('de'), 'Deutsch');
      expect(VodServerResolverHelper.getLanguageName('it'), 'Italiano');
      expect(VodServerResolverHelper.getLanguageName('pt'), 'Português');
      expect(VodServerResolverHelper.getLanguageName('ja'), '日本語');
    });

    test('generateAudioTrackSelectorScript produces executable script with strict Castellano & Latino exclusion', () {
      final esScript = VodServerResolverHelper.generateAudioTrackSelectorScript('es');
      expect(esScript, contains('castellano'));
      expect(esScript, contains('applyAudioSelection'));

      final enScript = VodServerResolverHelper.generateAudioTrackSelectorScript('en');
      expect(enScript, contains('english'));
    });

    test('resolveServers prioritizes verified Castellano mirrors for es and redirects es-419 to es', () {
      final esServers = VodServerResolverHelper.resolveServers(
        imdbId: 'tt0111161',
        activeLanguage: 'es',
      );
      expect(esServers.first['shortName'], 'UnlimPlay');
      expect(esServers.first['name'], startsWith('Servidor 1'));
      expect(esServers.first['url'], contains('espa%C3%B1ol'));
      expect(esServers[1]['shortName'], 'Embed69 ESP');
      expect(esServers[1]['url'], 'https://embed69.org/f/tt0111161');
      expect(esServers[2]['name'], startsWith('Servidor 3'));

      final latServers = VodServerResolverHelper.resolveServers(
        imdbId: 'tt0111161',
        activeLanguage: 'es-419',
      );
      expect(latServers.first['shortName'], 'UnlimPlay');
      expect(latServers[1]['shortName'], 'Embed69 ESP');
      expect(latServers.any((s) => s['url']!.contains('espa%C3%B1ol')), isTrue);
    });

    test('MediaLanguagePreferences strictly rejects Latino tracks for Castellano & maps es-419 to Castellano', () {
      expect(
        MediaLanguagePreferences.matchesLanguage('es', 'Español Castellano', ['castellano']),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('es', 'Español Latino', ['castellano']),
        isFalse,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage('es', 'Español Latino', ['es']),
        isFalse,
      );
      expect(
        MediaLanguagePreferences.forLanguage('es-419').preferredAudioLanguages,
        contains('castellano'),
      );
      expect(VodServerResolverHelper.normalizeAppLanguage('es-419'), 'es');
    });

    test('resolveServers prioritizes verified live mirrors for en and multi-audio without dead vidlink/vidsrc.xyz', () {
      final enServers = VodServerResolverHelper.resolveServers(
        imdbId: 'tt0111161',
        activeLanguage: 'en',
      );
      expect(enServers.first['shortName'], 'AutoEmbed Fast');
      expect(enServers.any((s) => s['url']!.contains('vidlink.pro')), isFalse);

      final frServers = VodServerResolverHelper.resolveServers(
        imdbId: 'tt0111161',
        activeLanguage: 'fr',
      );
      expect(frServers.first['shortName'], 'AutoEmbed Fast');
      expect(frServers.any((s) => s['url']!.contains('vidsrc.to')), isTrue);
    });

    test('buildBaseServers constructs verified live HTTP-200 mirrors for movies and TV series', () {
      final movieBase = VodServerResolverHelper.buildBaseServers(
        imdbId: 'tt0111161',
        activeLanguage: 'es',
      );
      expect(movieBase.length, greaterThanOrEqualTo(6));
      expect(movieBase.first['url'], 'https://player.autoembed.me/embed/movie/tt0111161');
      expect(movieBase.any((s) => s['url']!.contains('https://vidsrc.to/embed/movie/tt0111161')), isTrue);

      final tvResolved = VodServerResolverHelper.resolveServers(
        imdbId: 'tt0903747',
        activeLanguage: 'es',
        seasonNumber: 1,
        episodeNumber: 1,
      );
      expect(tvResolved.length, greaterThanOrEqualTo(8));
      expect(tvResolved.any((s) => s['url'] == 'https://embed69.org/f/tt0903747-1x01'), isTrue);
      expect(tvResolved.any((s) => s['url']!.contains('https://vidsrc.to/embed/tv/tt0903747/1/1')), isTrue);
    });
  });

  group('VodWebPlayerFallback Widget Tests', () {
    testWidgets('renders title, server, language badge, and handles callbacks', (tester) async {
      bool openExternalCalled = false;
      bool openNativeCalled = false;
      bool nextServerCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VodWebPlayerFallback(
              title: 'Interstellar',
              serverName: 'Servidor 1 (VidLink Pro)',
              serverShortName: 'VidLink Pro',
              serverDesc: 'Reproductor 4K sin anuncios',
              serverUrl: 'https://vidlink.pro/movie/tt0816692',
              activeLanguageFlag: '🇪🇸',
              currentLanguageName: 'Español',
              nativeStreamUrl: 'https://cdn.streampulse.tv/direct.m3u8',
              onOpenExternal: () => openExternalCalled = true,
              onOpenNativePlayer: () => openNativeCalled = true,
              onNextServer: () => nextServerCalled = true,
            ),
          ),
        ),
      );

      // Verify content is rendered
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('VidLink Pro'), findsOneWidget);
      expect(find.text('🇪🇸 Español'), findsOneWidget);
      expect(find.text('AdShield Protegido'), findsOneWidget);
      expect(find.text('Reproductor 4K sin anuncios'), findsOneWidget);

      // Tap main playback button
      await tester.tap(find.text('Iniciar Reproducción en Pantalla Completa'));
      await tester.pump();
      expect(openExternalCalled, isTrue);

      // Tap native player button
      await tester.tap(find.text('Reproducir vía HLS Directo'));
      await tester.pump();
      expect(openNativeCalled, isTrue);

      // Tap next server button
      await tester.tap(find.text('Cambiar a Servidor / Espejo Alternativo'));
      await tester.pump();
      expect(nextServerCalled, isTrue);
    });
  });

  group('VodPlayerIsolationHelper Unit Tests', () {
    test('generatePlayerIsolationCss produces 100vw/100vh reset and hides furniture', () {
      final css = VodPlayerIsolationHelper.generatePlayerIsolationCss();
      expect(css, contains('100vw !important'));
      expect(css, contains('100vh !important'));
      expect(css, contains('background-color: #000000 !important'));
      expect(css, contains('.site-header'));
      expect(css, contains('#player'));
      expect(css, contains('z-index: 2147483640 !important'));
    });

    test('generatePlayerIsolationJs includes idempotency guard and pause flags', () {
      final js = VodPlayerIsolationHelper.generatePlayerIsolationJs();
      expect(js, contains('window.__spIsolationInitialized'));
      expect(js, contains('window.__spIsolationPaused'));
      expect(js, contains('hasTriggeredBigPlay'));
      expect(js, contains('playsinline'));
    });

    test('generatePauseWebViewJs and generateResumeWebViewJs toggle isolation state', () {
      final pauseJs = VodPlayerIsolationHelper.generatePauseWebViewJs();
      final resumeJs = VodPlayerIsolationHelper.generateResumeWebViewJs();
      expect(pauseJs, contains('window.__spIsolationPaused = true'));
      expect(pauseJs, contains('v.pause()'));
      expect(resumeJs, contains('window.__spIsolationPaused = false'));
    });
  });

  group('VodCollapsedMenuButton Widget Tests', () {
    testWidgets('renders button with icon and text, triggers onTap callback', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                VodCollapsedMenuButton(onTap: () => tapped = true),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Menú'), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      await tester.tap(find.text('Menú'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
