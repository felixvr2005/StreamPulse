import 'package:dio/dio.dart';
import '../cache/http_cache_entry.dart';
import '../cache/http_cache_storage.dart';

class HttpConditionalCacheInterceptor extends Interceptor {
  final IHttpCacheStorage storage;

  HttpConditionalCacheInterceptor({required this.storage});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.method.toUpperCase() != 'GET' ||
        options.extra['bypass_cache'] == true) {
      handler.next(options);
      return;
    }

    final url = options.uri.toString();
    final cached = await storage.get(url);
    if (cached != null) {
      if (cached.etag != null) {
        options.headers['If-None-Match'] = cached.etag;
      }
      if (cached.lastModified != null) {
        options.headers['If-Modified-Since'] = cached.lastModified;
      }
      options.extra['_cached_entry'] = cached;
    }

    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    if (response.statusCode == 304) {
      final cachedResponse = await _resolve304(response.requestOptions);
      if (cachedResponse != null) {
        handler.resolve(cachedResponse);
        return;
      }
    }

    if (response.statusCode == 200 && response.requestOptions.method == 'GET') {
      await _cacheResponseIfEligible(response);
    }

    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 304) {
      final cachedResponse = await _resolve304(err.requestOptions);
      if (cachedResponse != null) {
        handler.resolve(cachedResponse);
        return;
      }
    }

    handler.next(err);
  }

  Future<void> _cacheResponseIfEligible(Response response) async {
    final etag = response.headers.value('etag');
    final lastModified = response.headers.value('last-modified');

    if (etag != null || lastModified != null) {
      final entry = HttpCacheEntry(
        url: response.requestOptions.uri.toString(),
        etag: etag,
        lastModified: lastModified,
        data: response.data,
        headers: response.headers.map,
        cachedAt: DateTime.now(),
        statusCode: 200,
      );
      await storage.save(entry);
    }
  }

  Future<Response<dynamic>?> _resolve304(RequestOptions options) async {
    var cached = options.extra['_cached_entry'] as HttpCacheEntry?;
    cached ??= await storage.get(options.uri.toString());

    if (cached != null) {
      return Response<dynamic>(
        requestOptions: options,
        data: cached.data,
        statusCode: 200,
        statusMessage: 'OK (From Conditional 304 Cache)',
        extra: {
          ...options.extra,
          'from_cache': true,
        },
      );
    }
    return null;
  }
}
