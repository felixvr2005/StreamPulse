import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Barra flotante en pantalla para sincronización manual de milisegundos de subtítulos.
///
/// Permite calibrar el retardo en tiempo real sobre la imagen sin bloquear la visibilidad
/// del contenido ni de los actores. Se cierra automáticamente tras inactividad.
class SubtitleQuickSyncBar extends StatefulWidget {
  final double currentDelayMs;
  final ValueChanged<double> onDelayAdjusted;
  final VoidCallback onClose;
  final VoidCallback? onOpenAdvancedSettings;

  const SubtitleQuickSyncBar({
    super.key,
    required this.currentDelayMs,
    required this.onDelayAdjusted,
    required this.onClose,
    this.onOpenAdvancedSettings,
  });

  @override
  State<SubtitleQuickSyncBar> createState() => _SubtitleQuickSyncBarState();
}

class _SubtitleQuickSyncBarState extends State<SubtitleQuickSyncBar> {
  Timer? _autoCloseTimer;

  @override
  void initState() {
    super.initState();
    _resetAutoCloseTimer();
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  void _resetAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) widget.onClose();
    });
  }

  void _adjust(double deltaMs) {
    _resetAutoCloseTimer();
    final updated = (widget.currentDelayMs + deltaMs).clamp(-10000.0, 10000.0);
    widget.onDelayAdjusted(updated);
  }

  void _resetToZero() {
    _resetAutoCloseTimer();
    widget.onDelayAdjusted(0.0);
  }

  @override
  Widget build(BuildContext context) {
    final delay = widget.currentDelayMs;
    final isZero = delay.abs() < 1.0;
    final statusColor = isZero ? const Color(0xFF00E676) : Colors.amberAccent;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xDD12121A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.subtitles_rounded,
                            color: AppTheme.primary,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Sincronización',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.4),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            isZero
                                ? 'Sincronizado (0 ms)'
                                : '${delay > 0 ? "+" : ""}${delay.toInt()} ms',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (widget.onOpenAdvancedSettings != null) ...[
                          InkWell(
                            onTap: widget.onOpenAdvancedSettings,
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.tune_rounded,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        InkWell(
                          onTap: widget.onClose,
                          borderRadius: BorderRadius.circular(12),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              color: Colors.white70,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildButton('-250 ms', () => _adjust(-250)),
                      const SizedBox(width: 6),
                      _buildButton('-50 ms', () => _adjust(-50)),
                      const SizedBox(width: 6),
                      _buildResetButton(_resetToZero),
                      const SizedBox(width: 6),
                      _buildButton('+50 ms', () => _adjust(50)),
                      const SizedBox(width: 6),
                      _buildButton('+250 ms', () => _adjust(250)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String label, VoidCallback onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white12),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResetButton(VoidCallback onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.5)),
          ),
          child: const Text(
            'Reset (0)',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
