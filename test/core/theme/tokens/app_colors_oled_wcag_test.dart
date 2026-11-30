import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_colors.dart';

/// Helper functions that strictly implement the W3C WCAG 2.1 relative luminance
/// and contrast ratio specifications.
/// Reference: https://www.w3.org/TR/WCAG21/#dfn-relative-luminance
double _sRgbToLinear(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double calculateRelativeLuminance(Color color) {
  // In Flutter, color.r, color.g, color.b provide normalized sRGB channels [0.0, 1.0]
  final r = _sRgbToLinear(color.r);
  final g = _sRgbToLinear(color.g);
  final b = _sRgbToLinear(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double calculateContrastRatio(Color colorA, Color colorB) {
  final l1 = calculateRelativeLuminance(colorA);
  final l2 = calculateRelativeLuminance(colorB);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG 2.1 Formula Mathematical Verification', () {
    test('Pure black and pure white have expected boundary luminances', () {
      const pureBlack = Color(0xFF000000);
      const pureWhite = Color(0xFFFFFFFF);

      expect(calculateRelativeLuminance(pureBlack), equals(0.0));
      expect(calculateRelativeLuminance(pureWhite), closeTo(1.0, 0.0001));
    });

    test('Contrast ratio between pure black and pure white reaches maximum 21.0:1', () {
      const pureBlack = Color(0xFF000000);
      const pureWhite = Color(0xFFFFFFFF);

      final ratio = calculateContrastRatio(pureWhite, pureBlack);
      expect(ratio, closeTo(21.0, 0.01));
    });

    test('Contrast ratio between identical colors is minimum 1.0:1', () {
      const black = Color(0xFF000000);
      const cyan = Color(0xFF00F0FF);

      expect(calculateContrastRatio(black, black), equals(1.0));
      expect(calculateContrastRatio(cyan, cyan), equals(1.0));
    });

    test('Contrast ratio calculation is commutative', () {
      const colorA = Color(0xFFF9FAFB);
      const colorB = Color(0xFF000000);

      expect(
        calculateContrastRatio(colorA, colorB),
        equals(calculateContrastRatio(colorB, colorA)),
      );
    });
  });

  group('OLED Absolute Black Token & Contrast Ratios against #000000', () {
    test('AppColors.oledBlack is exact ARGB 0xFF000000 with 0.0 relative luminance', () {
      // Arrange & Act
      const oledBlack = AppColors.oledBlack;

      // Assert
      expect(oledBlack.toARGB32(), equals(0xFF000000));
      expect((oledBlack.a * 255).round(), equals(255));
      expect((oledBlack.r * 255).round(), equals(0));
      expect((oledBlack.g * 255).round(), equals(0));
      expect((oledBlack.b * 255).round(), equals(0));
      expect(calculateRelativeLuminance(oledBlack), equals(0.0));
    });

    test('AppColors.textPrimary (#F9FAFB) has contrast ratio > 19:1 (exceeds WCAG AAA 7:1)', () {
      // Arrange
      const fg = AppColors.textPrimary;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFFF9FAFB)));
      expect(ratio, greaterThan(19.0));
      expect(ratio, greaterThan(7.0)); // WCAG AAA requirement
    });

    test('AppColors.textSecondary (#94A3B8) has contrast ratio > 6:1 (exceeds WCAG AA 4.5:1)', () {
      // Arrange
      const fg = AppColors.textSecondary;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFF94A3B8)));
      expect(ratio, greaterThan(6.0));
      expect(ratio, greaterThan(4.5)); // WCAG AA requirement
    });

    test('AppColors.textTertiary (#64748B) has contrast ratio >= 4.4:1 (satisfies WCAG AA for UI components >= 3:1)', () {
      // Arrange
      const fg = AppColors.textTertiary;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFF64748B)));
      expect(ratio, greaterThanOrEqualTo(4.4));
      expect(ratio, greaterThan(3.0)); // WCAG AA for UI graphical objects & components
    });

    test('AppColors.neonCyan (#00F0FF) has contrast ratio > 14:1 (exceeds WCAG AAA 7:1)', () {
      // Arrange
      const fg = AppColors.neonCyan;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFF00F0FF)));
      expect(ratio, greaterThan(14.0));
      expect(ratio, greaterThan(7.0)); // WCAG AAA requirement
    });

    test('AppColors.neonMint (#00FFA3) has contrast ratio > 15:1 (exceeds WCAG AAA 7:1)', () {
      // Arrange
      const fg = AppColors.neonMint;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFF00FFA3)));
      expect(ratio, greaterThan(15.0));
      expect(ratio, greaterThan(7.0)); // WCAG AAA requirement
    });

    test('AppColors.neonRacingYellow (#FFE600) has contrast ratio > 16:1 (exceeds WCAG AAA 7:1)', () {
      // Arrange
      const fg = AppColors.neonRacingYellow;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFFFFE600)));
      expect(ratio, greaterThan(16.0));
      expect(ratio, greaterThan(7.0)); // WCAG AAA requirement
    });

    test('AppColors.neonPurple (#B026FF) has contrast ratio >= 4.5:1 (satisfies WCAG AA 4.5:1 & UI components >= 3:1)', () {
      // Arrange
      const fg = AppColors.neonPurple;
      const bg = AppColors.oledBlack;

      // Act
      final ratio = calculateContrastRatio(fg, bg);

      // Assert
      expect(fg, equals(const Color(0xFFB026FF)));
      expect(ratio, greaterThanOrEqualTo(4.5));
      expect(ratio, greaterThan(3.0)); // WCAG AA for UI components
    });
  });

  group('Surface Resolver Helpers (AppColors.resolve*) Tests', () {
    test('resolveBackground switches between oledBlack and standard obsidian background', () {
      expect(
        AppColors.resolveBackground(oledPureBlack: true),
        equals(AppColors.oledBlack),
      );
      expect(
        AppColors.resolveBackground(oledPureBlack: false),
        equals(AppColors.background),
      );
      expect(
        AppColors.resolveBackground(oledPureBlack: true),
        equals(const Color(0xFF000000)),
      );
      expect(
        AppColors.resolveBackground(oledPureBlack: false),
        equals(const Color(0xFF08090C)),
      );
    });

    test('resolveSurface1 switches between calibrated OLED surface1 (#0A0A0A) and standard surface1', () {
      expect(
        AppColors.resolveSurface1(oledPureBlack: true),
        equals(const Color(0xFF0A0A0A)),
      );
      expect(
        AppColors.resolveSurface1(oledPureBlack: false),
        equals(AppColors.surface1),
      );
    });

    test('resolveSurface2 switches between calibrated OLED surface2 (#121212) and standard surface2', () {
      expect(
        AppColors.resolveSurface2(oledPureBlack: true),
        equals(const Color(0xFF121212)),
      );
      expect(
        AppColors.resolveSurface2(oledPureBlack: false),
        equals(AppColors.surface2),
      );
    });

    test('resolveSurface3 switches between calibrated OLED surface3 (#181818) and standard surface3', () {
      expect(
        AppColors.resolveSurface3(oledPureBlack: true),
        equals(const Color(0xFF181818)),
      );
      expect(
        AppColors.resolveSurface3(oledPureBlack: false),
        equals(AppColors.surface3),
      );
    });

    test('resolveSurfaceGlass switches between OLED glass and standard surfaceGlass', () {
      final oledGlass = AppColors.resolveSurfaceGlass(oledPureBlack: true);
      final standardGlass = AppColors.resolveSurfaceGlass(oledPureBlack: false);

      expect(standardGlass, equals(AppColors.surfaceGlass));
      expect((oledGlass.a * 255).round(), equals(0xB8)); // 72% opacity maintained
      expect(oledGlass, equals(const Color(0xB8181818)));
    });

    test('OLED surface tiers preserve perceptual elevation order and darkness', () {
      final bgLum = calculateRelativeLuminance(AppColors.resolveBackground(oledPureBlack: true));
      final s1Lum = calculateRelativeLuminance(AppColors.resolveSurface1(oledPureBlack: true));
      final s2Lum = calculateRelativeLuminance(AppColors.resolveSurface2(oledPureBlack: true));
      final s3Lum = calculateRelativeLuminance(AppColors.resolveSurface3(oledPureBlack: true));

      expect(bgLum, equals(0.0));
      expect(s1Lum, greaterThan(bgLum));
      expect(s2Lum, greaterThan(s1Lum));
      expect(s3Lum, greaterThan(s2Lum));
    });
  });
}
