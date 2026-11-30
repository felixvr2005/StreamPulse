import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Tokens de radio concéntrico para armonía óptica entre capas anidadas.
/// Principio: outer radius = inner radius + padding.
class ConcentricRadii {
  const ConcentricRadii._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double dock = 28.0;
  static const double pill = 999.0;

  /// Calcula el radio interior matemáticamente exacto según el radio exterior y el padding aplicado.
  static double inner(double outerRadius, double padding) {
    return math.max(0.0, outerRadius - padding);
  }

  /// Genera un [BorderRadius] concéntrico para un elemento anidado dentro de un contenedor.
  static BorderRadius innerBorderRadius({
    required double outerRadius,
    required double padding,
  }) {
    return BorderRadius.circular(inner(outerRadius, padding));
  }
}
