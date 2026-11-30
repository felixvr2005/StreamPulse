import 'package:flutter/material.dart';

/// Paleta de colores ultra-dark y micro-borders inspirada en Linear y Revolut Dark Mode.
class AppColors {
  const AppColors._();

  // Superficies Oscuras Calibradas (Linear & Revolut Dark)
  static const Color background = Color(0xFF08090C); // Obsidian void
  static const Color surface1 = Color(0xFF0F1116); // Recessed sections
  static const Color surface2 = Color(0xFF161922); // Cards y contenedores
  static const Color surface3 = Color(0xFF1D2230); // Overlays, dock y modales flotantes
  static const Color surfaceGlass = Color(0xB81D2230); // 72% de opacidad para Glassmorphism

  // Negro Puro Absoluto para Pantallas OLED (#000000) & Micro-Elevaciones
  static const Color oledBlack = Color(0xFF000000); // 0 nits, subpíxeles 100% apagados
  static const Color surfaceOled1 = Color(0xFF0A0A0A);
  static const Color surfaceOled2 = Color(0xFF121212);
  static const Color surfaceOled3 = Color(0xFF181818);
  static const Color surfaceOledGlass = Color(0xB8181818);

  // Resolutores Dinámicos según Modo OLED
  static Color resolveBackground({required bool oledPureBlack}) =>
      oledPureBlack ? oledBlack : background;

  static Color resolveSurface1({required bool oledPureBlack}) =>
      oledPureBlack ? surfaceOled1 : surface1;

  static Color resolveSurface2({required bool oledPureBlack}) =>
      oledPureBlack ? surfaceOled2 : surface2;

  static Color resolveSurface3({required bool oledPureBlack}) =>
      oledPureBlack ? surfaceOled3 : surface3;

  static Color resolveSurfaceGlass({required bool oledPureBlack}) =>
      oledPureBlack ? surfaceOledGlass : surfaceGlass;

  // Micro-Borders de 1px con transparencias ópticas
  static const Color borderSubtle = Color(0x14FFFFFF); // 8% alpha
  static const Color borderHover = Color(0x24FFFFFF); // 14% alpha
  static const Color borderFocus = Color(0x40FFFFFF); // 25% alpha

  // Tipografía High-Contrast (WCAG AAA)
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFF94A3B8); // Slate-400
  static const Color textTertiary = Color(0xFF64748B); // Slate-500

  // Acentos Neón Estáticos de Referencia (Arc Browser)
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonMint = Color(0xFF00FFA3);
  static const Color neonPurple = Color(0xFFB026FF);
  static const Color neonRacingYellow = Color(0xFFFFE600);
}
