import 'package:flutter/material.dart';

/// Centralized navigation guard that makes it impossible to push two overlapping
/// video players (`VodPlayerScreen` or `VideoPlayerScreen`) on double taps or
/// concurrent asynchronous IMDb/stream resolutions.
class PlayerLaunchCoordinator {
  PlayerLaunchCoordinator._();

  static final PlayerLaunchCoordinator instance = PlayerLaunchCoordinator._();

  bool _isLaunching = false;
  DateTime? _lastPushAt;

  bool get isLaunching => _isLaunching;

  /// Executes [resolveRoute] exclusively under the single-player navigation lock,
  /// then pushes the returned route onto [navigator] if mounted.
  /// Impossible to spawn two players during async IMDb/stream resolution.
  Future<T?> resolveAndPushPlayer<T>(
    NavigatorState navigator,
    Future<Route<T>?> Function() resolveRoute, {
    Duration cooldown = const Duration(milliseconds: 800),
  }) async {
    final now = DateTime.now();
    if (_isLaunching) return null;
    if (_lastPushAt != null && now.difference(_lastPushAt!) < cooldown) {
      return null;
    }

    _isLaunching = true;
    _lastPushAt = now;
    try {
      final route = await resolveRoute();
      if (route == null || !navigator.mounted) return null;
      return await navigator.push<T>(route);
    } finally {
      _isLaunching = false;
      _lastPushAt = DateTime.now();
    }
  }

  /// Pushes a player route exclusively and waits until the route finishes before unlocking
  /// short debounce. Prevents stacked player screens.
  Future<T?> pushPlayerRoute<T>(
    NavigatorState navigator,
    Route<T> route,
  ) async {
    if (_isLaunching) return null;
    final now = DateTime.now();
    if (_lastPushAt != null && now.difference(_lastPushAt!) < const Duration(milliseconds: 800)) {
      return null;
    }
    _isLaunching = true;
    _lastPushAt = now;
    try {
      return await navigator.push<T>(route);
    } finally {
      _isLaunching = false;
      _lastPushAt = DateTime.now();
    }
  }

  void resetForTest() {
    _isLaunching = false;
    _lastPushAt = null;
  }
}
