import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import 'cache/http_cache_storage.dart';
import 'cache/in_memory_http_cache_storage.dart';
import 'connectivity/network_connectivity_service.dart';
import 'connectivity/real_dns_connectivity_service.dart';
import 'interceptors/connectivity_gate_interceptor.dart';
import 'interceptors/differentiated_timeout_interceptor.dart';
import 'interceptors/header_rotation_interceptor.dart';
import 'interceptors/http_conditional_cache_interceptor.dart';
import 'interceptors/tmdb_rate_limit_interceptor.dart';
import 'timeouts/network_timeout_policy.dart';

/// Almacenamiento en memoria para caché HTTP diferencial (ETags y 304)
final httpCacheStorageProvider = Provider<IHttpCacheStorage>((ref) {
  return InMemoryHttpCacheStorage();
});

/// Servicio de comprobación de conectividad real mediante DNS & IP
final networkConnectivityServiceProvider =
    Provider<INetworkConnectivityService>((ref) {
  final service = RealDnsConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Cliente Dio optimizado para llamadas a APIs REST y TMDB (Timeouts agresivos 3-5s)
final apiDioProvider = Provider<Dio>((ref) {
  final connectivity = ref.watch(networkConnectivityServiceProvider);
  final dio = Dio(
    BaseOptions(
      connectTimeout: NetworkTimeoutPolicy.api.connectTimeout,
      sendTimeout: NetworkTimeoutPolicy.api.sendTimeout,
      receiveTimeout: NetworkTimeoutPolicy.api.receiveTimeout,
      headers: {
        if (!kIsWeb) 'User-Agent': AppConstants.defaultUserAgent,
        'Accept': 'application/json, text/plain, */*',
      },
    ),
  );

  dio.interceptors.addAll([
    ConnectivityGateInterceptor(connectivityService: connectivity),
    DifferentiatedTimeoutInterceptor(defaultPolicy: NetworkTimeoutPolicy.api),
    TmdbRateLimitInterceptor(dio: dio),
  ]);

  return dio;
});

/// Cliente Dio optimizado para listas M3U, EPG XMLTV y streaming IPTV
/// Con soporte diferencial 304 (ETag), rotación 403 y timeouts extendidos
final iptvDioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(httpCacheStorageProvider);
  final connectivity = ref.watch(networkConnectivityServiceProvider);

  final dio = Dio(
    BaseOptions(
      connectTimeout: NetworkTimeoutPolicy.iptvPlaylist.connectTimeout,
      sendTimeout: NetworkTimeoutPolicy.iptvPlaylist.sendTimeout,
      receiveTimeout: NetworkTimeoutPolicy.iptvPlaylist.receiveTimeout,
      headers: {
        if (!kIsWeb) 'User-Agent': AppConstants.defaultUserAgent,
        'Accept': '*/*',
      },
    ),
  );

  dio.interceptors.addAll([
    ConnectivityGateInterceptor(connectivityService: connectivity),
    HttpConditionalCacheInterceptor(storage: storage),
    HeaderRotationInterceptor(dio: dio),
    DifferentiatedTimeoutInterceptor(
      defaultPolicy: NetworkTimeoutPolicy.iptvPlaylist,
    ),
  ]);

  return dio;
});

/// Cliente Dio para descargas masivas en segundo plano (Timeouts largos 120s)
final downloadDioProvider = Provider<Dio>((ref) {
  final connectivity = ref.watch(networkConnectivityServiceProvider);
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 120),
    ),
  );

  dio.interceptors.add(
    ConnectivityGateInterceptor(connectivityService: connectivity),
  );

  return dio;
});

/// Proveedor base genérico mantenido por retrocompatibilidad
final dioProvider = Provider<Dio>((ref) {
  return ref.watch(apiDioProvider);
});
