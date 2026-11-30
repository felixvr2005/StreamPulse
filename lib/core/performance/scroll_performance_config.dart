import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Constantes y directrices de rendimiento para listas y grids virtualizados a 60/120 FPS.
class ScrollPerformanceConfig {
  const ScrollPerformanceConfig._();

  /// Extensión de caché horizontal (aproximadamente 1 póster fuera de pantalla = 150dp).
  static const double cacheExtentHorizontal = 150.0;
  static const ScrollCacheExtent scrollCacheExtentHorizontal =
      ScrollCacheExtent.pixels(150.0);

  /// Extensión de caché vertical (aproximadamente 2-3 filas fuera de pantalla = 300dp).
  static const double cacheExtentVertical = 300.0;
  static const ScrollCacheExtent scrollCacheExtentVertical =
      ScrollCacheExtent.pixels(300.0);

  /// Altura fija para celdas de canales IPTV en catálogo para evitar recálculos dinámicos.
  static const double itemExtentChannelTile = 72.0;

  /// Ancho fijo para tarjetas VOD en carruseles horizontales.
  static const double itemExtentVodCard = 145.0;

  /// Física de scroll nativa optimizada con amortiguación
  static const ScrollPhysics defaultScrollPhysics = BouncingScrollPhysics();
}
