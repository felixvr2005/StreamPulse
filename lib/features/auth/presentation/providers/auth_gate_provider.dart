import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_lockout_storage.dart';
import '../../domain/services/app_auth_service.dart';

@immutable
class AuthGateState {
  final bool isAuthenticated;
  final int failedAttempts;
  final DateTime? lockedUntil;
  final String? errorKey;

  const AuthGateState({
    this.isAuthenticated = false,
    this.failedAttempts = 0,
    this.lockedUntil,
    this.errorKey,
  });

  bool get isLocked =>
      lockedUntil != null && DateTime.now().isBefore(lockedUntil!);

  int get remainingLockSeconds {
    if (lockedUntil == null) return 0;
    final diff = lockedUntil!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff + 1 : 0;
  }

  AuthGateState copyWith({
    bool? isAuthenticated,
    int? failedAttempts,
    DateTime? lockedUntil,
    bool clearLock = false,
    String? errorKey,
    bool clearError = false,
  }) {
    return AuthGateState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: clearLock ? null : (lockedUntil ?? this.lockedUntil),
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

class AuthGateNotifier extends Notifier<AuthGateState> {
  final AppAuthService _authService;
  Timer? _cooldownTimer;

  AuthGateNotifier({AppAuthService? authService})
      : _authService = authService ?? const AppAuthService();

  @override
  AuthGateState build() {
    ref.onDispose(() {
      _cooldownTimer?.cancel();
    });
    final saved = AuthLockoutStorage.load();
    final isStillLocked =
        saved.lockedUntil != null && DateTime.now().isBefore(saved.lockedUntil!);
    if (isStillLocked) {
      Future.microtask(_startLockoutTicker);
      return AuthGateState(
        failedAttempts: saved.failedAttempts,
        lockedUntil: saved.lockedUntil,
        errorKey: 'auth.locked',
      );
    }
    return AuthGateState(failedAttempts: saved.failedAttempts);
  }

  bool submitPassword(String input) {
    if (state.isLocked) {
      state = state.copyWith(errorKey: 'auth.locked');
      return false;
    }

    if (_authService.verifyPassword(input)) {
      _cooldownTimer?.cancel();
      AuthLockoutStorage.clear();
      state = const AuthGateState(isAuthenticated: true);
      return true;
    }

    final nextFailures = state.failedAttempts + 1;
    final lockoutDuration =
        AppAuthService.lockoutDurationForFailures(nextFailures);

    if (lockoutDuration > Duration.zero) {
      final until = DateTime.now().add(lockoutDuration);
      AuthLockoutStorage.save(nextFailures, until);
      state = state.copyWith(
        failedAttempts: nextFailures,
        lockedUntil: until,
        errorKey: 'auth.locked',
      );
      _startLockoutTicker();
    } else {
      AuthLockoutStorage.save(nextFailures, null);
      state = state.copyWith(
        failedAttempts: nextFailures,
        clearLock: true,
        errorKey: 'auth.invalid_password',
      );
    }
    return false;
  }

  void _startLockoutTicker() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!state.isLocked) {
        timer.cancel();
        AuthLockoutStorage.clear();
        state = state.copyWith(
          failedAttempts: 0,
          clearLock: true,
          clearError: true,
        );
      } else {
        // Trigger UI countdown refresh
        state = state.copyWith();
      }
    });
  }

  void logout() {
    _cooldownTimer?.cancel();
    state = const AuthGateState();
  }
}

final authGateProvider = NotifierProvider<AuthGateNotifier, AuthGateState>(
  AuthGateNotifier.new,
);
