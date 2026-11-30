import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/core/network/connectivity/connectivity_status.dart';
import 'package:iptv_stream_app/core/network/connectivity/network_connectivity_service.dart';
import 'package:iptv_stream_app/core/network/interceptors/connectivity_gate_interceptor.dart';
import 'package:iptv_stream_app/core/network/network_exceptions.dart';

class MockNetworkConnectivityService extends Mock
    implements INetworkConnectivityService {}

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

void main() {
  late MockNetworkConnectivityService mockService;
  late ConnectivityGateInterceptor interceptor;
  late MockRequestInterceptorHandler handler;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(
      DioException(requestOptions: RequestOptions(path: '')),
    );
  });

  setUp(() {
    mockService = MockNetworkConnectivityService();
    interceptor = ConnectivityGateInterceptor(connectivityService: mockService);
    handler = MockRequestInterceptorHandler();
  });

  group('ConnectivityGateInterceptor Tests', () {
    test('passes request through when status is online', () {
      when(() => mockService.currentStatus).thenReturn(ConnectivityStatus.online);
      final options = RequestOptions(path: 'https://example.com');

      interceptor.onRequest(options, handler);

      verify(() => handler.next(options)).called(1);
      verifyNever(() => handler.reject(any()));
    });

    test('rejects request with NoInternetConnectionException when offline', () {
      when(() => mockService.currentStatus).thenReturn(ConnectivityStatus.offline);
      final options = RequestOptions(path: 'https://example.com');

      interceptor.onRequest(options, handler);

      final captured = verify(() => handler.reject(captureAny())).captured;
      expect(captured.first, isA<NoInternetConnectionException>());
      verifyNever(() => handler.next(any()));
    });

    test('rejects request with CaptivePortalException when in captive portal', () {
      when(() => mockService.currentStatus)
          .thenReturn(ConnectivityStatus.captivePortal);
      final options = RequestOptions(path: 'https://example.com');

      interceptor.onRequest(options, handler);

      final captured = verify(() => handler.reject(captureAny())).captured;
      expect(captured.first, isA<CaptivePortalException>());
      verifyNever(() => handler.next(any()));
    });

    test('allows request through if skip_connectivity_gate is true even if offline',
        () {
      when(() => mockService.currentStatus).thenReturn(ConnectivityStatus.offline);
      final options = RequestOptions(
        path: 'https://example.com/check',
        extra: {'skip_connectivity_gate': true},
      );

      interceptor.onRequest(options, handler);

      verify(() => handler.next(options)).called(1);
      verifyNever(() => handler.reject(any()));
    });
  });
}
