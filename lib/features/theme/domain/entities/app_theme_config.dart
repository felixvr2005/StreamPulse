import 'package:flutter/foundation.dart';
import 'neon_accent.dart';

/// Configuración de tema inmutable con acentos neón y calibración de superficies oscuras.
@immutable
class AppThemeConfig {
  final NeonAccent neonAccent;
  final double contrastMultiplier;
  final bool reduceMotion;
  final bool oledPureBlack;

  const AppThemeConfig({
    this.neonAccent = NeonAccent.cyan,
    this.contrastMultiplier = 1.0,
    this.reduceMotion = false,
    this.oledPureBlack = true,
  });

  AppThemeConfig copyWith({
    NeonAccent? neonAccent,
    double? contrastMultiplier,
    bool? reduceMotion,
    bool? oledPureBlack,
  }) {
    return AppThemeConfig(
      neonAccent: neonAccent ?? this.neonAccent,
      contrastMultiplier: contrastMultiplier ?? this.contrastMultiplier,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      oledPureBlack: oledPureBlack ?? this.oledPureBlack,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'neonAccent': neonAccent.id,
      'contrastMultiplier': contrastMultiplier,
      'reduceMotion': reduceMotion,
      'oledPureBlack': oledPureBlack,
    };
  }

  factory AppThemeConfig.fromJson(Map<String, dynamic> json) {
    return AppThemeConfig(
      neonAccent: NeonAccent.fromId(json['neonAccent'] as String?),
      contrastMultiplier: (json['contrastMultiplier'] as num?)?.toDouble() ?? 1.0,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
      oledPureBlack: json['oledPureBlack'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppThemeConfig &&
          runtimeType == other.runtimeType &&
          neonAccent == other.neonAccent &&
          contrastMultiplier == other.contrastMultiplier &&
          reduceMotion == other.reduceMotion &&
          oledPureBlack == other.oledPureBlack;

  @override
  int get hashCode =>
      neonAccent.hashCode ^
      contrastMultiplier.hashCode ^
      reduceMotion.hashCode ^
      oledPureBlack.hashCode;

  @override
  String toString() =>
      'AppThemeConfig(accent: ${neonAccent.displayName}, contrast: $contrastMultiplier, reduceMotion: $reduceMotion, oledPureBlack: $oledPureBlack)';
}
