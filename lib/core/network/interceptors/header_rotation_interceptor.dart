import 'package:dio/dio.dart';
import '../header_profile.dart';
import '../headers/header_profile_catalog.dart';
import '../network_exceptions.dart';

class HeaderRotationInterceptor extends Interceptor {
  final Dio dio;
  final List<HeaderProfile> rotationChain;
  final Map<String, HeaderProfile> hostProfileCache;

  HeaderRotationInterceptor({
    required this.dio,
    this.rotationChain = HeaderProfileCatalog.defaultRotationOrder,
    Map<String, HeaderProfile>? hostProfileCache,
  }) : hostProfileCache = hostProfileCache ?? {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra['skip_header_rotation'] == true) {
      handler.next(options);
      return;
    }

    final host = options.uri.host;
    final cachedProfile = hostProfileCache[host];
    if (cachedProfile != null) {
      options.headers.addAll(cachedProfile.toMap());
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 403 ||
        err.requestOptions.extra['skip_header_rotation'] == true) {
      handler.next(err);
      return;
    }

    final attempt =
        (err.requestOptions.extra['header_rotation_attempt'] as int?) ?? 0;

    if (attempt >= rotationChain.length) {
      handler.reject(
        HeaderRotationExhaustedException(
          requestOptions: err.requestOptions,
          response: err.response,
          totalProfilesTried: rotationChain.length,
        ),
      );
      return;
    }

    await _retryWithNextProfile(err, handler, attempt);
  }

  Future<void> _retryWithNextProfile(
    DioException err,
    ErrorInterceptorHandler handler,
    int attempt,
  ) async {
    final nextProfile = rotationChain[attempt];
    final nextAttempt = attempt + 1;

    final newHeaders = Map<String, dynamic>.from(err.requestOptions.headers)
      ..addAll(nextProfile.toMap());

    final newExtra = Map<String, dynamic>.from(err.requestOptions.extra)
      ..['header_rotation_attempt'] = nextAttempt;

    final retryOptions = err.requestOptions.copyWith(
      headers: newHeaders,
      extra: newExtra,
    );

    try {
      final response = await dio.fetch(retryOptions);
      if (response.statusCode != null && response.statusCode! < 400) {
        final host = err.requestOptions.uri.host;
        if (host.isNotEmpty) {
          hostProfileCache[host] = nextProfile;
        }
        handler.resolve(response);
        return;
      }
      handler.next(err);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    } catch (_) {
      handler.next(err);
    }
  }
}
