import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/core/network/header_profile.dart';
import 'package:iptv_stream_app/core/network/headers/header_profile_catalog.dart';
import 'package:iptv_stream_app/core/network/interceptors/header_rotation_interceptor.dart';
import 'package:iptv_stream_app/core/network/network_exceptions.dart';

class MockDio extends Mock implements Dio {}

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

void main() {
  late MockDio mockDio;
  late HeaderRotationInterceptor interceptor;

  const testHost = 'cdn.iptv-stream.com';
  const testUrl = 'https://$testHost/live.m3u8';

  final testRotationChain = [
    HeaderProfileCatalog.vlc,
    HeaderProfileCatalog.exoPlayer,
    HeaderProfileCatalog.smartTv,
  ];

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(
      Response<dynamic>(requestOptions: RequestOptions(path: '')),
    );
    registerFallbackValue(
      DioException(requestOptions: RequestOptions(path: '')),
    );
  });

  setUp(() {
    mockDio = MockDio();
    interceptor = HeaderRotationInterceptor(
      dio: mockDio,
      rotationChain: testRotationChain,
    );
  });

  group('HeaderRotationInterceptor Tests', () {
    test('retries request with next HeaderProfile on 403 Forbidden', () async {
      // Arrange
      final requestOptions = RequestOptions(
        path: testUrl,
        headers: {'User-Agent': HeaderProfileCatalog.standard.userAgent},
        extra: {'header_rotation_attempt': 0},
      );
      final error = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 403),
      );
      final handler = MockErrorInterceptorHandler();

      when(() => mockDio.fetch(any())).thenAnswer((invocation) async {
        final opts = invocation.positionalArguments.first as RequestOptions;
        return Response(requestOptions: opts, statusCode: 200, data: 'SUCCESS');
      });

      // Act
      await interceptor.onError(error, handler);

      // Assert
      final captured = verify(() => mockDio.fetch(captureAny())).captured;
      final retryOptions = captured.first as RequestOptions;
      expect(
        retryOptions.headers['User-Agent'],
        HeaderProfileCatalog.vlc.userAgent,
      );
      expect(retryOptions.extra['header_rotation_attempt'], 1);
      verify(() => handler.resolve(any())).called(1);
    });

    test('memorizes winning profile for host and applies in onRequest', () async {
      // Arrange
      final hostCache = <String, HeaderProfile>{};
      interceptor = HeaderRotationInterceptor(
        dio: mockDio,
        rotationChain: testRotationChain,
        hostProfileCache: hostCache,
      );

      final requestOptions = RequestOptions(
        path: testUrl,
        headers: {'User-Agent': HeaderProfileCatalog.standard.userAgent},
        extra: {'header_rotation_attempt': 1},
      );
      final error = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 403),
      );
      final errorHandler = MockErrorInterceptorHandler();

      when(() => mockDio.fetch(any())).thenAnswer((invocation) async {
        final opts = invocation.positionalArguments.first as RequestOptions;
        return Response(requestOptions: opts, statusCode: 200, data: 'OK');
      });

      // Act: Trigger 403 which succeeds with ExoPlayer
      await interceptor.onError(error, errorHandler);

      // Assert winning profile was cached
      expect(hostCache[testHost], HeaderProfileCatalog.exoPlayer);

      // Act: Next request to same host automatically receives winning profile
      final newOptions = RequestOptions(path: testUrl);
      final requestHandler = MockRequestInterceptorHandler();
      interceptor.onRequest(newOptions, requestHandler);

      expect(
        newOptions.headers['User-Agent'],
        HeaderProfileCatalog.exoPlayer.userAgent,
      );
      verify(() => requestHandler.next(newOptions)).called(1);
    });

    test('rejects with HeaderRotationExhaustedException when all profiles fail',
        () async {
      // Arrange
      final requestOptions = RequestOptions(
        path: testUrl,
        extra: {'header_rotation_attempt': testRotationChain.length},
      );
      final error = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 403),
      );
      final handler = MockErrorInterceptorHandler();

      // Act
      await interceptor.onError(error, handler);

      // Assert
      final captured = verify(() => handler.reject(captureAny())).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError, isA<HeaderRotationExhaustedException>());
      expect(
        (rejectedError as HeaderRotationExhaustedException).totalProfilesTried,
        testRotationChain.length,
      );
    });

    test('ignores non-403 errors and delegates downstream', () async {
      // Arrange
      final requestOptions = RequestOptions(path: testUrl);
      final error = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 500),
      );
      final handler = MockErrorInterceptorHandler();

      // Act
      await interceptor.onError(error, handler);

      // Assert
      verify(() => handler.next(error)).called(1);
      verifyNever(() => mockDio.fetch(any()));
    });
  });
}
