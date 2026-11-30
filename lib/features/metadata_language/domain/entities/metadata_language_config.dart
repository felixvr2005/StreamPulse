import 'package:flutter/foundation.dart';
import 'metadata_language.dart';

/// Configuración inmutable del motor de internacionalización de metadatos.
@immutable
class MetadataLanguageConfig {
  final MetadataLanguage activeLanguage;
  final MetadataLanguage fallbackLanguage;
  final bool preferOriginalTitle;

  const MetadataLanguageConfig({
    this.activeLanguage = MetadataLanguage.spanishSpain,
    this.fallbackLanguage = MetadataLanguage.englishUs,
    this.preferOriginalTitle = false,
  });

  MetadataLanguageConfig copyWith({
    MetadataLanguage? activeLanguage,
    MetadataLanguage? fallbackLanguage,
    bool? preferOriginalTitle,
  }) {
    return MetadataLanguageConfig(
      activeLanguage: activeLanguage ?? this.activeLanguage,
      fallbackLanguage: fallbackLanguage ?? this.fallbackLanguage,
      preferOriginalTitle: preferOriginalTitle ?? this.preferOriginalTitle,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activeLanguage': activeLanguage.code,
      'fallbackLanguage': fallbackLanguage.code,
      'preferOriginalTitle': preferOriginalTitle,
    };
  }

  factory MetadataLanguageConfig.fromJson(Map<String, dynamic> json) {
    return MetadataLanguageConfig(
      activeLanguage: MetadataLanguage.fromCode(json['activeLanguage'] as String?),
      fallbackLanguage: MetadataLanguage.fromCode(
        json['fallbackLanguage'] as String? ?? 'en-US',
      ),
      preferOriginalTitle: json['preferOriginalTitle'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetadataLanguageConfig &&
          runtimeType == other.runtimeType &&
          activeLanguage == other.activeLanguage &&
          fallbackLanguage == other.fallbackLanguage &&
          preferOriginalTitle == other.preferOriginalTitle;

  @override
  int get hashCode =>
      activeLanguage.hashCode ^
      fallbackLanguage.hashCode ^
      preferOriginalTitle.hashCode;

  @override
  String toString() =>
      'MetadataLanguageConfig(active: ${activeLanguage.code}, preferOriginal: $preferOriginalTitle)';
}
