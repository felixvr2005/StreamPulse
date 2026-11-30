import 'package:dio/dio.dart';

/// Excepción lanzada cuando no existe conexión a internet real verificada
class NoInternetConnectionException extends DioException {
  NoInternetConnectionException({
    required super.requestOptions,
  }) : super(
          message: 'Sin conexión a internet real verificada (DNS inalcanzable).',
          type: DioExceptionType.connectionError,
        );
}

/// Excepción lanzada cuando la red está capturada por un portal cautivo
class CaptivePortalException extends DioException {
  CaptivePortalException({
    required super.requestOptions,
  }) : super(
          message: 'Red retenida por Portal Cautivo. Se requiere autenticación.',
          type: DioExceptionType.badResponse,
        );
}

/// Excepción lanzada cuando todos los perfiles de cabeceras en rotación fallaron con 403
class HeaderRotationExhaustedException extends DioException {
  final int totalProfilesTried;

  HeaderRotationExhaustedException({
    required super.requestOptions,
    required super.response,
    required this.totalProfilesTried,
  }) : super(
          message:
              'Acceso denegado (403 Forbidden). Se agotaron los $totalProfilesTried perfiles de rotación.',
          type: DioExceptionType.badResponse,
        );
}
