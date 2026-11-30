import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'subtitle_encoding.dart';

/// Configuración de estilo, accesibilidad y sincronización para subtítulos personalizados (ASS y SRT).
///
/// Permite renderizado de alta fidelidad vía libass/libmpv y widgets reactivos de Flutter con soporte para
/// tamaño dinámico, color, grosor de contorno, sombra, caja de fondo opaco/translúcido,
/// codificación de caracteres (sub-codepage) y desfase milimétrico (ms).
class SubtitleStyleConfig {
  final double fontSize;
  final Color textColor;
  final Color borderColor;
  final double borderSize;
  final Color shadowColor;
  final double shadowOffset;
  final bool hasBackgroundBox;
  final bool isBackgroundOpaque;
  final double backgroundOpacity;
  final Color backgroundColor;
  final SubtitleEncoding characterEncoding;
  final double delayMs;
  final bool overrideAssStyles;
  final double verticalPositionPercent;

  const SubtitleStyleConfig({
    this.fontSize = 42.0,
    this.textColor = Colors.white,
    this.borderColor = Colors.black,
    this.borderSize = 3.0,
    this.shadowColor = const Color(0xCC000000),
    this.shadowOffset = 1.5,
    this.hasBackgroundBox = false,
    this.isBackgroundOpaque = false,
    this.backgroundOpacity = 0.75,
    this.backgroundColor = const Color(0xFF000000),
    this.characterEncoding = SubtitleEncoding.auto,
    this.delayMs = 0.0,
    this.overrideAssStyles = false,
    this.verticalPositionPercent = 95.0,
  });

  /// Configuración optimizada para paneles OLED (negros puros #000000, alto contraste y anti-blooming).
  factory SubtitleStyleConfig.oled({
    double fontSize = 44.0,
    Color textColor = const Color(0xFFFFEB3B),
    Color borderColor = Colors.black,
    double borderSize = 3.5,
    Color shadowColor = const Color(0xFF000000),
    double shadowOffset = 2.0,
    bool hasBackgroundBox = true,
    bool isBackgroundOpaque = true,
    double backgroundOpacity = 1.0,
    Color backgroundColor = const Color(0xFF000000),
    SubtitleEncoding characterEncoding = SubtitleEncoding.utf8,
    double delayMs = 0.0,
    bool overrideAssStyles = true,
    double verticalPositionPercent = 92.0,
  }) {
    return SubtitleStyleConfig(
      fontSize: fontSize,
      textColor: textColor,
      borderColor: borderColor,
      borderSize: borderSize,
      shadowColor: shadowColor,
      shadowOffset: shadowOffset,
      hasBackgroundBox: hasBackgroundBox,
      isBackgroundOpaque: isBackgroundOpaque,
      backgroundOpacity: backgroundOpacity,
      backgroundColor: backgroundColor,
      characterEncoding: characterEncoding,
      delayMs: delayMs,
      overrideAssStyles: overrideAssStyles,
      verticalPositionPercent: verticalPositionPercent,
    );
  }

  /// Retardo en segundos fraccionales requerido por libmpv (ej. 150ms -> 0.15s)
  double get delayInSeconds => delayMs / 1000.0;

  /// Representación hexadecimal para MPV y vistas previas
  String get textColorHex => colorToMpvHex(textColor);
  String get borderColorHex => colorToMpvHex(borderColor);
  String get shadowColorHex => colorToMpvHex(shadowColor, includeAlpha: true);

  /// Conversión de Color Flutter a formato hexadecimal compatible con MPV (#RRGGBB o #AARRGGBB)
  static String colorToMpvHex(Color color, {bool includeAlpha = false}) {
    final a = (color.a * 255).round().toRadixString(16).padLeft(2, '0');
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
    if (includeAlpha) {
      return '#$a$r$g$b'.toUpperCase();
    }
    return '#$r$g$b'.toUpperCase();
  }

  /// Diccionario de propiedades nativas para inyección directa en libmpv
  Map<String, String> toMpvProperties() {
    final effectiveAlpha = !hasBackgroundBox
        ? 0.0
        : (isBackgroundOpaque ? 1.0 : backgroundOpacity.clamp(0.0, 1.0));
    final effectiveBack = backgroundColor.withValues(alpha: effectiveAlpha);

    return {
      'sub-visibility': 'yes',
      'sub-ass': 'yes',
      'sub-ass-override': overrideAssStyles ? 'force' : 'scale',
      'sub-font-size': fontSize.round().toString(),
      'sub-color': colorToMpvHex(textColor),
      'sub-border-color': colorToMpvHex(borderColor),
      'sub-border-size': borderSize.toStringAsFixed(1),
      'sub-shadow-offset': shadowOffset.toStringAsFixed(1),
      'sub-shadow-color': colorToMpvHex(shadowColor, includeAlpha: true),
      'sub-codepage': characterEncoding.mpvValue,
      'sub-delay': delayInSeconds.toStringAsFixed(3),
      'sub-pos': verticalPositionPercent.round().toString(),
      'sub-back-color': colorToMpvHex(effectiveBack, includeAlpha: true),
    };
  }

  /// Configuración visual reactiva para el widget de renderizado de subtítulos de Flutter / media_kit_video.
  SubtitleViewConfiguration toSubtitleViewConfiguration({bool visible = true}) {
    final effectiveAlpha = !hasBackgroundBox
        ? 0.0
        : (isBackgroundOpaque ? 1.0 : backgroundOpacity.clamp(0.0, 1.0));
    final effectiveBackground = backgroundColor.withValues(alpha: effectiveAlpha);

    final shadows = <Shadow>[];
    if (borderSize > 0) {
      for (final dx in [-borderSize, 0.0, borderSize]) {
        for (final dy in [-borderSize, 0.0, borderSize]) {
          if (dx != 0 || dy != 0) {
            shadows.add(
              Shadow(
                offset: Offset(dx, dy),
                blurRadius: 1.0,
                color: borderColor,
              ),
            );
          }
        }
      }
    }
    if (shadowOffset > 0) {
      shadows.add(
        Shadow(
          offset: Offset(shadowOffset, shadowOffset),
          blurRadius: 2.0,
          color: shadowColor,
        ),
      );
    }

    final bottomPadding =
        ((100.0 - verticalPositionPercent).clamp(0.0, 50.0) * 4.0) + 24.0;

    return SubtitleViewConfiguration(
      visible: visible,
      style: TextStyle(
        height: 1.4,
        fontSize: fontSize,
        color: textColor,
        backgroundColor:
            effectiveAlpha > 0 ? effectiveBackground : Colors.transparent,
        shadows: shadows.isEmpty ? null : shadows,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
      padding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, bottomPadding),
    );
  }

  /// Genera estilos CSS ::cue para WebViews y reproductores HTML5.
  String toCssCue() {
    final effectiveAlpha = !hasBackgroundBox
        ? 0.0
        : (isBackgroundOpaque ? 1.0 : backgroundOpacity.clamp(0.0, 1.0));
    final bgR = (backgroundColor.r * 255).round();
    final bgG = (backgroundColor.g * 255).round();
    final bgB = (backgroundColor.b * 255).round();
    final bgCss = effectiveAlpha > 0
        ? 'rgba($bgR, $bgG, $bgB, ${effectiveAlpha.toStringAsFixed(2)})'
        : 'transparent';

    final fgHex = textColorHex;
    final shadowHex = shadowColorHex;

    return '::cue { '
        'font-size: ${fontSize.round()}px !important; '
        'color: $fgHex !important; '
        'background-color: $bgCss !important; '
        'text-shadow: ${shadowOffset.toStringAsFixed(1)}px ${shadowOffset.toStringAsFixed(1)}px 2px $shadowHex !important; '
        '}';
  }

  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'textColor': colorToMpvHex(textColor, includeAlpha: true),
      'borderColor': colorToMpvHex(borderColor, includeAlpha: true),
      'borderSize': borderSize,
      'shadowColor': colorToMpvHex(shadowColor, includeAlpha: true),
      'shadowOffset': shadowOffset,
      'hasBackgroundBox': hasBackgroundBox,
      'isBackgroundOpaque': isBackgroundOpaque,
      'backgroundOpacity': backgroundOpacity,
      'backgroundColor': colorToMpvHex(backgroundColor, includeAlpha: true),
      'characterEncoding': characterEncoding.name,
      'delayMs': delayMs,
      'overrideAssStyles': overrideAssStyles,
      'verticalPositionPercent': verticalPositionPercent,
    };
  }

  factory SubtitleStyleConfig.fromJson(Map<String, dynamic> json) {
    return SubtitleStyleConfig(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 42.0,
      textColor: _colorFromHex(json['textColor'] as String?, Colors.white),
      borderColor: _colorFromHex(json['borderColor'] as String?, Colors.black),
      borderSize: (json['borderSize'] as num?)?.toDouble() ?? 3.0,
      shadowColor: _colorFromHex(
        json['shadowColor'] as String?,
        const Color(0xCC000000),
      ),
      shadowOffset: (json['shadowOffset'] as num?)?.toDouble() ?? 1.5,
      hasBackgroundBox: json['hasBackgroundBox'] as bool? ?? false,
      isBackgroundOpaque: json['isBackgroundOpaque'] as bool? ?? false,
      backgroundOpacity:
          (json['backgroundOpacity'] as num?)?.toDouble() ?? 0.75,
      backgroundColor: _colorFromHex(
        json['backgroundColor'] as String?,
        const Color(0xFF000000),
      ),
      characterEncoding: SubtitleEncoding.values.firstWhere(
        (e) => e.name == json['characterEncoding'],
        orElse: () => SubtitleEncoding.auto,
      ),
      delayMs: (json['delayMs'] as num?)?.toDouble() ?? 0.0,
      overrideAssStyles: json['overrideAssStyles'] as bool? ?? false,
      verticalPositionPercent:
          (json['verticalPositionPercent'] as num?)?.toDouble() ?? 95.0,
    );
  }

  static Color _colorFromHex(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    try {
      final clean = hex.replaceAll('#', '');
      if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      } else if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
    } catch (_) {}
    return fallback;
  }

  SubtitleStyleConfig copyWith({
    double? fontSize,
    Color? textColor,
    Color? borderColor,
    double? borderSize,
    Color? shadowColor,
    double? shadowOffset,
    bool? hasBackgroundBox,
    bool? isBackgroundOpaque,
    double? backgroundOpacity,
    Color? backgroundColor,
    SubtitleEncoding? characterEncoding,
    double? delayMs,
    bool? overrideAssStyles,
    double? verticalPositionPercent,
  }) {
    return SubtitleStyleConfig(
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor ?? this.textColor,
      borderColor: borderColor ?? this.borderColor,
      borderSize: borderSize ?? this.borderSize,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      hasBackgroundBox: hasBackgroundBox ?? this.hasBackgroundBox,
      isBackgroundOpaque: isBackgroundOpaque ?? this.isBackgroundOpaque,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      characterEncoding: characterEncoding ?? this.characterEncoding,
      delayMs: delayMs ?? this.delayMs,
      overrideAssStyles: overrideAssStyles ?? this.overrideAssStyles,
      verticalPositionPercent:
          verticalPositionPercent ?? this.verticalPositionPercent,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtitleStyleConfig &&
          runtimeType == other.runtimeType &&
          fontSize == other.fontSize &&
          textColor == other.textColor &&
          borderColor == other.borderColor &&
          borderSize == other.borderSize &&
          shadowColor == other.shadowColor &&
          shadowOffset == other.shadowOffset &&
          hasBackgroundBox == other.hasBackgroundBox &&
          isBackgroundOpaque == other.isBackgroundOpaque &&
          backgroundOpacity == other.backgroundOpacity &&
          backgroundColor == other.backgroundColor &&
          characterEncoding == other.characterEncoding &&
          delayMs == other.delayMs &&
          overrideAssStyles == other.overrideAssStyles &&
          verticalPositionPercent == other.verticalPositionPercent;

  @override
  int get hashCode =>
      fontSize.hashCode ^
      textColor.hashCode ^
      borderColor.hashCode ^
      borderSize.hashCode ^
      shadowColor.hashCode ^
      shadowOffset.hashCode ^
      hasBackgroundBox.hashCode ^
      isBackgroundOpaque.hashCode ^
      backgroundOpacity.hashCode ^
      backgroundColor.hashCode ^
      characterEncoding.hashCode ^
      delayMs.hashCode ^
      overrideAssStyles.hashCode ^
      verticalPositionPercent.hashCode;
}
