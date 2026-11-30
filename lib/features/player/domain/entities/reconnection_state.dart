import 'package:flutter/foundation.dart';

/// Estados posibles del ciclo de vida de reconexión del reproductor.
enum ReconnectionStatus {
  idle,
  stalled,
  reconnecting,
  recovered,
  exhausted,
}

/// Entidad inmutable que encapsula el estado de salud y reconexión del stream.
@immutable
class ReconnectionState {
  final ReconnectionStatus status;
  final int attempt;
  final Duration backoffDuration;
  final DateTime? lastProgressTime;
  final String? statusMessage;

  const ReconnectionState({
    this.status = ReconnectionStatus.idle,
    this.attempt = 0,
    this.backoffDuration = Duration.zero,
    this.lastProgressTime,
    this.statusMessage,
  });

  bool get isReconnecting => status == ReconnectionStatus.reconnecting;
  bool get isStalled => status == ReconnectionStatus.stalled;
  bool get isExhausted => status == ReconnectionStatus.exhausted;
  bool get isHealthy => status == ReconnectionStatus.idle || status == ReconnectionStatus.recovered;

  ReconnectionState copyWith({
    ReconnectionStatus? status,
    int? attempt,
    Duration? backoffDuration,
    DateTime? lastProgressTime,
    String? statusMessage,
    bool clearMessage = false,
  }) {
    return ReconnectionState(
      status: status ?? this.status,
      attempt: attempt ?? this.attempt,
      backoffDuration: backoffDuration ?? this.backoffDuration,
      lastProgressTime: lastProgressTime ?? this.lastProgressTime,
      statusMessage: clearMessage ? null : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReconnectionState &&
        other.status == status &&
        other.attempt == attempt &&
        other.backoffDuration == backoffDuration &&
        other.lastProgressTime == lastProgressTime &&
        other.statusMessage == statusMessage;
  }

  @override
  int get hashCode => Object.hash(
        status,
        attempt,
        backoffDuration,
        lastProgressTime,
        statusMessage,
      );

  @override
  String toString() =>
      'ReconnectionState(status: $status, attempt: $attempt, backoff: ${backoffDuration.inMilliseconds}ms)';
}
