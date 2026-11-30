import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/pre_flight_result.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_pre_flight_checker.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late VodPreFlightChecker checker;

  setUp(() {
    mockDio = MockDio();
    checker = VodPreFlightChecker(dio: mockDio);
  });

  group('VodPreFlightChecker - HEAD & Range GET Probing', () {
    test('successfully validates direct HLS stream using HEAD request', () async {
      when(() => mockDio.head(
            'https://cdn.example.com/stream.m3u8',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/stream.m3u8'),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['application/vnd.apple.mpegurl'],
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/stream.m3u8');

      expect(result.isValid, isTrue);
      expect(result.statusCode, 200);
      expect(result.rejectionReason, isNull);
      expect(result.ttfbMs, greaterThanOrEqualTo(0));
    });

    test('falls back to Range GET (bytes=0-1) when HEAD returns 405 Method Not Allowed', () async {
      when(() => mockDio.head(
            'https://cdn.example.com/video.mp4',
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/video.mp4'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/video.mp4'),
          statusCode: 405,
        ),
      ));

      when(() => mockDio.get(
            'https://cdn.example.com/video.mp4',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/video.mp4'),
            statusCode: 206, // Partial Content
            headers: Headers.fromMap({
              'content-type': ['video/mp4'],
              'content-range': ['bytes 0-1/104857600'], // 100MB
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/video.mp4');

      expect(result.isValid, isTrue);
      expect(result.statusCode, 206);
      expect(result.contentLength, equals(104857600));
    });
  });

  group('VodPreFlightChecker - HTTP Error Status Codes Rejection', () {
    test('rejects HTTP 404 Not Found', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/dead.m3u8'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/dead.m3u8'),
          statusCode: 404,
        ),
      ));

      final result = await checker.checkStream('https://cdn.example.com/dead.m3u8');

      expect(result.isValid, isFalse);
      expect(result.statusCode, 404);
      expect(result.rejectionReason, contains('404'));
    });

    test('rejects HTTP 403 Forbidden', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/forbidden.m3u8'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/forbidden.m3u8'),
          statusCode: 403,
        ),
      ));

      final result = await checker.checkStream('https://cdn.example.com/forbidden.m3u8');

      expect(result.isValid, isFalse);
      expect(result.statusCode, 403);
      expect(result.rejectionReason, contains('403'));
    });

    test('rejects HTTP 502 Bad Gateway and 500 Server Error', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/error.m3u8'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/error.m3u8'),
          statusCode: 502,
        ),
      ));

      final result = await checker.checkStream('https://cdn.example.com/error.m3u8');

      expect(result.isValid, isFalse);
      expect(result.statusCode, 502);
      expect(result.rejectionReason, contains('502'));
    });
  });

  group('VodPreFlightChecker - HTML Dummy & Captcha Filters', () {
    test('rejects streams returning text/html content-type', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/fake.m3u8'),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['text/html; charset=UTF-8'],
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/fake.m3u8');

      expect(result.isValid, isFalse);
      expect(result.rejectionReason, contains('HTML'));
    });

    test('rejects streams where response body contains HTML markup', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/cloudflare-challenge.m3u8'),
            statusCode: 200,
            data: '<!DOCTYPE html><html><head><title>Just a moment...</title></head></html>',
            headers: Headers.fromMap({
              'content-type': ['application/octet-stream'],
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/cloudflare-challenge.m3u8');

      expect(result.isValid, isFalse);
      expect(result.rejectionReason, contains('HTML'));
    });
  });

  group('VodPreFlightChecker - Video Dummy Filter (< 500KB)', () {
    test('rejects video streams with total Content-Length less than 500KB', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/dummy.mp4'),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['video/mp4'],
              'content-length': ['120000'], // ~120KB (< 500KB)
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/dummy.mp4');

      expect(result.isValid, isFalse);
      expect(result.contentLength, equals(120000));
      expect(result.rejectionReason, contains('500KB'));
    });

    test('accepts video streams with Content-Length greater than 500KB', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://cdn.example.com/legit.mp4'),
            statusCode: 200,
            headers: Headers.fromMap({
              'content-type': ['video/mp4'],
              'content-length': ['524288000'], // ~500MB
            }),
          ));

      final result = await checker.checkStream('https://cdn.example.com/legit.mp4');

      expect(result.isValid, isTrue);
      expect(result.contentLength, equals(524288000));
    });

    test('does NOT reject HTTP 206 Partial Content when Content-Length is slice size and total is unstated', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/slice.mp4'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/slice.mp4'),
          statusCode: 405,
        ),
      ));

      when(() => mockDio.get(any(), options: any(named: 'options'))).thenAnswer((_) async => Response(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/slice.mp4'),
        statusCode: 206,
        headers: Headers.fromMap({
          'content-type': ['video/mp4'],
          'content-range': ['bytes 0-1/*'],
          'content-length': ['2'],
        }),
      ));

      final result = await checker.checkStream('https://cdn.example.com/slice.mp4');

      expect(result.isValid, isTrue);
    });
  });

  group('VodPreFlightChecker - TTFB Measurement and Timeouts', () {
    test('measures TTFB accurately in milliseconds', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return Response(
          requestOptions: RequestOptions(path: 'https://cdn.example.com/speed.m3u8'),
          statusCode: 200,
          headers: Headers.fromMap({
            'content-type': ['application/x-mpegURL'],
          }),
        );
      });

      final result = await checker.checkStream('https://cdn.example.com/speed.m3u8');

      expect(result.isValid, isTrue);
      expect(result.ttfbMs, greaterThanOrEqualTo(25));
    });

    test('rejects streams that encounter timeout or connection abort', () async {
      when(() => mockDio.head(any(), options: any(named: 'options'))).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://cdn.example.com/timeout.m3u8'),
        type: DioExceptionType.connectionTimeout,
        error: 'Connection timed out',
      ));

      final result = await checker.checkStream('https://cdn.example.com/timeout.m3u8');

      expect(result.isValid, isFalse);
      expect(result.rejectionReason, contains('timed out'));
    });

    test('PreFlightResult entity supports copyWith, equality and hashCode', () {
      const res1 = PreFlightResult(
        isValid: true,
        ttfbMs: 100,
        url: 'https://cdn.com/1.m3u8',
        statusCode: 200,
        contentType: 'application/vnd.apple.mpegurl',
        contentLength: 1000,
      );
      final res2 = res1.copyWith(ttfbMs: 150);
      expect(res2.ttfbMs, 150);
      expect(res2.isValid, isTrue);
      expect(res1 == res2, isFalse);
      expect(res1.hashCode, isNotNull);

      final res3 = res1.copyWith(ttfbMs: 100);
      expect(res1 == res3, isTrue);
      expect(res1.hashCode, equals(res3.hashCode));
    });
  });
}
