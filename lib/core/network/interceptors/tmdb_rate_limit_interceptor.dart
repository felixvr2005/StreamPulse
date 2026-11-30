import 'dart:async';
import 'package:dio/dio.dart';

/// Interceptor anti-rate limit para TMDB con semáforo de concurrencia (máx 5 peticiones),
/// captura de HTTP 429 con parsing de Retry-After, cooldown global y backoff exponencial.
class TmdbRateLimitInterceptor extends Interceptor {
  final Dio? dio;
  final int maxConcurrent;
  final int maxRetries;
  final Duration initialBackoff;

  int _activeRequests = 0;
  final List<Completer<void>> _waitQueue = [];
  DateTime? _cooldownUntil;

  TmdbRateLimitInterceptor({
    this.dio,
    this.maxConcurrent = 5,
    this.maxRetries = 3,
    this.initialBackoff = const Duration(milliseconds: 500),
  });

  /// Número de peticiones activas actualmente en vuelo.
  int get activeRequests => _activeRequests;

  /// Número de permisos disponibles en el semáforo.
  int get availablePermits =>
      (maxConcurrent - _activeRequests).clamp(0, maxConcurrent);

  /// Indica si hay un enfriamiento global activo tras un error HTTP 429.
  bool get isCooldownActive {
    if (_cooldownUntil == null) return false;
    if (DateTime.now().isBefore(_cooldownUntil!)) return true;
    _cooldownUntil = null;
    return false;
  }

  /// Fecha y hora hasta la cual el cooldown global está activo.
  DateTime? get cooldownUntil => _cooldownUntil;

  /// Parsea la cabecera Retry-After (en segundos enteros o decimales).
  static Duration? parseRetryAfter(String? header) {
    if (header == null) return null;
    final clean = header.trim();
    if (clean.isEmpty) return null;

    final seconds = int.tryParse(clean);
    if (seconds != null) {
      return Duration(seconds: seconds);
    }

    final doubleSeconds = double.tryParse(clean);
    if (doubleSeconds != null) {
      return Duration(milliseconds: (doubleSeconds * 1000).round());
    }

    return null;
  }

  bool _isTmdb(RequestOptions options) {
    final host = options.uri.host.toLowerCase();
    return host.contains('themoviedb.org');
  }

  Future<void> _acquirePermit() async {
    if (_activeRequests < maxConcurrent) {
      _activeRequests++;
      return;
    }
    final completer = Completer<void>();
    _waitQueue.add(completer);
    await completer.future;
  }

  void _releasePermit() {
    if (_waitQueue.isNotEmpty) {
      final next = _waitQueue.removeAt(0);
      if (!next.isCompleted) {
        next.complete();
      }
    } else {
      if (_activeRequests > 0) {
        _activeRequests--;
      }
    }
  }

  Future<void> _awaitCooldownIfActive() async {
    if (isCooldownActive && _cooldownUntil != null) {
      final remaining = _cooldownUntil!.difference(DateTime.now());
      if (remaining > Duration.zero) {
        await Future.delayed(remaining);
      }
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isTmdb(options)) {
      handler.next(options);
      return;
    }

    await _awaitCooldownIfActive();
    await _acquirePermit();
    await _awaitCooldownIfActive();

    options.extra['_tmdb_permit_held'] = true;
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.extra['_tmdb_permit_held'] == true) {
      response.requestOptions.extra.remove('_tmdb_permit_held');
      _releasePermit();
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.requestOptions.extra['_tmdb_permit_held'] == true) {
      err.requestOptions.extra.remove('_tmdb_permit_held');
      _releasePermit();
    }

    final statusCode = err.response?.statusCode;
    final attempt =
        (err.requestOptions.extra['_tmdb_retry_attempt'] as int?) ?? 0;

    if (statusCode == 429 &&
        attempt < maxRetries &&
        _isTmdb(err.requestOptions)) {
      final retryAfterStr = err.response?.headers.value('retry-after');
      final retryAfter = parseRetryAfter(retryAfterStr);
      final delay = retryAfter ?? (initialBackoff * (1 << attempt));

      _cooldownUntil = DateTime.now().add(delay);
      await Future.delayed(delay);

      err.requestOptions.extra['_tmdb_retry_attempt'] = attempt + 1;
      try {
        final client = dio ?? Dio();
        final response = await client.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } on DioException catch (retryErr) {
        handler.reject(retryErr);
        return;
      } catch (e) {
        handler.reject(
          DioException(requestOptions: err.requestOptions, error: e),
        );
        return;
      }
    }

    handler.next(err);
  }
}
