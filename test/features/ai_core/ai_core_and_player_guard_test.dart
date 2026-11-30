import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/features/ai_core/domain/entities/ai_telemetry_models.dart';
import 'package:iptv_stream_app/features/ai_core/domain/services/ai_ml_engine.dart';
import 'package:iptv_stream_app/features/ai_core/domain/services/ai_network_healer.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/domain/services/media_deduplicator.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/player_launch_coordinator.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/vod_player_frame_helper.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(Options());
  });

  group('AiMlEngine (Online SGD + Castellano Reward Shaping)', () {
    const engine = AiMlEngine();

    test('computes strong positive reward for fast Castellano 60fps and heavy penalty for Latino/black screen', () {
      final goodReward = engine.computeReward(
        outcome: AiServerOutcome.success,
        ttfbMs: 210,
        fpsAvg: 60.0,
        stallCount: 0,
        audioLangDetected: 'es-ES',
        expectsCastellano: true,
      );
      final latinoReward = engine.computeReward(
        outcome: AiServerOutcome.latinoWrongAudio,
        ttfbMs: 200,
        fpsAvg: 60.0,
        stallCount: 0,
        audioLangDetected: 'es-419',
        expectsCastellano: true,
      );
      final blackReward = engine.computeReward(
        outcome: AiServerOutcome.blackScreen,
        ttfbMs: 4000,
        fpsAvg: 0.0,
        stallCount: 3,
        audioLangDetected: 'unknown',
        expectsCastellano: true,
      );

      expect(goodReward, greaterThan(0.8));
      expect(latinoReward, equals(-1.0));
      expect(blackReward, lessThan(-0.7));
    });

    test('scores Castellano verified server strictly higher than open-circuit or Latino server', () {
      const weights = AiModelWeights();
      const goodServer = AiServerTelemetry(
        serverKey: 'Embed69 ESP',
        baseHost: 'embed69.org',
        alphaSuccess: 8.0,
        betaFailure: 1.0,
        emaLatencyMs: 220.0,
        totalAttempts: 6,
        castellanoVerifiedCount: 5,
      );
      final brokenServer = AiServerTelemetry(
        serverKey: 'BadHost',
        baseHost: 'bad.invalid',
        alphaSuccess: 1.0,
        betaFailure: 5.0,
        emaLatencyMs: 4200.0,
        totalAttempts: 4,
        blackScreenCount: 2,
        consecutiveFailures: 2,
        circuitOpenUntil: DateTime.now().add(const Duration(minutes: 10)),
      );

      final sGood = engine.scoreServer(
        telemetry: goodServer,
        weights: weights,
        prefersCastellano: true,
        serverDeclaresSpanish: true,
      );
      final sBad = engine.scoreServer(
        telemetry: brokenServer,
        weights: weights,
        prefersCastellano: true,
      );

      expect(sGood, greaterThan(sBad + 50));
    });

    test('updates online weights and telemetry safely across episodes', () {
      const initialTelemetry = AiServerTelemetry(
        serverKey: 'UnlimPlay ES',
        baseHost: 'unlimplay.com',
      );
      const weights = AiModelWeights();
      final sample = AiTrainingSample(
        sampleId: 's1',
        timestamp: DateTime(2026, 11, 28),
        mediaId: 'tt0903747',
        title: 'Breaking Bad',
        contentType: 'tv',
        serverKey: 'UnlimPlay ES',
        ttfbMs: 190,
        startupMs: 850,
        fpsAvg: 60.0,
        stallCount: 0,
        audioLangDetected: 'es-ES',
        subtitlesVerified: true,
        outcome: AiServerOutcome.success,
        reward: 0.96,
      );

      final updatedTelemetry = engine.updateTelemetry(
        initialTelemetry,
        sample,
        prefersCastellano: true,
      );
      final updatedWeights = engine.updateOnlineWeights(
        weights: weights,
        telemetryBefore: initialTelemetry,
        reward: sample.reward,
        prefersCastellano: true,
        serverDeclaresSpanish: true,
      );

      expect(updatedTelemetry.totalAttempts, 1);
      expect(updatedTelemetry.castellanoVerifiedCount, 1);
      expect(updatedWeights.totalSamples, 1);
    });
  });

  group('AiNetworkHealer (Parallel Race & Native HLS Guard)', () {
    test('rejects HTTP 400/bot challenges and prioritizes verified Castellano mirrors', () async {
      final mockDio = _MockDio();
      final healer = AiNetworkHealer(dio: mockDio);

      when(() => mockDio.get<String>(any(), options: any(named: 'options'))).thenAnswer((inv) async {
        final url = inv.positionalArguments.first as String;
        if (url.contains('dead.example')) {
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: 502,
            data: '<html>failed to load video</html>',
          );
        }
        if (url.contains('embed69.org')) {
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: 200,
            data: '<html><head><title>Embed69 Player</title></head><body><script>let dataLink = [{"video_language":"ESP","sortedEmbeds":[]}];</script><div id="player">Castellano HD</div></body></html>',
          );
        }
        return Response(
          requestOptions: RequestOptions(path: url),
          statusCode: 200,
          data: '<html><head><title>Fast AutoEmbed</title></head><body><div class="player-wrapper"><video controls autoplay playsinline></video></div></body></html>',
        );
      });

      final results = await healer.raceEmbedServers(
        candidates: const [
          {'shortName': 'DeadHost', 'url': 'https://dead.example/tt123'},
          {'shortName': 'Embed69 ESP', 'url': 'https://embed69.org/f/tt123'},
          {'shortName': 'AutoEmbed Fast', 'url': 'https://player.autoembed.me/embed/movie/tt123'},
        ],
        telemetryMap: const {},
        weights: const AiModelWeights(),
        prefersCastellano: true,
      );

      expect(results.first.server['shortName'], 'Embed69 ESP');
      expect(results.first.hasCastellanoAudio, isTrue);
      expect(results.any((r) => r.server['shortName'] == 'DeadHost' && !r.isHealthy), isTrue);
    });

    test('canNativePlayerPlayDirectly returns true only for raw #EXTM3U playlists', () async {
      final mockDio = _MockDio();
      final healer = AiNetworkHealer(dio: mockDio);

      when(() => mockDio.get<String>('https://cdn.example/master.m3u8', options: any(named: 'options')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: ''),
                statusCode: 200,
                data: '#EXTM3U\n#EXT-X-VERSION:3\n',
              ));
      when(() => mockDio.get<String>('https://gated.example/master.m3u8', options: any(named: 'options')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: ''),
                statusCode: 403,
                data: '<html>Forbidden</html>',
              ));

      expect(await healer.canNativePlayerPlayDirectly('https://cdn.example/master.m3u8'), isTrue);
      expect(await healer.canNativePlayerPlayDirectly('https://gated.example/master.m3u8'), isFalse);
    });
  });

  group('PlayerLaunchCoordinator (Zero Double Players)', () {
    testWidgets('resolveAndPushPlayer prevents concurrent double player push', (tester) async {
      PlayerLaunchCoordinator.instance.resetForTest();
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          home: const Scaffold(body: Text('Home')),
        ),
      );

      int builds = 0;
      Future<void> tapPlayTwice() async {
        final nav = navKey.currentState!;
        final f1 = PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
          nav,
          () async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            builds++;
            return MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Player 1')));
          },
        );
        final f2 = PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
          nav,
          () async {
            builds++;
            return MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Player 2')));
          },
        );
        unawaited(f1);
        await f2;
        await tester.pumpAndSettle();
      }

      await tapPlayTwice();
      expect(builds, 1);
      expect(find.text('Player 1'), findsOneWidget);
      expect(find.text('Player 2'), findsNothing);
    });
  });

  group('VodPlayerFrameHelper (Embed69 Shell & Castellano JS)', () {
    test('buildIframeShellHtml creates full-screen iframe wrapper and script enforces ESP', () {
      final html = VodPlayerFrameHelper.buildIframeShellHtml('https://embed69.org/f/tt0903747-1x01');
      expect(html, contains('<iframe'));
      expect(html, contains('embed69.org/f/tt0903747-1x01'));

      final js = VodPlayerFrameHelper.generateStrictCastellanoEnforcerJs('es');
      expect(js, contains('FlutterLatinoDetected'));
      expect(js, contains('esp'));
    });
  });

  group('MediaDeduplicator & PlatformBadge Spain Coverage', () {
    test('deduplicates across static curated IDs vs TMDB IDs and separates series from movies', () {
      const items = [
        MediaEntity(
          id: 'netflix-stranger-things',
          title: 'Stranger Things',
          type: MediaType.series,
          platform: PlatformBadge.netflix,
        ),
        MediaEntity(
          id: 'tmdb:66732',
          title: 'Stranger Things',
          type: MediaType.series,
          platform: PlatformBadge.netflix,
        ),
        MediaEntity(
          id: 'tmdb:100',
          title: 'Extraction',
          type: MediaType.movie,
          platform: PlatformBadge.netflix,
        ),
      ];

      final uniqueAll = MediaDeduplicator.deduplicate(items);
      expect(uniqueAll.length, 2);

      final moviesOnly = MediaDeduplicator.enforceTypeFilter(
        items,
        requiredType: MediaType.movie,
      );
      expect(moviesOnly.length, 1);
      expect(moviesOnly.first.title, 'Extraction');
    });

    test('all official Spanish streaming platforms have verified logo URLs', () {
      const required = [
        PlatformBadge.netflix,
        PlatformBadge.primeVideo,
        PlatformBadge.hboMax,
        PlatformBadge.disneyPlus,
        PlatformBadge.appleTv,
        PlatformBadge.skyShowtime,
        PlatformBadge.movistarPlus,
        PlatformBadge.atresplayer,
        PlatformBadge.filmin,
        PlatformBadge.rtvePlay,
        PlatformBadge.crunchyroll,
        PlatformBadge.dazn,
      ];
      for (final p in required) {
        expect(p.logoUrl, isNotNull, reason: '${p.label} must have an official logoUrl');
        expect(p.logoUrl, startsWith('https://'));
      }
    });
  });
}
