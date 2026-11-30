import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/core/network/cache/http_cache_entry.dart';
import 'package:iptv_stream_app/core/network/cache/http_cache_storage.dart';
import 'package:iptv_stream_app/core/network/interceptors/http_conditional_cache_interceptor.dart';

class MockHttpCacheStorage extends Mock implements IHttpCacheStorage {}

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

class MockResponseInterceptorHandler extends Mock
    implements ResponseInterceptorHandler {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

void main() {
  late MockHttpCacheStorage mockStorage;
  late HttpConditionalCacheInterceptor interceptor;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(
      Response<dynamic>(requestOptions: RequestOptions(path: '')),
    );
    registerFallbackValue(
      DioException(requestOptions: RequestOptions(path: '')),
    );
    registerFallbackValue(
      HttpCacheEntry(
        url: '',
        data: null,
        cachedAt: DateTime.now(),
      ),
    );
  });

  setUp(() {
    mockStorage = MockHttpCacheStorage();
    interceptor = HttpConditionalCacheInterceptor(storage: mockStorage);
  });

  group('HttpConditionalCacheInterceptor Tests', () {
    const testUrl = 'https://example.com/playlist.m3u';

    test('injects If-None-Match and If-Modified-Since when cache entry exists',
        () async {
      // Arrange
      final cachedEntry = HttpCacheEntry(
        url: testUrl,
        etag: 'W/"12345"',
        lastModified: 'Sun, 22 Nov 2026 00:00:00 GMT',
        data: '#EXTM3U\n#EXTINF:-1,Channel\nhttp://stream',
        cachedAt: DateTime.now(),
      );
      when(() => mockStorage.get(testUrl)).thenAnswer((_) async => cachedEntry);

      final options = RequestOptions(path: testUrl, method: 'GET');
      final handler = MockRequestInterceptorHandler();

      // Act
      await interceptor.onRequest(options, handler);

      // Assert
      expect(options.headers['If-None-Match'], 'W/"12345"');
      expect(
        options.headers['If-Modified-Since'],
        'Sun, 22 Nov 2026 00:00:00 GMT',
      );
      verify(() => handler.next(options)).called(1);
    });

    test('does not inject conditional headers when no cache entry exists',
        () async {
      // Arrange
      when(() => mockStorage.get(testUrl)).thenAnswer((_) async => null);

      final options = RequestOptions(path: testUrl, method: 'GET');
      final handler = MockRequestInterceptorHandler();

      // Act
      await interceptor.onRequest(options, handler);

      // Assert
      expect(options.headers['If-None-Match'], isNull);
      expect(options.headers['If-Modified-Since'], isNull);
      verify(() => handler.next(options)).called(1);
    });

    test('bypasses cache lookup when extra bypass_cache is true', () async {
      // Arrange
      final options = RequestOptions(
        path: testUrl,
        method: 'GET',
        extra: {'bypass_cache': true},
      );
      final handler = MockRequestInterceptorHandler();

      // Act
      await interceptor.onRequest(options, handler);

      // Assert
      verifyNever(() => mockStorage.get(any()));
      verify(() => handler.next(options)).called(1);
    });

    test('saves 200 OK response with ETag and Last-Modified to storage',
        () async {
      // Arrange
      when(() => mockStorage.save(any())).thenAnswer((_) async {});

      final requestOptions = RequestOptions(path: testUrl, method: 'GET');
      final response = Response<String>(
        requestOptions: requestOptions,
        statusCode: 200,
        data: '#EXTM3U\n#EXTINF:-1,Live\nhttp://live',
        headers: Headers.fromMap({
          'etag': ['W/"abc"'],
          'last-modified': ['Sun, 22 Nov 2026 01:00:00 GMT'],
        }),
      );
      final handler = MockResponseInterceptorHandler();

      // Act
      await interceptor.onResponse(response, handler);

      // Assert
      final captured = verify(() => mockStorage.save(captureAny())).captured;
      final savedEntry = captured.first as HttpCacheEntry;
      expect(savedEntry.url, testUrl);
      expect(savedEntry.etag, 'W/"abc"');
      expect(savedEntry.lastModified, 'Sun, 22 Nov 2026 01:00:00 GMT');
      expect(savedEntry.data, response.data);
      verify(() => handler.next(response)).called(1);
    });

    test('resolves synthetic 200 response with cached data on 304 in onResponse',
        () async {
      // Arrange
      final cachedEntry = HttpCacheEntry(
        url: testUrl,
        etag: '"123"',
        data: '#EXTM3U\n#EXTINF:-1,Cached\nhttp://cached',
        cachedAt: DateTime.now(),
      );
      when(() => mockStorage.get(testUrl)).thenAnswer((_) async => cachedEntry);

      final requestOptions = RequestOptions(path: testUrl, method: 'GET');
      final response = Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: 304,
      );
      final handler = MockResponseInterceptorHandler();

      // Act
      await interceptor.onResponse(response, handler);

      // Assert
      final captured = verify(() => handler.resolve(captureAny())).captured;
      final resolved = captured.first as Response<dynamic>;
      expect(resolved.statusCode, 200);
      expect(resolved.data, cachedEntry.data);
      expect(resolved.extra['from_cache'], isTrue);
    });

    test('resolves synthetic 200 response with cached data on 304 in onError',
        () async {
      // Arrange
      final cachedEntry = HttpCacheEntry(
        url: testUrl,
        etag: '"123"',
        data: '#EXTM3U\n#EXTINF:-1,Cached Channel\nhttp://stream',
        cachedAt: DateTime.now(),
      );
      when(() => mockStorage.get(testUrl)).thenAnswer((_) async => cachedEntry);

      final requestOptions = RequestOptions(path: testUrl, method: 'GET');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 304,
        ),
      );
      final handler = MockErrorInterceptorHandler();

      // Act
      await interceptor.onError(dioError, handler);

      // Assert
      final captured = verify(() => handler.resolve(captureAny())).captured;
      final resolved = captured.first as Response<dynamic>;
      expect(resolved.statusCode, 200);
      expect(resolved.data, cachedEntry.data);
      expect(resolved.extra['from_cache'], isTrue);
    });
  });
}
