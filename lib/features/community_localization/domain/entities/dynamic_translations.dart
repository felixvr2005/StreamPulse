import 'package:flutter/foundation.dart';

@immutable
class DynamicTranslations {
  final Map<String, String> translations;
  final Map<String, String>? fallbackTranslations;

  const DynamicTranslations({
    required this.translations,
    this.fallbackTranslations,
  });

  String translate(String key, {Map<String, dynamic>? args}) {
    String? raw = translations[key];
    if (raw == null || raw.isEmpty) {
      raw = fallbackTranslations?[key];
    }
    raw ??= key;

    if (args == null || args.isEmpty) {
      return raw;
    }

    var result = raw;
    args.forEach((k, v) {
      result = result.replaceAll('{$k}', v.toString());
    });
    return result;
  }

  DynamicTranslations copyWith({
    Map<String, String>? translations,
    Map<String, String>? fallbackTranslations,
  }) {
    return DynamicTranslations(
      translations: translations ?? this.translations,
      fallbackTranslations: fallbackTranslations ?? this.fallbackTranslations,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DynamicTranslations &&
          mapEquals(translations, other.translations) &&
          mapEquals(fallbackTranslations, other.fallbackTranslations);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(translations.keys),
        Object.hashAll(translations.values),
        fallbackTranslations != null ? Object.hashAll(fallbackTranslations!.keys) : 0,
      );
}
