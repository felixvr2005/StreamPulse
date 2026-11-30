import 'package:flutter/foundation.dart';

/// Nivel de densidad visual y espaciado de la interfaz.
enum UiDensity {
  compact('Compacto', 0.8),
  comfortable('Cómodo', 1.0),
  spacious('Espacioso', 1.25);

  final String displayName;
  final double scaleFactor;

  const UiDensity(this.displayName, this.scaleFactor);

  static UiDensity fromName(String? name) {
    if (name == null || name.trim().isEmpty) return UiDensity.comfortable;
    final normalized = name.trim().toLowerCase();
    for (final val in UiDensity.values) {
      if (val.name.toLowerCase() == normalized) return val;
    }
    return UiDensity.comfortable;
  }
}

/// Entidad inmutable que encapsula las opciones globales de personalización de StreamPulse.
@immutable
class AppPersonalizationConfig {
  final UiDensity density;
  final double cardBorderRadius;
  final bool enableGradients;
  final bool showLiveBadges;
  final bool enablePosterGlow;
  final bool enableHapticFeedback;
  final int maxSearchResults;
  final bool compactDrawer;

  const AppPersonalizationConfig({
    this.density = UiDensity.comfortable,
    this.cardBorderRadius = 12.0,
    this.enableGradients = true,
    this.showLiveBadges = true,
    this.enablePosterGlow = true,
    this.enableHapticFeedback = true,
    this.maxSearchResults = 50,
    this.compactDrawer = false,
  });

  AppPersonalizationConfig copyWith({
    UiDensity? density,
    double? cardBorderRadius,
    bool? enableGradients,
    bool? showLiveBadges,
    bool? enablePosterGlow,
    bool? enableHapticFeedback,
    int? maxSearchResults,
    bool? compactDrawer,
  }) {
    return AppPersonalizationConfig(
      density: density ?? this.density,
      cardBorderRadius: cardBorderRadius ?? this.cardBorderRadius,
      enableGradients: enableGradients ?? this.enableGradients,
      showLiveBadges: showLiveBadges ?? this.showLiveBadges,
      enablePosterGlow: enablePosterGlow ?? this.enablePosterGlow,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      maxSearchResults: maxSearchResults ?? this.maxSearchResults,
      compactDrawer: compactDrawer ?? this.compactDrawer,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'density': density.name,
      'cardBorderRadius': cardBorderRadius,
      'enableGradients': enableGradients,
      'showLiveBadges': showLiveBadges,
      'enablePosterGlow': enablePosterGlow,
      'enableHapticFeedback': enableHapticFeedback,
      'maxSearchResults': maxSearchResults,
      'compactDrawer': compactDrawer,
    };
  }

  factory AppPersonalizationConfig.fromJson(Map<String, dynamic> json) {
    final rawDensity = json['density'];
    final density = rawDensity is String
        ? UiDensity.fromName(rawDensity)
        : UiDensity.comfortable;

    final rawBorderRadius = json['cardBorderRadius'];
    final cardBorderRadius = (rawBorderRadius is num)
        ? rawBorderRadius.toDouble()
        : 12.0;

    final enableGradients = json['enableGradients'] is bool
        ? json['enableGradients'] as bool
        : true;

    final showLiveBadges = json['showLiveBadges'] is bool
        ? json['showLiveBadges'] as bool
        : true;

    final enablePosterGlow = json['enablePosterGlow'] is bool
        ? json['enablePosterGlow'] as bool
        : true;

    final enableHapticFeedback = json['enableHapticFeedback'] is bool
        ? json['enableHapticFeedback'] as bool
        : true;

    final rawMaxResults = json['maxSearchResults'];
    final maxSearchResults = (rawMaxResults is int)
        ? rawMaxResults
        : (rawMaxResults is num ? rawMaxResults.toInt() : 50);

    final compactDrawer = json['compactDrawer'] is bool
        ? json['compactDrawer'] as bool
        : false;

    return AppPersonalizationConfig(
      density: density,
      cardBorderRadius: cardBorderRadius,
      enableGradients: enableGradients,
      showLiveBadges: showLiveBadges,
      enablePosterGlow: enablePosterGlow,
      enableHapticFeedback: enableHapticFeedback,
      maxSearchResults: maxSearchResults,
      compactDrawer: compactDrawer,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppPersonalizationConfig &&
          runtimeType == other.runtimeType &&
          density == other.density &&
          cardBorderRadius == other.cardBorderRadius &&
          enableGradients == other.enableGradients &&
          showLiveBadges == other.showLiveBadges &&
          enablePosterGlow == other.enablePosterGlow &&
          enableHapticFeedback == other.enableHapticFeedback &&
          maxSearchResults == other.maxSearchResults &&
          compactDrawer == other.compactDrawer;

  @override
  int get hashCode => Object.hash(
        density,
        cardBorderRadius,
        enableGradients,
        showLiveBadges,
        enablePosterGlow,
        enableHapticFeedback,
        maxSearchResults,
        compactDrawer,
      );
}
