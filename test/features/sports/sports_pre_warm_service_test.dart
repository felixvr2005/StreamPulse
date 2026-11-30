import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/sports/data/services/sports_pre_warm_service.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/signal_quality_tier.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/sports_event_status.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late SportsPreWarmService preWarmService;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(Options());
  });

  setUp(() {
    mockDio = MockDio();
    preWarmService = SportsPreWarmService(
      dio: mockDio,
      cacheTtl: const Duration(minutes: 10),
      probeTimeout: const Duration(seconds: 2),
    );
  });

  group('SportsPreWarmService - 5-Minute Pre-Kickoff Window Trigger', () {
    final kickoffTime = DateTime.utc(2026, 11, 22, 21, 0, 0); // 21:00:00

    test('isWithinPreWarmWindow returns true at exact boundaries [T_start - 5min, T_start + 30min]', () {
      // Exactly 5 minutes before kickoff (20:55:00)
      final exactly5MinBefore = kickoffTime.subtract(const Duration(minutes: 5));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: exactly5MinBefore,
        ),
        isTrue,
      );

      // 2 minutes before kickoff (20:58:00)
      final insideWindowBefore = kickoffTime.subtract(const Duration(minutes: 2));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: insideWindowBefore,
        ),
        isTrue,
      );

      // Exact kickoff (21:00:00)
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: kickoffTime,
        ),
        isTrue,
      );

      // 15 minutes after kickoff (21:15:00)
      final midFirstHalf = kickoffTime.add(const Duration(minutes: 15));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: midFirstHalf,
        ),
        isTrue,
      );

      // Exactly 30 minutes after kickoff (21:30:00)
      final exactly30MinAfter = kickoffTime.add(const Duration(minutes: 30));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: exactly30MinAfter,
        ),
        isTrue,
      );
    });

    test('isWithinPreWarmWindow returns false when outside window boundaries', () {
      // 5 minutes and 1 second before kickoff (20:54:59) - too early
      final tooEarly = kickoffTime.subtract(const Duration(minutes: 5, seconds: 1));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: tooEarly,
        ),
        isFalse,
      );

      // 2 hours before kickoff (19:00:00)
      final hoursBefore = kickoffTime.subtract(const Duration(hours: 2));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: hoursBefore,
        ),
        isFalse,
      );

      // 30 minutes and 1 second after kickoff (21:30:01) - window closed
      final pastWindow = kickoffTime.add(const Duration(minutes: 30, seconds: 1));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: pastWindow,
        ),
        isFalse,
      );

      // 2 hours after kickoff (23:00:00)
      final hoursAfter = kickoffTime.add(const Duration(hours: 2));
      expect(
        preWarmService.isWithinPreWarmWindow(
          matchStartTime: kickoffTime,
          currentTime: hoursAfter,
        ),
        isFalse,
      );
    });

    test('shouldPreWarmMatch returns false if match is finished or postponed regardless of time', () {
      final insideTime = kickoffTime.subtract(const Duration(minutes: 2));

      final finishedMatch = MatchEntity(
        id: 'finished-1',
        localTeam: 'Real Madrid',
        awayTeam: 'Barcelona',
        leagueName: 'LaLiga',
        startTime: kickoffTime,
        status: MatchStatus.finished,
        eventStatus: const SportsEventStatus.finished(),
      );

      expect(
        preWarmService.shouldPreWarmMatch(
          match: finishedMatch,
          currentTime: insideTime,
        ),
        isFalse,
      );

      final postponedMatch = MatchEntity(
        id: 'postponed-1',
        localTeam: 'Valencia',
        awayTeam: 'Sevilla',
        leagueName: 'LaLiga',
        startTime: kickoffTime,
        status: MatchStatus.upcoming,
        eventStatus: const SportsEventStatus.postponed(),
      );

      expect(
        preWarmService.shouldPreWarmMatch(
          match: postponedMatch,
          currentTime: insideTime,
        ),
        isFalse,
      );
    });
  });

  group('SportsPreWarmService - MockDio Pre-Flight Checks (HEAD & Range GET Fallback)', () {
    const streamUrl = 'https://cdn.sports.example.com/live/stream.m3u8';
    const source = StreamSource(label: 'DAZN 1 [1080p FHD]', url: streamUrl);

    test('validates stream successfully when HEAD returns 200 with valid content type', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: streamUrl),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['application/vnd.apple.mpegurl'],
            }),
          ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isTrue);
      expect(result.statusCode, 200);
      expect(result.ttfbMs, greaterThanOrEqualTo(0));
      expect(result.rejectionReason, isNull);
      verify(() => mockDio.head(streamUrl, options: any(named: 'options'))).called(1);
      verifyNever(() => mockDio.get(any(), options: any(named: 'options')));
    });

    test('falls back to Range GET (bytes=0-1024) when HEAD returns 405 Method Not Allowed', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        response: Response(
          requestOptions: RequestOptions(path: streamUrl),
          statusCode: 405,
        ),
      ));

      when(() => mockDio.get(
            streamUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: streamUrl),
            statusCode: 206, // Partial Content
            headers: Headers.fromMap({
              'content-type': ['video/mp2t'],
              'content-range': ['bytes 0-1024/5000000'],
            }),
          ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isTrue);
      expect(result.statusCode, 206);
      expect(result.ttfbMs, greaterThanOrEqualTo(0));
      verify(() => mockDio.head(streamUrl, options: any(named: 'options'))).called(1);
      verify(() => mockDio.get(streamUrl, options: any(named: 'options'))).called(1);
    });

    test('falls back to Range GET when HEAD returns 501 Not Implemented', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        response: Response(
          requestOptions: RequestOptions(path: streamUrl),
          statusCode: 501,
        ),
      ));

      when(() => mockDio.get(
            streamUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: streamUrl),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['application/x-mpegurl'],
            }),
          ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isTrue);
      expect(result.statusCode, 200);
      verify(() => mockDio.get(streamUrl, options: any(named: 'options'))).called(1);
    });

    test('filters out and rejects HTTP 404 Not Found without attempting GET fallback', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        response: Response(
          requestOptions: RequestOptions(path: streamUrl),
          statusCode: 404,
        ),
      ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isFalse);
      expect(result.statusCode, 404);
      expect(result.rejectionReason, contains('404'));
      verifyNever(() => mockDio.get(any(), options: any(named: 'options')));
    });

    test('filters out and rejects HTTP 403 Forbidden without attempting GET fallback', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        response: Response(
          requestOptions: RequestOptions(path: streamUrl),
          statusCode: 403,
        ),
      ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isFalse);
      expect(result.statusCode, 403);
      expect(result.rejectionReason, contains('403'));
      verifyNever(() => mockDio.get(any(), options: any(named: 'options')));
    });

    test('filters out and rejects HTTP 500 Internal Server Error', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        response: Response(
          requestOptions: RequestOptions(path: streamUrl),
          statusCode: 500,
        ),
      ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isFalse);
      expect(result.statusCode, 500);
      expect(result.rejectionReason, contains('500'));
    });

    test('filters out connection timeouts and receive timeouts', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        type: DioExceptionType.connectionTimeout,
        message: 'Connection timed out after 2000ms',
      ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isFalse);
      expect(result.rejectionReason, contains('timeout'));
    });

    test('filters out network connection errors (DNS / Socket failure)', () async {
      when(() => mockDio.head(
            streamUrl,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: streamUrl),
        type: DioExceptionType.connectionError,
        message: 'SocketException: Failed host lookup',
      ));

      final result = await preWarmService.probeStream(source);

      expect(result.isValid, isFalse);
      expect(result.rejectionReason, contains('connection'));
    });
  });

  group('SportsPreWarmService - TTFB Latency Measurement & Sorting', () {
    final kickoffTime = DateTime.utc(2026, 11, 22, 21, 0);

    final match = MatchEntity(
      id: 'match-prewarm-sort',
      localTeam: 'Real Madrid',
      awayTeam: 'Barcelona',
      leagueName: 'LaLiga',
      startTime: kickoffTime,
      status: MatchStatus.upcoming,
    );

    const source4kFast = StreamSource(
      label: 'DAZN 4K UHD Fast',
      url: 'https://cdn.example.com/4k_fast.m3u8',
    );
    const source4kSlow = StreamSource(
      label: 'DAZN 4K UHD Slow',
      url: 'https://cdn.example.com/4k_slow.m3u8',
    );
    const sourceFhdFast = StreamSource(
      label: 'M+ LaLiga 1080p FHD Fast',
      url: 'https://cdn.example.com/fhd_fast.m3u8',
    );
    const sourceDead = StreamSource(
      label: 'Dead 404 Stream',
      url: 'https://cdn.example.com/dead.m3u8',
    );

    test('measures TTFB latency and sorts valid candidates descending by priority score', () async {
      // Mock 4K Fast (50ms response)
      when(() => mockDio.head(
            source4kFast.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return Response(
          requestOptions: RequestOptions(path: source4kFast.url),
          statusCode: 200,
          headers: Headers.fromMap({'content-type': ['application/vnd.apple.mpegurl']}),
        );
      });

      // Mock 4K Slow (400ms response)
      when(() => mockDio.head(
            source4kSlow.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return Response(
          requestOptions: RequestOptions(path: source4kSlow.url),
          statusCode: 200,
          headers: Headers.fromMap({'content-type': ['application/vnd.apple.mpegurl']}),
        );
      });

      // Mock FHD Fast (20ms response)
      when(() => mockDio.head(
            sourceFhdFast.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Response(
          requestOptions: RequestOptions(path: sourceFhdFast.url),
          statusCode: 200,
          headers: Headers.fromMap({'content-type': ['application/vnd.apple.mpegurl']}),
        );
      });

      // Mock Dead (404 Not Found)
      when(() => mockDio.head(
            sourceDead.url,
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: sourceDead.url),
        response: Response(
          requestOptions: RequestOptions(path: sourceDead.url),
          statusCode: 404,
        ),
      ));

      final preWarmed = await preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source4kSlow, sourceDead, source4kFast, sourceFhdFast],
        currentTime: kickoffTime.subtract(const Duration(minutes: 3)),
      );

      // Dead stream must be completely excluded
      expect(preWarmed.any((s) => s.streamSource.url == sourceDead.url), isFalse);
      expect(preWarmed.length, 3);

      // Top candidate is 4K Fast (high tier + low latency)
      expect(preWarmed.first.streamSource.url, source4kFast.url);
      expect(preWarmed.first.tier, SignalQualityTier.tier4K);
      expect(preWarmed.first.latencyMs, greaterThanOrEqualTo(40));

      // Second candidate is 4K Slow or FHD Fast based on composite priority
      expect(preWarmed[0].qualityScore, greaterThan(preWarmed[1].qualityScore));
      expect(preWarmed[1].qualityScore, greaterThan(preWarmed[2].qualityScore));
    });
  });

  group('SportsPreWarmService - In-Memory Cache Operations', () {
    final kickoffTime = DateTime.utc(2026, 11, 22, 21, 0);

    final match = MatchEntity(
      id: 'match-cache-test',
      localTeam: 'Real Madrid',
      awayTeam: 'Barcelona',
      leagueName: 'LaLiga',
      startTime: kickoffTime,
      status: MatchStatus.upcoming,
    );

    const source = StreamSource(
      label: 'DAZN 4K',
      url: 'https://cdn.example.com/cached_4k.m3u8',
    );

    test('stores and retrieves pre-warmed signals from cache without re-probing network', () async {
      when(() => mockDio.head(
            source.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: source.url),
            statusCode: 200,
            headers: Headers.fromMap({'content-type': ['application/vnd.apple.mpegurl']}),
          ));

      // Initial pre-warm: invokes network
      final initialSignals = await preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 4)),
      );

      expect(initialSignals.isNotEmpty, isTrue);
      verify(() => mockDio.head(source.url, options: any(named: 'options'))).called(1);

      // Subsequent query: retrieves immediately from cache without calling Dio
      final cachedSignals = preWarmService.getCachedSignals(match.id);

      expect(cachedSignals, isNotNull);
      expect(cachedSignals!.length, initialSignals.length);
      expect(cachedSignals.first.streamSource.url, source.url);
      verifyNever(() => mockDio.head(source.url, options: any(named: 'options')));
    });

    test('invalidateCache removes cached signals for specific match', () async {
      when(() => mockDio.head(
            source.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: source.url),
            statusCode: 200,
          ));

      await preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 2)),
      );

      expect(preWarmService.getCachedSignals(match.id), isNotNull);

      // Invalidate
      preWarmService.invalidateCache(match.id);

      expect(preWarmService.getCachedSignals(match.id), isNull);
    });

    test('clearCache removes all entries across matches', () async {
      when(() => mockDio.head(any(), options: any(named: 'options')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: ''),
                statusCode: 200,
              ));

      await preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 2)),
      );

      preWarmService.clearCache();

      expect(preWarmService.getCachedSignals(match.id), isNull);
    });

    test('expires cache entries when older than cacheTtl duration', () async {
      final shortTtlService = SportsPreWarmService(
        dio: mockDio,
        cacheTtl: const Duration(milliseconds: 50),
      );

      when(() => mockDio.head(any(), options: any(named: 'options')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: ''),
                statusCode: 200,
              ));

      await shortTtlService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 2)),
      );

      expect(shortTtlService.getCachedSignals(match.id), isNotNull);

      // Wait for TTL to expire
      await Future<void>.delayed(const Duration(milliseconds: 70));

      expect(shortTtlService.getCachedSignals(match.id), isNull);
    });

    test('deduplicates concurrent pre-warm calls for the same match to avoid duplicate probes', () async {
      when(() => mockDio.head(
            source.url,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return Response(
          requestOptions: RequestOptions(path: source.url),
          statusCode: 200,
        );
      });

      // Fire 2 simultaneous pre-warm calls
      final call1 = preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 3)),
      );
      final call2 = preWarmService.preWarmMatchSignals(
        match: match,
        candidates: [source],
        currentTime: kickoffTime.subtract(const Duration(minutes: 3)),
      );

      final results = await Future.wait([call1, call2]);

      expect(results[0], equals(results[1]));
      // Verify mockDio was called only once despite two simultaneous invocations
      verify(() => mockDio.head(source.url, options: any(named: 'options'))).called(1);
    });
  });
}
