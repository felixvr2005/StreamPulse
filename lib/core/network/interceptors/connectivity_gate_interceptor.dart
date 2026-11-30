import 'package:dio/dio.dart';
import '../connectivity/connectivity_status.dart';
import '../connectivity/network_connectivity_service.dart';
import '../network_exceptions.dart';

class ConnectivityGateInterceptor extends Interceptor {
  final INetworkConnectivityService connectivityService;

  ConnectivityGateInterceptor({required this.connectivityService});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (options.extra['skip_connectivity_gate'] == true) {
      handler.next(options);
      return;
    }

    final status = connectivityService.currentStatus;
    if (status == ConnectivityStatus.offline) {
      handler.reject(
        NoInternetConnectionException(requestOptions: options),
      );
      return;
    }

    if (status == ConnectivityStatus.captivePortal) {
      handler.reject(
        CaptivePortalException(requestOptions: options),
      );
      return;
    }

    handler.next(options);
  }
}
