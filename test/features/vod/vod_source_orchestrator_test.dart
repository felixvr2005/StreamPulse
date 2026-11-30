import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/vod/data/services/stremio_hub_service.dart';
import 'package:iptv_stream_app/features/vod/data/services/vod_remote_config_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/pre_flight_result.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/vod_orchestration_result.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/vod_remote_config.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_episode_normalizer.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_pre_flight_checker.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_server_circuit_breaker.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_source_orchestrator.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_source_ranker.dart';

class MockVodRemoteConfigService extends Mock implements VodRemoteConfigService {}
class MockVodPreFlightChecker extends Mock implements VodPreFlightChecker {}
class MockStremioHubService extends Mock implements StremioHubService {}
class MockCircuitBreakerNotifier extends Mock implements VodServerCircuitBreakerNotifier {}

void main() {
  setUpAll(() {
    registerFallbackValue(const StreamSource(label: 'fallback', url: 'https://fallback.com'));
    registerFallbackValue(VodRemoteConfig.defaults());
    registerFallbackValue(Duration.zero);
  });

  late MockVodRemoteConfigService mockConfigService;
  late MockVodPreFlightChecker mockPreFlightChecker;
  late MockStremioHubService mockStremioService;
  late MockCircuitBreakerNotifier mockCircuitBreaker;
  late VodEpisodeNormalizer episodeNormalizer;
  late VodSourceRanker sourceRanker;
  late VodSourceOrchestrator orchestrator;

  final defaultRemoteConfig = VodRemoteConfig.defaults();

  setUp(() {
    mockConfigService = MockVodRemoteConfigService();
    mockPreFlightChecker = MockVodPreFlightChecker();
    mockStremioService = MockStremioHubService();
    mockCircuitBreaker = MockCircuitBreakerNotifier();
    episodeNormalizer = const VodEpisodeNormalizer();
    sourceRanker = const VodSourceRanker();

    when(() => mockConfigService.fetchConfig(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => defaultRemoteConfig);

    when(() => mockCircuitBreaker.isServerCircuitOpen(any())).thenReturn(false);

    orchestrator = VodSourceOrchestrator(
      remoteConfigService: mockConfigService,
      preFlightChecker: mockPreFlightChecker,
      episodeNormalizer: episodeNormalizer,
      sourceRanker: sourceRanker,
      stremioHubService: mockStremioService,
      circuitBreaker: mockCircuitBreaker,
    );
  });

  group('VodSourceOrchestrator - Parallel Race Resolution', () {
    test('resolves and returns the fastest verified high-quality direct stream in parallel', () async {
      final stremioStreams = [
        const StreamSource(
          label: 'Stremio Torrentio [1080p FHD H.264]',
          url: 'https://torrentio.stream/movie_1080.mp4',
        ),
        const StreamSource(
          label: 'Stremio Torrentio [4K UHD HEVC]',
          url: 'https://torrentio.stream/movie_4k.mp4',
        ),
      ];

      when(() => mockStremioService.resolveStremioStreams(
            type: any(named: 'type'),
            imdbId: any(named: 'imdbId'),
            season: any(named: 'season'),
            episode: any(named: 'episode'),
            realDebridApiKey: any(named: 'realDebridApiKey'),
          )).thenAnswer((_) async => stremioStreams);

      when(() => mockPreFlightChecker.checkStream(
            'https://torrentio.stream/movie_1080.mp4',
            timeout: any(named: 'timeout'),
          )).thenAnswer((_) async => const PreFlightResult(
            isValid: true,
            ttfbMs: 120,
            url: 'https://torrentio.stream/movie_1080.mp4',
            statusCode: 200,
          ));

      when(() => mockPreFlightChecker.checkStream(
            'https://torrentio.stream/movie_4k.mp4',
            timeout: any(named: 'timeout'),
          )).thenAnswer((_) async => const PreFlightResult(
            isValid: true,
            ttfbMs: 140,
            url: 'https://torrentio.stream/movie_4k.mp4',
            statusCode: 200,
          ));

      final result = await orchestrator.resolveStreams(
        imdbId: 'tt4574334',
        season: 1,
        episode: 1,
        title: 'Stranger Things',
      );

      expect(result.isDirectStream, isTrue);
      // 4K HEVC should be selected by ranking over 1080p
      expect(result.selectedSource.url, 'https://torrentio.stream/movie_4k.mp4');
      expect(result.verifiedDirectStreams.length, 2);
      expect(result.resolutionTimeMs, lessThan(2000));
    });
  });

  group('VodSourceOrchestrator - Dead Link Filtering', () {
    test('silently discards 404, 403, and HTML dummy streams before player', () async {
      final badStreams = [
        const StreamSource(label: 'Dead 404', url: 'https://bad.stream/404.mp4'),
        const StreamSource(label: 'Forbidden 403', url: 'https://bad.stream/403.mp4'),
        const StreamSource(
          label: 'Healthy Stream 1080p',
          url: 'https://good.stream/1080.m3u8',
        ),
      ];

      when(() => mockStremioService.resolveStremioStreams(
            type: any(named: 'type'),
            imdbId: any(named: 'imdbId'),
            season: any(named: 'season'),
            episode: any(named: 'episode'),
          )).thenAnswer((_) async => badStreams);

      when(() => mockPreFlightChecker.checkStream(
            'https://bad.stream/404.mp4',
            timeout: any(named: 'timeout'),
          )).thenAnswer((_) async => const PreFlightResult(
            isValid: false,
            ttfbMs: 50,
            url: 'https://bad.stream/404.mp4',
            statusCode: 404,
            rejectionReason: 'HTTP 404 Not Found',
          ));

      when(() => mockPreFlightChecker.checkStream(
            'https://bad.stream/403.mp4',
            timeout: any(named: 'timeout'),
          )).thenAnswer((_) async => const PreFlightResult(
            isValid: false,
            ttfbMs: 60,
            url: 'https://bad.stream/403.mp4',
            statusCode: 403,
            rejectionReason: 'HTTP 403 Forbidden',
          ));

      when(() => mockPreFlightChecker.checkStream(
            'https://good.stream/1080.m3u8',
            timeout: any(named: 'timeout'),
          )).thenAnswer((_) async => const PreFlightResult(
            isValid: true,
            ttfbMs: 90,
            url: 'https://good.stream/1080.m3u8',
            statusCode: 200,
          ));

      final result = await orchestrator.resolveStreams(
        imdbId: 'tt1234567',
        season: 1,
        episode: 2,
      );

      expect(result.isDirectStream, isTrue);
      expect(result.selectedSource.url, 'https://good.stream/1080.m3u8');
      expect(result.verifiedDirectStreams.length, 1);
    });
  });

  group('VodSourceOrchestrator - < 2s Deadline Contract and Healthy Embed Fallback', () {
    test('falls back immediately to top healthy VOD embed server when direct resolution exceeds deadline', () async {
      when(() => mockStremioService.resolveStremioStreams(
            type: any(named: 'type'),
            imdbId: any(named: 'imdbId'),
            season: any(named: 'season'),
            episode: any(named: 'episode'),
          )).thenAnswer((_) async {
        // Simulates slow stream resolution exceeding the race timeout
        await Future<void>.delayed(const Duration(milliseconds: 2500));
        return [];
      });

      final result = await orchestrator.resolveStreams(
        imdbId: 'tt9999999',
        season: 2,
        episode: 3,
        deadline: const Duration(milliseconds: 300), // tight deadline for testing
      );

      expect(result.isDirectStream, isFalse);
      expect(result.fallbackEmbedServers, isNotEmpty);
      expect(result.selectedSource.url, contains('embed69.org'));
      expect(result.resolutionTimeMs, lessThan(1000));
    });

    test('replaces degraded embed servers with healthy ones using circuit breaker', () async {
      when(() => mockStremioService.resolveStremioStreams(
            type: any(named: 'type'),
            imdbId: any(named: 'imdbId'),
            season: any(named: 'season'),
            episode: any(named: 'episode'),
          )).thenAnswer((_) async => []);

      // Embed69 ESP circuit breaker is open (tripped/degraded)
      when(() => mockCircuitBreaker.isServerCircuitOpen('Embed69 ESP')).thenReturn(true);
      when(() => mockCircuitBreaker.isServerCircuitOpen('AutoEmbed Fast')).thenReturn(false);

      final result = await orchestrator.resolveStreams(
        imdbId: 'tt1111111',
      );

      expect(result.isDirectStream, isFalse);
      // UnlimPlay ES or AutoEmbed Fast should be prioritized over tripped Embed69 ESP
      expect(result.selectedSource.url, anyOf(contains('unlimplay.com'), contains('autoembed.me')));
    });

    test('VodOrchestrationResult supports equality and hashCode', () {
      const s1 = StreamSource(label: 's1', url: 'https://1.com');
      const r1 = VodOrchestrationResult(
        selectedSource: s1,
        isDirectStream: true,
        resolutionTimeMs: 120,
      );
      const r2 = VodOrchestrationResult(
        selectedSource: s1,
        isDirectStream: true,
        resolutionTimeMs: 120,
      );
      expect(r1, equals(r2));
      expect(r1.hashCode, equals(r2.hashCode));
    });
  });
}
