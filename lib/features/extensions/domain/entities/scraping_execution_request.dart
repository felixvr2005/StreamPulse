import 'package:flutter/foundation.dart';
import 'scraping_script_rule.dart';

/// Petición de ejecución para el sandbox de scraping particionado
@immutable
class ScrapingExecutionRequest {
  static const Duration defaultTimeout = Duration(seconds: 5);
  static const Duration maxTimeout = Duration(seconds: 10);
  static const int defaultMaxMemoryBytes = 2 * 1024 * 1024; // 2MB

  final String targetUrl;
  final List<ScrapingScriptRule> rules;
  final String? customHtmlPayload;
  final Duration timeout;
  final int maxMemoryBytes;

  ScrapingExecutionRequest({
    required this.targetUrl,
    this.rules = const [],
    this.customHtmlPayload,
    Duration timeout = defaultTimeout,
    this.maxMemoryBytes = defaultMaxMemoryBytes,
  }) : timeout = _clampTimeout(timeout);

  static Duration _clampTimeout(Duration d) {
    if (d > maxTimeout) {
      return maxTimeout;
    }
    if (d <= Duration.zero) {
      return defaultTimeout;
    }
    return d;
  }

  ScrapingExecutionRequest copyWith({
    String? targetUrl,
    List<ScrapingScriptRule>? rules,
    String? customHtmlPayload,
    Duration? timeout,
    int? maxMemoryBytes,
  }) {
    return ScrapingExecutionRequest(
      targetUrl: targetUrl ?? this.targetUrl,
      rules: rules ?? this.rules,
      customHtmlPayload: customHtmlPayload ?? this.customHtmlPayload,
      timeout: timeout ?? this.timeout,
      maxMemoryBytes: maxMemoryBytes ?? this.maxMemoryBytes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'targetUrl': targetUrl,
      'rules': rules.map((r) => r.toJson()).toList(),
      if (customHtmlPayload != null) 'customHtmlPayload': customHtmlPayload,
      'timeoutMs': timeout.inMilliseconds,
      'maxMemoryBytes': maxMemoryBytes,
    };
  }

  factory ScrapingExecutionRequest.fromJson(Map<String, dynamic> json) {
    return ScrapingExecutionRequest(
      targetUrl: json['targetUrl'] as String,
      rules: (json['rules'] as List<dynamic>?)
              ?.map((r) => ScrapingScriptRule.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
      customHtmlPayload: json['customHtmlPayload'] as String?,
      timeout: Duration(milliseconds: json['timeoutMs'] as int? ?? 5000),
      maxMemoryBytes: json['maxMemoryBytes'] as int? ?? defaultMaxMemoryBytes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScrapingExecutionRequest &&
        other.targetUrl == targetUrl &&
        listEquals(other.rules, rules) &&
        other.customHtmlPayload == customHtmlPayload &&
        other.timeout == timeout &&
        other.maxMemoryBytes == maxMemoryBytes;
  }

  @override
  int get hashCode => Object.hash(
        targetUrl,
        Object.hashAll(rules),
        customHtmlPayload,
        timeout,
        maxMemoryBytes,
      );

  @override
  String toString() =>
      'ScrapingExecutionRequest(url: $targetUrl, rules: ${rules.length}, timeout: ${timeout.inSeconds}s)';
}
