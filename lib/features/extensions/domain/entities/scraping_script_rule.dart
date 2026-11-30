import 'package:flutter/foundation.dart';
import 'scraping_rule_type.dart';

/// Regla declarativa de extracción para scripts de complementos
@immutable
class ScrapingScriptRule {
  final String name;
  final ScrapingRuleType type;
  final String? selector;
  final String? regexPattern;
  final String? attribute;
  final String? defaultValue;
  final List<String> flags;

  const ScrapingScriptRule({
    required this.name,
    required this.type,
    this.selector,
    this.regexPattern,
    this.attribute,
    this.defaultValue,
    this.flags = const [],
  });

  ScrapingScriptRule copyWith({
    String? name,
    ScrapingRuleType? type,
    String? selector,
    String? regexPattern,
    String? attribute,
    String? defaultValue,
    List<String>? flags,
  }) {
    return ScrapingScriptRule(
      name: name ?? this.name,
      type: type ?? this.type,
      selector: selector ?? this.selector,
      regexPattern: regexPattern ?? this.regexPattern,
      attribute: attribute ?? this.attribute,
      defaultValue: defaultValue ?? this.defaultValue,
      flags: flags ?? this.flags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.name,
      if (selector != null) 'selector': selector,
      if (regexPattern != null) 'regexPattern': regexPattern,
      if (attribute != null) 'attribute': attribute,
      if (defaultValue != null) 'defaultValue': defaultValue,
      'flags': flags,
    };
  }

  factory ScrapingScriptRule.fromJson(Map<String, dynamic> json) {
    return ScrapingScriptRule(
      name: json['name'] as String,
      type: ScrapingRuleType.values.byName(json['type'] as String),
      selector: json['selector'] as String?,
      regexPattern: json['regexPattern'] as String?,
      attribute: json['attribute'] as String?,
      defaultValue: json['defaultValue'] as String?,
      flags: (json['flags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScrapingScriptRule &&
        other.name == name &&
        other.type == type &&
        other.selector == selector &&
        other.regexPattern == regexPattern &&
        other.attribute == attribute &&
        other.defaultValue == defaultValue &&
        listEquals(other.flags, flags);
  }

  @override
  int get hashCode => Object.hash(
        name,
        type,
        selector,
        regexPattern,
        attribute,
        defaultValue,
        Object.hashAll(flags),
      );

  @override
  String toString() =>
      'ScrapingScriptRule(name: $name, type: ${type.name}, selector: $selector, attr: $attribute)';
}
