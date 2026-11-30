import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/core/network/interceptors/differentiated_timeout_interceptor.dart';
import 'package:iptv_stream_app/core/network/timeouts/network_timeout_policy.dart';

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

void main() {
  late DifferentiatedTimeoutInterceptor interceptor;
  late MockRequestInterceptorHandler handler;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    interceptor = DifferentiatedTimeoutInterceptor(
      defaultPolicy: NetworkTimeoutPolicy.api,
    );
    handler = MockRequestInterceptorHandler();
  });

  group('DifferentiatedTimeoutInterceptor Tests', () {
    test('applies defaultPolicy (API: 3s connect, 5s receive) when not specified', () {
      final options = RequestOptions(path: 'https://api.themoviedb.org/3/movie');
      interceptor.onRequest(options, handler);

      expect(options.connectTimeout, const Duration(seconds: 3));
      expect(options.sendTimeout, const Duration(seconds: 3));
      expect(options.receiveTimeout, const Duration(seconds: 5));
      verify(() => handler.next(options)).called(1);
    });

    test('applies extended EPG XML policy (15s connect, 120s receive) from extra', () {
      final options = RequestOptions(
        path: 'https://example.com/epg.xml.gz',
        extra: {'timeout_policy': NetworkTimeoutPolicy.epgXml},
      );
      interceptor.onRequest(options, handler);

      expect(options.connectTimeout, const Duration(seconds: 15));
      expect(options.sendTimeout, const Duration(seconds: 15));
      expect(options.receiveTimeout, const Duration(seconds: 120));
      verify(() => handler.next(options)).called(1);
    });

    test('applies IPTV Playlist policy (10s connect, 60s receive) from extra', () {
      final options = RequestOptions(
        path: 'https://example.com/channels.m3u',
        extra: {'timeout_policy': NetworkTimeoutPolicy.iptvPlaylist},
      );
      interceptor.onRequest(options, handler);

      expect(options.connectTimeout, const Duration(seconds: 10));
      expect(options.sendTimeout, const Duration(seconds: 10));
      expect(options.receiveTimeout, const Duration(seconds: 60));
      verify(() => handler.next(options)).called(1);
    });
  });
}
