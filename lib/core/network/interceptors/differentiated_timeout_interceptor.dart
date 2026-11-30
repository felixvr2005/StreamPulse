import 'package:dio/dio.dart';
import '../timeouts/network_timeout_policy.dart';

class DifferentiatedTimeoutInterceptor extends Interceptor {
  final NetworkTimeoutPolicy defaultPolicy;

  DifferentiatedTimeoutInterceptor({
    this.defaultPolicy = NetworkTimeoutPolicy.api,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final policy =
        (options.extra['timeout_policy'] as NetworkTimeoutPolicy?) ??
            defaultPolicy;

    options.connectTimeout = policy.connectTimeout;
    options.sendTimeout = policy.sendTimeout;
    options.receiveTimeout = policy.receiveTimeout;

    handler.next(options);
  }
}
