import 'package:flutter/material.dart';

/// Preset de colores de acento vibrantes para los controles del reproductor.
class PlayerAccentColor {
  final String name;
  final Color color;

  const PlayerAccentColor(this.name, this.color);

  static const List<PlayerAccentColor> presets = [
    PlayerAccentColor('Verde Neón', Color(0xFF00E676)),
    PlayerAccentColor('Ámbar Dorado', Color(0xFFFFB300)),
    PlayerAccentColor('Cian Eléctrico', Color(0xFF00E5FF)),
    PlayerAccentColor('Rojo Stream', Color(0xFFE50914)),
    PlayerAccentColor('Púrpura Cyber', Color(0xFF8C52FF)),
    PlayerAccentColor('Azul Glaciar', Color(0xFF2979FF)),
  ];
}

/// Configuración inmutable de personalización estética y táctil del reproductor.
@immutable
class PlayerCustomizationConfig {
  final int accentColorValue;
  final double controlsBackgroundOpacity;
  final double buttonSizeScale;
  final bool enableDoubleTapSeek;
  final int doubleTapSeekSeconds;

  const PlayerCustomizationConfig({
    this.accentColorValue = 0xFF00E676,
    this.controlsBackgroundOpacity = 0.75,
    this.buttonSizeScale = 1.0,
    this.enableDoubleTapSeek = true,
    this.doubleTapSeekSeconds = 10,
  });

  Color get accentColor => Color(accentColorValue);

  PlayerCustomizationConfig copyWith({
    int? accentColorValue,
    double? controlsBackgroundOpacity,
    double? buttonSizeScale,
    bool? enableDoubleTapSeek,
    int? doubleTapSeekSeconds,
  }) {
    return PlayerCustomizationConfig(
      accentColorValue: accentColorValue ?? this.accentColorValue,
      controlsBackgroundOpacity:
          controlsBackgroundOpacity ?? this.controlsBackgroundOpacity,
      buttonSizeScale: buttonSizeScale ?? this.buttonSizeScale,
      enableDoubleTapSeek: enableDoubleTapSeek ?? this.enableDoubleTapSeek,
      doubleTapSeekSeconds: doubleTapSeekSeconds ?? this.doubleTapSeekSeconds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accentColorValue': accentColorValue,
      'controlsBackgroundOpacity': controlsBackgroundOpacity,
      'buttonSizeScale': buttonSizeScale,
      'enableDoubleTapSeek': enableDoubleTapSeek,
      'doubleTapSeekSeconds': doubleTapSeekSeconds,
    };
  }

  factory PlayerCustomizationConfig.fromJson(Map<String, dynamic> json) {
    return PlayerCustomizationConfig(
      accentColorValue: json['accentColorValue'] as int? ?? 0xFF00E676,
      controlsBackgroundOpacity:
          (json['controlsBackgroundOpacity'] as num?)?.toDouble() ?? 0.75,
      buttonSizeScale:
          (json['buttonSizeScale'] as num?)?.toDouble() ?? 1.0,
      enableDoubleTapSeek: json['enableDoubleTapSeek'] as bool? ?? true,
      doubleTapSeekSeconds: json['doubleTapSeekSeconds'] as int? ?? 10,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerCustomizationConfig &&
          runtimeType == other.runtimeType &&
          accentColorValue == other.accentColorValue &&
          controlsBackgroundOpacity == other.controlsBackgroundOpacity &&
          buttonSizeScale == other.buttonSizeScale &&
          enableDoubleTapSeek == other.enableDoubleTapSeek &&
          doubleTapSeekSeconds == other.doubleTapSeekSeconds;

  @override
  int get hashCode =>
      accentColorValue.hashCode ^
      controlsBackgroundOpacity.hashCode ^
      buttonSizeScale.hashCode ^
      enableDoubleTapSeek.hashCode ^
      doubleTapSeekSeconds.hashCode;
}
