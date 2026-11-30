import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/theme/app_theme.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_colors.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/app_theme_config.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/neon_accent.dart';

void main() {
  group('AppTheme OLED Pure Black Engine Specifications', () {
    test('buildTheme with oledPureBlack: true calibrates absolute black #000000 surfaces', () {
      // Arrange
      const config = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        oledPureBlack: true,
      );

      // Act
      final theme = AppTheme.buildTheme(config);

      // Assert - OLED Pure Black specifications
      expect(theme.scaffoldBackgroundColor, equals(const Color(0xFF000000)));
      expect(theme.canvasColor, equals(const Color(0xFF000000)));
      expect(theme.colorScheme.surface, equals(const Color(0xFF121212)));
      expect(theme.cardTheme.color, equals(const Color(0xFF121212)));
      expect(theme.dialogTheme.backgroundColor, equals(const Color(0xFF181818)));
      expect(theme.bottomSheetTheme.backgroundColor, equals(const Color(0xFF181818)));

      // Verifications with AppColors resolvers
      expect(theme.scaffoldBackgroundColor, equals(AppColors.resolveBackground(oledPureBlack: true)));
      expect(theme.colorScheme.surface, equals(AppColors.resolveSurface2(oledPureBlack: true)));
      expect(theme.dialogTheme.backgroundColor, equals(AppColors.resolveSurface3(oledPureBlack: true)));
    });

    test('buildTheme with oledPureBlack: false calibrates standard dark surfaces (#08090C)', () {
      // Arrange
      const config = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        oledPureBlack: false,
      );

      // Act
      final theme = AppTheme.buildTheme(config);

      // Assert - Standard Dark Palette specifications
      expect(theme.scaffoldBackgroundColor, equals(AppColors.background));
      expect(theme.canvasColor, equals(AppColors.background));
      expect(theme.scaffoldBackgroundColor, equals(const Color(0xFF08090C)));
      expect(theme.colorScheme.surface, equals(AppColors.surface2));
      expect(theme.colorScheme.surface, equals(const Color(0xFF161922)));
      expect(theme.cardTheme.color, equals(AppColors.surface2));
      expect(theme.dialogTheme.backgroundColor, equals(AppColors.surface3));
      expect(theme.dialogTheme.backgroundColor, equals(const Color(0xFF1D2230)));
      expect(theme.bottomSheetTheme.backgroundColor, equals(AppColors.surface3));

      // Verifications with AppColors resolvers
      expect(theme.scaffoldBackgroundColor, equals(AppColors.resolveBackground(oledPureBlack: false)));
      expect(theme.colorScheme.surface, equals(AppColors.resolveSurface2(oledPureBlack: false)));
      expect(theme.dialogTheme.backgroundColor, equals(AppColors.resolveSurface3(oledPureBlack: false)));
    });

    test('AppTheme.darkTheme defaults to OLED pure black when default config is used', () {
      // Act
      final theme = AppTheme.darkTheme;

      // Assert
      expect(theme.scaffoldBackgroundColor, equals(const Color(0xFF000000)));
      expect(theme.canvasColor, equals(const Color(0xFF000000)));
      expect(theme.colorScheme.surface, equals(const Color(0xFF121212)));
    });

    test('Neon accent color and typography are preserved regardless of oledPureBlack setting', () {
      // Arrange
      const oledConfig = AppThemeConfig(
        neonAccent: NeonAccent.mint,
        oledPureBlack: true,
      );
      const standardConfig = AppThemeConfig(
        neonAccent: NeonAccent.mint,
        oledPureBlack: false,
      );

      // Act
      final oledTheme = AppTheme.buildTheme(oledConfig);
      final standardTheme = AppTheme.buildTheme(standardConfig);

      // Assert
      expect(oledTheme.colorScheme.primary, equals(NeonAccent.mint.color));
      expect(standardTheme.colorScheme.primary, equals(NeonAccent.mint.color));
      expect(oledTheme.colorScheme.onSurface, equals(AppColors.textPrimary));
      expect(standardTheme.colorScheme.onSurface, equals(AppColors.textPrimary));
      expect(oledTheme.brightness, equals(Brightness.dark));
      expect(standardTheme.brightness, equals(Brightness.dark));
    });
  });
}
