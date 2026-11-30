import 'package:flutter/material.dart';

import '../../../../core/widgets/actionable_state_view.dart';
import '../providers/video_player_state.dart';

/// Pantalla y notificaciones de error de reproducción con opciones de recuperación (Prompt 70).
class PlayerErrorOverlay extends StatelessWidget {
  final VideoPlayerState playerState;
  final VoidCallback onNextServer;
  final VoidCallback onRetry;
  final VoidCallback onOpenServerSelector;

  const PlayerErrorOverlay({
    super.key,
    required this.playerState,
    required this.onNextServer,
    required this.onRetry,
    required this.onOpenServerSelector,
  });

  @override
  Widget build(BuildContext context) {
    final message = playerState.errorMessage;
    if (message == null || playerState.isFailingOver) {
      return const SizedBox.shrink();
    }

    // Si ya comenzó a reproducir, mostrar solo banner flotante arriba
    if (playerState.hasRenderedFirstFrame || playerState.isPlaying) {
      return Positioned(
        top: 70,
        left: 20,
        right: 20,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Pantalla completa OLED de error utilizando ActionableStateView
    return Container(
      color: Colors.black.withValues(alpha: 0.92),
      child: ActionableStateView(
        icon: Icons.signal_wifi_bad_rounded,
        title: 'No se pudo reproducir en este servidor',
        message: message,
        primaryActionLabel: playerState.hasAlternativeSources
            ? 'Probar siguiente servidor'
            : 'Reintentar señal',
        onPrimaryAction: playerState.hasAlternativeSources ? onNextServer : onRetry,
        secondaryActionLabel: playerState.hasAlternativeSources ? 'Reintentar señal' : null,
        onSecondaryAction: playerState.hasAlternativeSources ? onRetry : null,
        trailing: playerState.hasAlternativeSources
            ? TextButton.icon(
                onPressed: onOpenServerSelector,
                icon: const Icon(Icons.layers_rounded, color: Colors.white60, size: 16),
                label: Text(
                  'Ver fuentes (${playerState.sources.length})',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              )
            : null,
      ),
    );
  }
}

