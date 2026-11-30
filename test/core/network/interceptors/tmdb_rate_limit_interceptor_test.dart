import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/network/interceptors/tmdb_rate_limit_interceptor.dart';

/// Adaptador HTTP determinista para simular respuestas de TMDB, códigos 429 y retrasos.
class MockHttpClientAdapter implements HttpClientAdapter {
  Future<ResponseBody> Function(RequestOptions options)? fetchHandler;

  MockHttpClientAdapter({this.fetchHandler});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (fetchHandler != null) {
      return fetchHandler!(options);
    }
    return ResponseBody.fromString(
      jsonEncode({'results': []}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TmdbRateLimitInterceptor - Concurrency Gate (Max 5 Concurrent Requests)', () {
    test('limits concurrent requests to a maximum of 5 in flight simultaneously', () async {
      int activeRequests = 0;
      int peakConcurrency = 0;

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          activeRequests++;
          if (activeRequests > peakConcurrency) {
            peakConcurrency = activeRequests;
          }
          // Simula latencia de red controlada
          await Future.delayed(const Duration(milliseconds: 30));
          activeRequests--;
          return ResponseBody.fromString(
            jsonEncode({'page': 1, 'results': []}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxConcurrent: 5,
      );
      dio.interceptors.add(interceptor);

      // Lanzar 10 peticiones concurrentes
      final futures = List.generate(
        10,
        (i) => dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/$i'),
      );

      final responses = await Future.wait(futures);

      expect(responses.length, equals(10));
      // Con el semáforo activo, el pico nunca debe superar 5
      expect(peakConcurrency, lessThanOrEqualTo(5));
      expect(interceptor.activeRequests, equals(0));
      expect(interceptor.availablePermits, equals(5));
    });

    test('queues requests beyond 5 and executes them sequentially as slots free up', () async {
      int executionOrder = 0;
      final startOrder = <int>[];

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          final order = executionOrder++;
          startOrder.add(order);
          await Future.delayed(const Duration(milliseconds: 20));
          return ResponseBody.fromString(
            jsonEncode({'id': order}),
            200,
            headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxConcurrent: 5,
      );
      dio.interceptors.add(interceptor);

      final futures = List.generate(
        8,
        (i) => dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/tv/$i'),
      );

      await Future.wait(futures);

      expect(startOrder.length, equals(8));
      expect(interceptor.activeRequests, equals(0));
    });
  });

  group('TmdbRateLimitInterceptor - HTTP 429 Retry-After Handling & Global Cooldown', () {
    test('parses Retry-After header correctly (seconds and decimals)', () {
      expect(TmdbRateLimitInterceptor.parseRetryAfter('3'), equals(const Duration(seconds: 3)));
      expect(TmdbRateLimitInterceptor.parseRetryAfter(' 10 '), equals(const Duration(seconds: 10)));
      expect(TmdbRateLimitInterceptor.parseRetryAfter('0.5'), equals(const Duration(milliseconds: 500)));
      expect(TmdbRateLimitInterceptor.parseRetryAfter(null), isNull);
      expect(TmdbRateLimitInterceptor.parseRetryAfter(''), isNull);
      expect(TmdbRateLimitInterceptor.parseRetryAfter('invalid'), isNull);
    });

    test('catches HTTP 429, activates global cooldown, and retries request with Retry-After duration', () async {
      int attempt = 0;

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          attempt++;
          if (attempt == 1) {
            // Primer intento: retorna 429 con Retry-After de 1 segundo (usamos 1 para test rápido)
            return ResponseBody.fromString(
              jsonEncode({'status_message': 'Too Many Requests'}),
              429,
              headers: {
                'retry-after': ['1'],
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          // Segundo intento tras reintento: éxito 200 OK
          return ResponseBody.fromString(
            jsonEncode({'results': [{'id': 123, 'title': 'Success'}]}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxConcurrent: 5,
        maxRetries: 3,
        initialBackoff: const Duration(milliseconds: 100),
      );
      dio.interceptors.add(interceptor);

      final response = await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/123');

      expect(response.statusCode, equals(200));
      expect(response.data?['results'], isNotEmpty);
      expect(attempt, equals(2));
      expect(interceptor.isCooldownActive, isFalse);
    });

    test('enforces global cooldown on other incoming requests while 429 is active', () async {
      int requestCount = 0;
      final timestamps = <DateTime>[];

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          requestCount++;
          timestamps.add(DateTime.now());
          if (requestCount == 1) {
            return ResponseBody.fromString(
              jsonEncode({'error': 'Rate limited'}),
              429,
              headers: {
                'retry-after': ['1'],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'id': 1}),
            200,
            headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxConcurrent: 5,
      );
      dio.interceptors.add(interceptor);

      // Lanzar primera petición que provocará el 429
      final req1 = dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/1');
      // Petición subsecuente que debe respetar el cooldown
      final req2 = dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/2');

      final results = await Future.wait([req1, req2]);

      expect(results.length, equals(2));
      expect(interceptor.activeRequests, equals(0));
    });
  });

  group('TmdbRateLimitInterceptor - Exponential Backoff Fallback & Max Retries', () {
    test('applies exponential backoff when 429 lacks Retry-After header and succeeds on retry', () async {
      int attempt = 0;
      final backoffDelays = <int>[];
      DateTime lastCall = DateTime.now();

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          attempt++;
          final now = DateTime.now();
          if (attempt > 1) {
            backoffDelays.add(now.difference(lastCall).inMilliseconds);
          }
          lastCall = now;

          if (attempt <= 2) {
            // Falla 2 veces con 429 sin Retry-After
            return ResponseBody.fromString(
              jsonEncode({'error': 'Too many requests'}),
              429,
              headers: {},
            );
          }
          // Éxito en el 3er intento
          return ResponseBody.fromString(
            jsonEncode({'id': 999, 'title': 'Recovered'}),
            200,
            headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxRetries: 3,
        initialBackoff: const Duration(milliseconds: 50),
      );
      dio.interceptors.add(interceptor);

      final response = await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/999');

      expect(response.statusCode, equals(200));
      expect(attempt, equals(3));
      // Reintentos deben haber esperado backoff
      expect(backoffDelays.length, equals(2));
    });

    test('forwards DioException when maxRetries (3) is exceeded on 429', () async {
      int attempts = 0;

      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          attempts++;
          return ResponseBody.fromString(
            jsonEncode({'error': 'Persistent 429'}),
            429,
            headers: {},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(
        dio: dio,
        maxRetries: 3,
        initialBackoff: const Duration(milliseconds: 10),
      );
      dio.interceptors.add(interceptor);

      expect(
        () => dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/persistent'),
        throwsA(isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          equals(429),
        )),
      );

      // Debe haber intentado 1 inicial + 3 reintentos = 4 llamadas
      // Y después liberado el slot del semáforo
      await Future.delayed(const Duration(milliseconds: 150));
      expect(attempts, equals(4));
      expect(interceptor.activeRequests, equals(0));
      expect(interceptor.availablePermits, equals(5));
    });
  });

  group('TmdbRateLimitInterceptor - Slot Release & No Permit Leaks', () {
    test('releases permit immediately when response is 200 OK', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockHttpClientAdapter();
      final interceptor = TmdbRateLimitInterceptor(dio: dio, maxConcurrent: 5);
      dio.interceptors.add(interceptor);

      expect(interceptor.availablePermits, equals(5));
      await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/1');
      expect(interceptor.availablePermits, equals(5));
      expect(interceptor.activeRequests, equals(0));
    });

    test('releases permit immediately when response is HTTP 500 server error', () async {
      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          return ResponseBody.fromString(
            jsonEncode({'error': 'Server error'}),
            500,
            headers: {},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(dio: dio, maxConcurrent: 5);
      dio.interceptors.add(interceptor);

      try {
        await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/500');
      } catch (_) {}

      expect(interceptor.availablePermits, equals(5));
      expect(interceptor.activeRequests, equals(0));
    });

    test('releases permit immediately when network timeout occurs', () async {
      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
            error: 'Connection timed out',
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(dio: dio, maxConcurrent: 5);
      dio.interceptors.add(interceptor);

      try {
        await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/movie/timeout');
      } catch (_) {}

      expect(interceptor.availablePermits, equals(5));
      expect(interceptor.activeRequests, equals(0));
    });

    test('recovers and allows subsequent requests even after severe errors', () async {
      int callCount = 0;
      final adapter = MockHttpClientAdapter(
        fetchHandler: (options) async {
          callCount++;
          if (callCount <= 3) {
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.unknown,
              error: 'Socket error',
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'success': true}),
            200,
            headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
          );
        },
      );

      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final interceptor = TmdbRateLimitInterceptor(dio: dio, maxConcurrent: 5);
      dio.interceptors.add(interceptor);

      // 3 fallos
      for (int i = 0; i < 3; i++) {
        try {
          await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/fail/$i');
        } catch (_) {}
      }

      // 4to intento debe tener permiso disponible y completar con éxito
      final success = await dio.get<Map<String, dynamic>>('https://api.themoviedb.org/3/success');
      expect(success.statusCode, equals(200));
      expect(interceptor.availablePermits, equals(5));
      expect(interceptor.activeRequests, equals(0));
    });
  });
}
