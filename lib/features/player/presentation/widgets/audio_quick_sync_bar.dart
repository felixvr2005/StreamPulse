import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/audio_hardware_config.dart';

/// Barra flotante HUD para sincronización labial (Lip-Sync) milimétrica en tiempo real.
class AudioQuickSyncBar extends StatefulWidget {
  final double currentDelayMs;
  final ValueChanged<double> onDelayAdjusted;
  final VoidCallback onClose;
  final VoidCallback? onOpenAdvancedSettings;
  final bool isWhisperBoostEnabled;
  final VoidCallback? onToggleWhisperBoost;

  const AudioQuickSyncBar({
    super.key,
    required this.currentDelayMs,
    required this.onDelayAdjusted,
    required this.onClose,
    this.onOpenAdvancedSettings,
    this.isWhisperBoostEnabled = false,
    this.onToggleWhisperBoost,
  });

  @override
  State<AudioQuickSyncBar> createState() => _AudioQuickSyncBarState();
}

class _AudioQuickSyncBarState extends State<AudioQuickSyncBar> {
  Timer? _autoCloseTimer;
  Timer? _debounceTimer;
  late double _localDelayMs;

  @override
  void initState() {
    super.initState();
    _localDelayMs = widget.currentDelayMs;
    _startAutoCloseTimer();
  }

  @override
  void didUpdateWidget(covariant AudioQuickSyncBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentDelayMs != widget.currentDelayMs && _debounceTimer == null) {
      _localDelayMs = widget.currentDelayMs;
    }
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _startAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        widget.onClose();
      }
    });
  }

  void _onUserInteracted() {
    _startAutoCloseTimer();
  }

  void _onSliderChanged(double val) {
    _onUserInteracted();
    setState(() {
      _localDelayMs = val.roundToDouble();
    });
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 35), () {
      if (mounted) {
        widget.onDelayAdjusted(_localDelayMs);
        _debounceTimer = null;
      }
    });
  }

  void _onSliderChangeEnd(double val) {
    _onUserInteracted();
    _debounceTimer?.cancel();
    _debounceTimer = null;
    final finalVal = val.roundToDouble();
    setState(() {
      _localDelayMs = finalVal;
    });
    widget.onDelayAdjusted(finalVal);
  }

  void _adjustBy(double delta) {
    final target = (_localDelayMs + delta).clamp(
      AudioHardwareConfig.minDelayMs,
      AudioHardwareConfig.maxDelayMs,
    );
    _debounceTimer?.cancel();
    _debounceTimer = null;
    setState(() {
      _localDelayMs = target;
    });
    widget.onDelayAdjusted(target);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF14141E).withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderRow(),
                  const SizedBox(height: 10),
                  _buildContinuousSlider(),
                  const SizedBox(height: 8),
                  _buildMicroStepButtons(),
                  const SizedBox(height: 8),
                  _buildPresetChipsRow(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    final statusColor = _localDelayMs == 0
        ? const Color(0xFF00E676)
        : AppTheme.primary;

    return Row(
      children: [
        const Icon(Icons.audiotrack_rounded, color: AppTheme.primary, size: 20),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'SINCRONIZACIÓN LABIAL (LIP-SYNC)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              _formatStatusBadge(),
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (widget.onOpenAdvancedSettings != null) ...[
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.white70, size: 18),
            onPressed: () {
              _onUserInteracted();
              widget.onOpenAdvancedSettings!();
            },
            tooltip: 'Ajustes acústicos avanzados',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
          onPressed: widget.onClose,
          tooltip: 'Cerrar',
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        ),
      ],
    );
  }

  Widget _buildContinuousSlider() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3.5,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: Colors.white24,
            thumbColor: AppTheme.primary,
            overlayColor: AppTheme.primary.withValues(alpha: 0.25),
          ),
          child: Slider(
            value: _localDelayMs.clamp(
              AudioHardwareConfig.minDelayMs,
              AudioHardwareConfig.maxDelayMs,
            ),
            min: AudioHardwareConfig.minDelayMs,
            max: AudioHardwareConfig.maxDelayMs,
            onChanged: _onSliderChanged,
            onChangeEnd: _onSliderChangeEnd,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('-2.0s', style: TextStyle(color: Colors.white38, fontSize: 10)),
              Text('0.0s (Neutro)', style: TextStyle(color: Colors.white38, fontSize: 10)),
              Text('+2.0s', style: TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMicroStepButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStepBtn('-50 ms', () => _adjustBy(-50.0)),
          const SizedBox(width: 4),
          _buildStepBtn('-10 ms', () => _adjustBy(-10.0)),
          const SizedBox(width: 4),
          _buildResetBtn(),
          const SizedBox(width: 4),
          _buildStepBtn('+10 ms', () => _adjustBy(10.0)),
          const SizedBox(width: 4),
          _buildStepBtn('+50 ms', () => _adjustBy(50.0)),
        ],
      ),
    );
  }

  Widget _buildWhisperBoostButton() {
    return GestureDetector(
      onTap: () {
        _onUserInteracted();
        widget.onToggleWhisperBoost?.call();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: widget.isWhisperBoostEnabled
              ? AppTheme.primary.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: widget.isWhisperBoostEnabled
                ? AppTheme.primary
                : Colors.white24,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.record_voice_over_rounded,
              size: 14,
              color: widget.isWhisperBoostEnabled ? AppTheme.primary : Colors.white70,
            ),
            const SizedBox(width: 5),
            Text(
              widget.isWhisperBoostEnabled ? 'Whisper Boost (ON)' : 'Whisper Boost',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: widget.isWhisperBoostEnabled ? AppTheme.primary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChipsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildWhisperBoostButton(),
          const SizedBox(width: 8),
          const Text('PRESETS: ', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          _buildPresetChip('Bluetooth (+150ms)', AudioHardwareConfig.bluetoothPresetMs),
          const SizedBox(width: 6),
          _buildPresetChip('HDMI ARC (-40ms)', AudioHardwareConfig.hdmiArcPresetMs),
          const SizedBox(width: 6),
          _buildPresetChip('Toslink (+50ms)', AudioHardwareConfig.toslinkPresetMs),
        ],
      ),
    );
  }

  Widget _buildStepBtn(String label, VoidCallback onTap) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white24, width: 0.8),
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: const Size(48, 30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () {
        _onUserInteracted();
        onTap();
      },
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildResetBtn() {
    final isZero = _localDelayMs == 0;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: isZero ? Colors.white38 : Colors.black,
        backgroundColor: isZero ? Colors.white12 : const Color(0xFF00E676),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        minimumSize: const Size(46, 30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: isZero
          ? null
          : () {
              _onUserInteracted();
              _adjustBy(-_localDelayMs);
            },
      child: const Text('0 ms', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPresetChip(String label, double presetDelayMs) {
    final isSelected = _localDelayMs == presetDelayMs;
    return GestureDetector(
      onTap: () {
        _onUserInteracted();
        _debounceTimer?.cancel();
        _debounceTimer = null;
        setState(() {
          _localDelayMs = presetDelayMs;
        });
        widget.onDelayAdjusted(presetDelayMs);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.white12,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _formatStatusBadge() {
    if (_localDelayMs == 0) return 'Sincronizado (0 ms)';
    if (_localDelayMs > 0) {
      return '+${_localDelayMs.toStringAsFixed(0)} ms (Audio adelantado)';
    }
    return '${_localDelayMs.toStringAsFixed(0)} ms (Audio retrasado)';
  }
}
