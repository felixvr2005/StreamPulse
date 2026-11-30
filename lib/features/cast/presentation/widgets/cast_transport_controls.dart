import 'package:flutter/material.dart';

/// Controles de transporte de medios remotos (Play, Pausa, Retroceso/Avance 10s, Detener).
class CastTransportControls extends StatelessWidget {
  final bool isPlaying;
  final bool isBuffering;
  final VoidCallback onPlayPause;
  final VoidCallback onSeekBackward;
  final VoidCallback onSeekForward;
  final VoidCallback onStop;

  const CastTransportControls({
    super.key,
    required this.isPlaying,
    this.isBuffering = false,
    required this.onPlayPause,
    required this.onSeekBackward,
    required this.onSeekForward,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.stop_rounded),
          color: Colors.white60,
          iconSize: 26,
          tooltip: 'Detener emisión',
          onPressed: onStop,
        ),
        const SizedBox(width: 12),
        IconButton(
          icon: const Icon(Icons.replay_10_rounded),
          color: Colors.white,
          iconSize: 32,
          tooltip: 'Retroceder 10 segundos',
          onPressed: onSeekBackward,
        ),
        const SizedBox(width: 16),
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF00E5FF),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: isBuffering
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.black,
                  ),
                )
              : IconButton(
                  icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.black,
                    size: 34,
                  ),
                  tooltip: isPlaying ? 'Pausar' : 'Reanudar',
                  onPressed: onPlayPause,
                ),
        ),
        const SizedBox(width: 16),
        IconButton(
          icon: const Icon(Icons.forward_10_rounded),
          color: Colors.white,
          iconSize: 32,
          tooltip: 'Avanzar 10 segundos',
          onPressed: onSeekForward,
        ),
        const SizedBox(width: 12),
        const SizedBox(width: 48), // Balance simétrico con el botón Stop
      ],
    );
  }
}
