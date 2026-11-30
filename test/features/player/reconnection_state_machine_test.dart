import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/reconnection_state.dart';
import 'package:iptv_stream_app/features/player/domain/services/player_reconnection_state_machine.dart';

void main() {
  group('PlayerReconnectionStateMachine Unit Tests', () {
    late PlayerReconnectionStateMachine fsm;

    setUp(() {
      fsm = PlayerReconnectionStateMachine(
        freezeThreshold: const Duration(seconds: 4),
        maxRetries: 5,
        baseBackoff: const Duration(milliseconds: 1000),
        backoffMultiplier: 2.0,
        maxBackoff: const Duration(seconds: 16),
      );
    });

    test('initial state is idle with zero attempts and zero backoff', () {
      expect(fsm.status, equals(ReconnectionStatus.idle));
      expect(fsm.attempt, equals(0));
      expect(fsm.state.backoffDuration, equals(Duration.zero));
      expect(fsm.state.isHealthy, isTrue);
      expect(fsm.state.isReconnecting, isFalse);
    });

    test('calculateBackoff produces exact exponential progression capped at maxBackoff', () {
      expect(fsm.calculateBackoff(0), equals(Duration.zero));
      expect(fsm.calculateBackoff(1), equals(const Duration(milliseconds: 1000)));
      expect(fsm.calculateBackoff(2), equals(const Duration(milliseconds: 2000)));
      expect(fsm.calculateBackoff(3), equals(const Duration(milliseconds: 4000)));
      expect(fsm.calculateBackoff(4), equals(const Duration(milliseconds: 8000)));
      expect(fsm.calculateBackoff(5), equals(const Duration(milliseconds: 16000)));
      // Attempt 6 should clamp at maxBackoff (16s)
      expect(fsm.calculateBackoff(6), equals(const Duration(milliseconds: 16000)));
    });

    test('onPositionAdvanced updates last progress timestamp and sets idle state', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 1), currentTime: t0);

      expect(fsm.state.lastProgressTime, equals(t0));
      expect(fsm.status, equals(ReconnectionStatus.idle));
      expect(fsm.lastPosition, equals(const Duration(seconds: 1)));
    });

    test('isFrozen does not trigger before 4 seconds', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 5), currentTime: t0);

      // Check after 3.9 seconds
      final t1 = t0.add(const Duration(milliseconds: 3900));
      expect(fsm.isFrozen(currentTime: t1, isPlaying: true), isFalse);
    });

    test('isFrozen triggers when stalled for 4 or more seconds while playing', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 5), currentTime: t0);

      // Check at exactly 4.0 seconds
      final t2 = t0.add(const Duration(seconds: 4));
      expect(fsm.isFrozen(currentTime: t2, isPlaying: true), isTrue);

      // Check after 6 seconds
      final t3 = t0.add(const Duration(seconds: 6));
      expect(fsm.isFrozen(currentTime: t3, isPlaying: true), isTrue);
    });

    test('isFrozen is suppressed when video is paused or not playing', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 5), currentTime: t0);
      final t1 = t0.add(const Duration(seconds: 10));

      expect(fsm.isFrozen(currentTime: t1, isPlaying: false), isFalse);
      expect(fsm.isFrozen(currentTime: t1, isPlaying: true, isPaused: true), isFalse);
    });

    test('checkFreezeAndTransition enters silent reconnecting state upon freeze', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 5), currentTime: t0);

      final tFreeze = t0.add(const Duration(seconds: 5));
      final updated = fsm.checkFreezeAndTransition(currentTime: tFreeze, isPlaying: true);

      expect(updated.status, equals(ReconnectionStatus.reconnecting));
      expect(updated.attempt, equals(1));
      expect(updated.backoffDuration, equals(const Duration(milliseconds: 1000)));
      expect(updated.isReconnecting, isTrue);
      expect(updated.statusMessage, contains('Intento 1/5'));
    });

    test('exponential reconnection sequence increments attempts and backs off', () {
      // Trigger attempt 1
      fsm.triggerSilentReconnection();
      expect(fsm.status, equals(ReconnectionStatus.reconnecting));
      expect(fsm.attempt, equals(1));
      expect(fsm.state.backoffDuration, equals(const Duration(milliseconds: 1000)));

      // Trigger attempt 2
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(2));
      expect(fsm.state.backoffDuration, equals(const Duration(milliseconds: 2000)));

      // Trigger attempt 3
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(3));
      expect(fsm.state.backoffDuration, equals(const Duration(milliseconds: 4000)));

      // Trigger attempt 4
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(4));
      expect(fsm.state.backoffDuration, equals(const Duration(milliseconds: 8000)));

      // Trigger attempt 5
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(5));
      expect(fsm.state.backoffDuration, equals(const Duration(milliseconds: 16000)));

      // Attempt 6 should transition to exhausted
      fsm.triggerSilentReconnection();
      expect(fsm.status, equals(ReconnectionStatus.exhausted));
      expect(fsm.state.isExhausted, isTrue);
      expect(fsm.state.statusMessage, contains('Límite de reconexiones alcanzado'));
    });

    test('position advancement while reconnecting recovers playback and resets attempts', () {
      fsm.triggerSilentReconnection();
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(2));
      expect(fsm.status, equals(ReconnectionStatus.reconnecting));

      // New frames arrive!
      final tRecovery = DateTime(2026, 11, 22, 10, 0, 15);
      final recovered = fsm.onPositionAdvanced(const Duration(seconds: 12), currentTime: tRecovery);

      expect(recovered.status, equals(ReconnectionStatus.recovered));
      expect(recovered.attempt, equals(0));
      expect(recovered.backoffDuration, equals(Duration.zero));
      expect(recovered.isHealthy, isTrue);
      expect(recovered.statusMessage, contains('reanudada con éxito'));

      // Next position advancement settles back to idle
      final idleState = fsm.onPositionAdvanced(const Duration(seconds: 13));
      expect(idleState.status, equals(ReconnectionStatus.idle));
      expect(idleState.statusMessage, isNull);
    });

    test('reset clears all progress and resets to clean idle state', () {
      fsm.triggerSilentReconnection();
      expect(fsm.attempt, equals(1));

      fsm.reset();
      expect(fsm.status, equals(ReconnectionStatus.idle));
      expect(fsm.attempt, equals(0));
      expect(fsm.lastPosition, equals(Duration.zero));
    });

    test('checkFreezeAndTransition progresses through retries when frozen continuously', () {
      final t0 = DateTime(2026, 11, 22, 10, 0, 0);
      fsm.onPositionAdvanced(const Duration(seconds: 5), currentTime: t0);

      // t = 4s: triggers attempt 1 (freezeThreshold = 4s, backoff = 1s)
      final t1 = t0.add(const Duration(seconds: 4));
      final a1 = fsm.checkFreezeAndTransition(currentTime: t1, isPlaying: true);
      expect(a1.status, equals(ReconnectionStatus.reconnecting));
      expect(a1.attempt, equals(1));

      // t = 9s: 5s after t1 (4s freezeThreshold + 1s backoff) -> triggers attempt 2
      final t2 = t1.add(const Duration(seconds: 5));
      final a2 = fsm.checkFreezeAndTransition(currentTime: t2, isPlaying: true);
      expect(a2.attempt, equals(2));

      // t = 15s: 6s after t2 (4s freezeThreshold + 2s backoff) -> triggers attempt 3
      final t3 = t2.add(const Duration(seconds: 6));
      final a3 = fsm.checkFreezeAndTransition(currentTime: t3, isPlaying: true);
      expect(a3.attempt, equals(3));
    });
  });
}
