import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_health_result.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/channel_health_checker_service.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ChannelHealthCheckerService healthChecker;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(Options());
  });

  setUp(() {
    mockDio = MockDio();
    healthChecker = ChannelHealthCheckerService(
      dio: mockDio,
      defaultTimeout: const Duration(seconds: 3),
      degradedLatencyThreshold: const Duration(milliseconds: 1500),
    );
  });

  group('ChannelHealthCheckerService - HTTP HEAD 200 Probing', () {
    test('HEAD 200 returns HealthStatus.healthy with measured latency', () async {
      const testUrl = 'https://stream.example.com/live/ch1.m3u8';
      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 200,
          ));

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.healthy);
      expect(result.statusCode, 200);
      expect(result.latency.inMilliseconds, greaterThanOrEqualTo(0));
      expect(result.isOperational, isTrue);
    });

    test('propagates custom headers to HEAD request', () async {
      const testUrl = 'https://stream.example.com/live/ch1.m3u8';
      const customHeaders = {'User-Agent': 'VLC/3.0.18', 'Referer': 'https://domain.com'};

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 200,
          ));

      await healthChecker.checkHealth(testUrl, headers: customHeaders);

      verify(() => mockDio.head(
            testUrl,
            options: any(
              named: 'options',
              that: isA<Options>().having(
                (o) => o.headers,
                'headers',
                containsPair('User-Agent', 'VLC/3.0.18'),
              ),
            ),
          )).called(1);
    });
  });

  group('ChannelHealthCheckerService - Fallback to Range GET on 405 or 501', () {
    test('HEAD 405 triggers Range GET (bytes=0-1024) and returns healthy on 206 Partial Content', () async {
      const testUrl = 'https://stream.example.com/live/nohead.m3u8';

      // HEAD returns 405 Method Not Allowed
      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          response: Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 405,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      // Fallback Range GET returns 206
      when(() => mockDio.get(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 206,
          ));

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.healthy);
      expect(result.statusCode, 206);
      expect(result.isOperational, isTrue);

      // Verify Range header was sent
      verify(() => mockDio.get(
            testUrl,
            options: any(
              named: 'options',
              that: isA<Options>().having(
                (o) => o.headers?['Range'],
                'Range header',
                'bytes=0-1024',
              ),
            ),
          )).called(1);
    });

    test('HEAD 501 triggers Range GET fallback and returns healthy on 200 OK', () async {
      const testUrl = 'https://stream.example.com/live/notimplemented.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          response: Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 501,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      when(() => mockDio.get(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 200,
          ));

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.healthy);
      expect(result.statusCode, 200);
      expect(result.isOperational, isTrue);
    });
  });

  group('ChannelHealthCheckerService - Offline Errors (404, 500, Timeouts)', () {
    test('HTTP 404 returns HealthStatus.offline', () async {
      const testUrl = 'https://stream.example.com/live/missing.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          response: Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 404,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.offline);
      expect(result.statusCode, 404);
      expect(result.isOperational, isFalse);
    });

    test('HTTP 500 Internal Server Error returns HealthStatus.offline', () async {
      const testUrl = 'https://stream.example.com/live/servererror.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          response: Response(
            requestOptions: RequestOptions(path: testUrl),
            statusCode: 500,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.offline);
      expect(result.statusCode, 500);
      expect(result.isOperational, isFalse);
    });

    test('Connection Timeout returns HealthStatus.offline with error details', () async {
      const testUrl = 'https://stream.example.com/live/slow.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          type: DioExceptionType.connectionTimeout,
          message: 'Connection timed out after 3000ms',
        ),
      );

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.offline);
      expect(result.errorMessage, contains('Connection timed out'));
      expect(result.isOperational, isFalse);
    });

    test('Malformed or empty URL returns HealthStatus.offline without crashing', () async {
      final resultEmpty = await healthChecker.checkHealth('');
      expect(resultEmpty.status, HealthStatus.offline);

      final resultInvalid = await healthChecker.checkHealth('not_a_valid_url');
      expect(resultInvalid.status, HealthStatus.offline);
    });
  });

  group('ChannelHealthCheckerService - High Latency (>1500ms) Returns Degraded', () {
    test('latency > 1500ms on successful 200 returns HealthStatus.degraded', () async {
      const testUrl = 'https://stream.example.com/live/laggy.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 1600));
        return Response(
          requestOptions: RequestOptions(path: testUrl),
          statusCode: 200,
        );
      });

      final result = await healthChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.degraded);
      expect(result.latency.inMilliseconds, greaterThan(1500));
      expect(result.isOperational, isTrue); // degraded is still operational
    });

    test('custom degraded threshold (e.g. 800ms) marks 900ms response as degraded', () async {
      final customChecker = ChannelHealthCheckerService(
        dio: mockDio,
        degradedLatencyThreshold: const Duration(milliseconds: 800),
      );
      const testUrl = 'https://stream.example.com/live/custom_latency.m3u8';

      when(() => mockDio.head(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 900));
        return Response(
          requestOptions: RequestOptions(path: testUrl),
          statusCode: 200,
        );
      });

      final result = await customChecker.checkHealth(testUrl);

      expect(result.status, HealthStatus.degraded);
    });
  });

  group('ChannelHealthCheckerService - ChannelEntity and Batch Health Probing', () {
    test('checkChannel uses channel.urlStream and headers', () async {
      const channel = ChannelEntity(
        id: 'ch1',
        name: 'La 1',
        urlStream: 'https://stream.example.com/la1.m3u8',
        httpHeaders: {'User-Agent': 'CustomStream/1.0'},
      );

      when(() => mockDio.head(
            channel.urlStream,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: channel.urlStream),
            statusCode: 200,
          ));

      final result = await healthChecker.checkChannel(channel);

      expect(result.status, HealthStatus.healthy);
      expect(result.checkedUrl, channel.urlStream);
    });

    test('checkChannels performs concurrent checks for channel list', () async {
      final channels = [
        const ChannelEntity(id: '1', name: 'Ch1', urlStream: 'https://cdn.com/1.m3u8'),
        const ChannelEntity(id: '2', name: 'Ch2', urlStream: 'https://cdn.com/2.m3u8'),
      ];

      when(() => mockDio.head(
            'https://cdn.com/1.m3u8',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.com/1.m3u8'),
            statusCode: 200,
          ));

      when(() => mockDio.head(
            'https://cdn.com/2.m3u8',
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: 'https://cdn.com/2.m3u8'),
          response: Response(
            requestOptions: RequestOptions(path: 'https://cdn.com/2.m3u8'),
            statusCode: 404,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final results = await healthChecker.checkChannels(channels);

      expect(results.length, 2);
      expect(results['https://cdn.com/1.m3u8']?.status, HealthStatus.healthy);
      expect(results['https://cdn.com/2.m3u8']?.status, HealthStatus.offline);
    });
  });
}
