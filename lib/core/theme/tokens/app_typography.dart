import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Jerarquía tipográfica de alto contraste con tracking óptico negativo en títulos grandes.
class AppTypography {
  const AppTypography._();

  static const TextStyle displayLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 28.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.2,
  );

  static const TextStyle displayMedium = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 22.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    height: 1.25,
  );

  static const TextStyle titleLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle titleMedium = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.35,
  );

  static const TextStyle bodyMedium = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.0,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    color: AppColors.textTertiary,
    fontSize: 11.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle labelSmall = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 10.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  /// Mono/Tabular numbers para contadores, latencias y marcas de tiempo
  static const TextStyle tabularMono = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
