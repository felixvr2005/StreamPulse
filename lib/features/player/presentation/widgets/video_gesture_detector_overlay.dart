import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import 'player_screen_lock_pill.dart';

enum ActiveGestureType { none, brightness, volume, seek }

/// Capa de detección de gestos táctiles directos en pantalla (Prompt 70).
///
/// Soporta:
/// - Deslizar verticalmente en la mitad izquierda: Brillo (0-100%).
/// - Deslizar verticalmente en la mitad derecha: Volumen con Boost (0-150%).
/// - Doble toque izquierda/derecha: Salto ±10s con feedback háptico y HUD lateral.
/// - Bloqueo de pantalla: oculta controles y suprime gestos mostrando la píldora.
/// - Toque simple: Alternar controles HUD.
class VideoGestureDetectorOverlay extends StatefulWidget {
  final double initialBrightness;
  final double initialVolume;
  final Duration currentPosition;
  final Duration totalDuration;
  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<Duration> onSeek;
  final ValueChanged<Duration>? onSeekRelative;
  final VoidCallback onTap;
  final bool isLocked;
  final VoidCallback? onToggleLock;
  final bool enableDoubleTapSeek;
  final int doubleTapSeekSeconds;

  const VideoGestureDetectorOverlay({
    super.key,
    required this.initialBrightness,
    required this.initialVolume,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    required this.onBrightnessChanged,
    required this.onVolumeChanged,
    required this.onSeek,
    this.onSeekRelative,
    required this.onTap,
    this.isLocked = false,
    this.onToggleLock,
    this.enableDoubleTapSeek = true,
    this.doubleTapSeekSeconds = 10,
  });

  @override
  State<VideoGestureDetectorOverlay> createState() =>
      _VideoGestureDetectorOverlayState();
}

class _VideoGestureDetectorOverlayState
    extends State<VideoGestureDetectorOverlay> {
  ActiveGestureType _activeGesture = ActiveGestureType.none;
  double _currentBrightness = 0.5;
  double _currentVolume = 1.0;
  Timer? _fadeTimer;
  String? _doubleTapNotice;
  bool _doubleTapIsLeft = true;
  Timer? _doubleTapNoticeTimer;

  @override
  void initState() {
    super.initState();
    _currentBrightness = widget.initialBrightness;
    _currentVolume = widget.initialVolume;
  }

  @override
  void didUpdateWidget(VideoGestureDetectorOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activeGesture == ActiveGestureType.none) {
      _currentBrightness = widget.initialBrightness;
      _currentVolume = widget.initialVolume;
    }
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _doubleTapNoticeTimer?.cancel();
    super.dispose();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details, BoxConstraints constraints) {
    if (widget.isLocked || constraints.maxHeight <= 0) return;
    final primaryDelta = details.primaryDelta ?? details.delta.dy;
    final isLeft = details.localPosition.dx < constraints.maxWidth / 2;
    final delta = -primaryDelta / (constraints.maxHeight * 0.7);

    _fadeTimer?.cancel();

    if (isLeft) {
      setState(() {
        _activeGesture = ActiveGestureType.brightness;
        _currentBrightness = (_currentBrightness + delta).clamp(0.0, 1.0);
      });
      widget.onBrightnessChanged(_currentBrightness);
    } else {
      setState(() {
        _activeGesture = ActiveGestureType.volume;
        _currentVolume = (_currentVolume + delta).clamp(0.0, 1.5);
      });
      widget.onVolumeChanged(_currentVolume);
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (widget.isLocked) return;
    _fadeTimer?.cancel();
    _fadeTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _activeGesture = ActiveGestureType.none;
        });
      }
    });
  }

  void _onDoubleTapDown(TapDownDetails details, BoxConstraints constraints) {
    if (widget.isLocked || !widget.enableDoubleTapSeek) return;
    final isLeft = details.localPosition.dx < constraints.maxWidth / 2;
    final seconds = widget.doubleTapSeekSeconds > 0 ? widget.doubleTapSeekSeconds : 10;
    final seekOffset = isLeft ? Duration(seconds: -seconds) : Duration(seconds: seconds);

    HapticFeedback.lightImpact();

    if (widget.onSeekRelative != null) {
      widget.onSeekRelative!(seekOffset);
    } else {
      final target = (widget.currentPosition + seekOffset);
      final clamped = target < Duration.zero
          ? Duration.zero
          : (widget.totalDuration > Duration.zero && target > widget.totalDuration)
              ? widget.totalDuration
              : target;
      widget.onSeek(clamped);
    }

    _doubleTapNoticeTimer?.cancel();
    setState(() {
      _doubleTapIsLeft = isLeft;
      _doubleTapNotice = isLeft ? '⏪ ${seconds}s' : '⏩ ${seconds}s';
    });

    _doubleTapNoticeTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _doubleTapNotice = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLocked) {
      return Stack(
        fit: StackFit.expand,
        children: [
          PlayerScreenLockPill(
            onUnlock: widget.onToggleLock ?? () {},
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.onTap,
          onDoubleTapDown: (details) => _onDoubleTapDown(details, constraints),
          onDoubleTap: () {},
          onVerticalDragUpdate: (details) => _onVerticalDragUpdate(details, constraints),
          onVerticalDragEnd: _onVerticalDragEnd,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Indicador central de Brillo o Volumen
              if (_activeGesture != ActiveGestureType.none)
                Center(child: _buildGestureHud()),

              // Indicador lateral de Salto Doble Toque (⏪ 10s / ⏩ 10s)
              if (_doubleTapNotice != null)
                Align(
                  alignment: _doubleTapIsLeft ? Alignment.centerLeft : Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: _buildDoubleTapHud(_doubleTapNotice!),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGestureHud() {
    IconData icon;
    String label;
    double progress;
    bool isBoost = false;

    if (_activeGesture == ActiveGestureType.brightness) {
      progress = _currentBrightness;
      icon = _currentBrightness > 0.5
          ? Icons.brightness_high_rounded
          : Icons.brightness_low_rounded;
      label = '${(_currentBrightness * 100).round()}%';
    } else {
      progress = (_currentVolume / 1.5).clamp(0.0, 1.0);
      isBoost = _currentVolume > 1.0;
      icon = _currentVolume == 0
          ? Icons.volume_off_rounded
          : _currentVolume > 1.0
              ? Icons.volume_up_rounded
              : Icons.volume_down_rounded;
      label = isBoost
          ? '${(_currentVolume * 100).round()}% (Boost)'
          : '${(_currentVolume * 100).round()}%';
    }

    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBoost ? const Color(0xFFFF5252) : Colors.white24,
          width: isBoost ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isBoost ? const Color(0xFFFF5252) : AppTheme.primary,
            size: 36,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isBoost ? const Color(0xFFFF5252) : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isBoost ? const Color(0xFFFF5252) : AppTheme.primary,
              ),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoubleTapHud(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            text.contains('⏪') ? Icons.replay_10_rounded : Icons.forward_10_rounded,
            color: AppTheme.primary,
            size: 26,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
