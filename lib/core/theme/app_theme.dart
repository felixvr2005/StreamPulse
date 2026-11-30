import 'package:flutter/material.dart';

import '../../features/theme/domain/entities/app_theme_config.dart';
import 'tokens/app_colors.dart';
import 'tokens/app_radii.dart';
import 'tokens/app_typography.dart';

/// Motor de temas dinámico de StreamPulse inspirado en Linear, Arc Browser y Revolut Dark Mode.
class AppTheme {
  const AppTheme._();

  // Compatibilidad hacia atrás con referencias estáticas existentes
  static const Color background = AppColors.background;
  static const Color surface = AppColors.surface2;
  static const Color card = AppColors.surface2;
  static const Color primary = AppColors.neonCyan;
  static const Color secondary = AppColors.neonMint;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color accent = AppColors.neonCyan;

  /// Tema por defecto (Electric Cyan)
  static ThemeData get darkTheme => buildTheme(const AppThemeConfig());

  /// Construye un [ThemeData] reactivo según la configuración activa de acento neón y contraste.
  static ThemeData buildTheme(AppThemeConfig config) {
    final activeAccent = config.neonAccent;
    final primaryColor = activeAccent.color;
    final onPrimaryColor = activeAccent.darkForeground;

    final resolvedBg = AppColors.resolveBackground(oledPureBlack: config.oledPureBlack);
    final resolvedSurface = AppColors.resolveSurface2(oledPureBlack: config.oledPureBlack);
    final resolvedModalSurface = AppColors.resolveSurface3(oledPureBlack: config.oledPureBlack);

    final colorScheme = ColorScheme.dark(
      primary: primaryColor,
      onPrimary: onPrimaryColor,
      secondary: AppColors.neonMint,
      surface: resolvedSurface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.borderSubtle,
      outlineVariant: AppColors.borderHover,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: resolvedBg,
      colorScheme: colorScheme,
      canvasColor: resolvedBg,
      dividerColor: AppColors.borderSubtle,
      textTheme: const TextTheme(
        displayLarge: AppTypography.displayLarge,
        displayMedium: AppTypography.displayMedium,
        titleLarge: AppTypography.titleLarge,
        titleMedium: AppTypography.titleMedium,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelSmall: AppTypography.labelSmall,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge,
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: resolvedSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ConcentricRadii.md),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1.0),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: resolvedModalSurface,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ConcentricRadii.lg),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1.0),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: resolvedModalSurface,
        elevation: 16,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(ConcentricRadii.xl)),
          side: BorderSide(color: AppColors.borderSubtle, width: 1.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConcentricRadii.sm),
          ),
          textStyle: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderHover, width: 1.0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConcentricRadii.sm),
          ),
        ),
      ),
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: 20,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: resolvedModalSurface,
          borderRadius: BorderRadius.circular(ConcentricRadii.xs),
          border: Border.all(color: AppColors.borderSubtle, width: 1.0),
        ),
        textStyle: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
