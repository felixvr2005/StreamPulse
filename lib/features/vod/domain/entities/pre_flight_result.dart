import 'package:flutter/foundation.dart';

/// Resultado inmutable de la comprobación previa (pre-flight) de un stream de video.
@immutable
class PreFlightResult {
  final bool isValid;
  final int ttfbMs;
  final String url;
  final int? statusCode;
  final String? contentType;
  final int? contentLength;
  final String? rejectionReason;

  const PreFlightResult({
    required this.isValid,
    required this.ttfbMs,
    required this.url,
    this.statusCode,
    this.contentType,
    this.contentLength,
    this.rejectionReason,
  });

  PreFlightResult copyWith({
    bool? isValid,
    int? ttfbMs,
    String? url,
    int? statusCode,
    String? contentType,
    int? contentLength,
    String? rejectionReason,
  }) {
    return PreFlightResult(
      isValid: isValid ?? this.isValid,
      ttfbMs: ttfbMs ?? this.ttfbMs,
      url: url ?? this.url,
      statusCode: statusCode ?? this.statusCode,
      contentType: contentType ?? this.contentType,
      contentLength: contentLength ?? this.contentLength,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreFlightResult &&
          runtimeType == other.runtimeType &&
          isValid == other.isValid &&
          ttfbMs == other.ttfbMs &&
          url == other.url &&
          statusCode == other.statusCode &&
          contentType == other.contentType &&
          contentLength == other.contentLength &&
          rejectionReason == other.rejectionReason;

  @override
  int get hashCode => Object.hash(
        isValid,
        ttfbMs,
        url,
        statusCode,
        contentType,
        contentLength,
        rejectionReason,
      );
}
