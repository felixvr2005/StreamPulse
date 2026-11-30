import 'package:flutter/foundation.dart';

enum HealthStatus {
  healthy,
  degraded,
  offline,
}

@immutable
class ChannelHealthResult {
  final HealthStatus status;
  final Duration latency;
  final int? statusCode;
  final String? errorMessage;
  final String? checkedUrl;

  const ChannelHealthResult({
    required this.status,
    required this.latency,
    this.statusCode,
    this.errorMessage,
    this.checkedUrl,
  });

  bool get isOperational =>
      status == HealthStatus.healthy || status == HealthStatus.degraded;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelHealthResult &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          latency == other.latency &&
          statusCode == other.statusCode &&
          errorMessage == other.errorMessage &&
          checkedUrl == other.checkedUrl;

  @override
  int get hashCode => Object.hash(
        status,
        latency,
        statusCode,
        errorMessage,
        checkedUrl,
      );

  @override
  String toString() =>
      'ChannelHealthResult(status: ${status.name}, latency: ${latency.inMilliseconds}ms, code: $statusCode, error: $errorMessage)';
}
