import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/video_player_state.dart';

/// HUD de carga, buffering dinámico y conmutación entre servidores espejo (Prompt 70).
class PlayerBufferingOverlay extends StatelessWidget {
  final VideoPlayerState playerState;
  final Animation<double> pulseAnimation;
  final String? logoUrl;
  final String? posterUrl;
  final VoidCallback onNextServer;
  final VoidCallback onRetry;
  final VoidCallback onOpenServerSelector;

  const PlayerBufferingOverlay({
    super.key,
    required this.playerState,
    required this.pulseAnimation,
    this.logoUrl,
    this.posterUrl,
    required this.onNextServer,
    required this.onRetry,
    required this.onOpenServerSelector,
  });

  @override
  Widget build(BuildContext context) {
    final statusMessage = playerState.isFailingOver
        ? 'Conmutando a servidor de respaldo...'
        : !playerState.hasRenderedFirstFrame
            ? 'Conectando señal en directo...'
            : 'Cargando búfer dinámico anti-stutter...';

    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPulseLogo(),
              const SizedBox(height: 18),
              Text(
                statusMessage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              _buildServerBadge(),
              const SizedBox(height: 6),
              Text(
                'Perfil: ${playerState.currentSource.headerProfile.name} • Hardware H.264/HEVC',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(height: 18),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPulseLogo() {
    return ScaleTransition(
      scale: pulseAnimation,
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.35),
              blurRadius: 30,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const SizedBox(
              width: 92,
              height: 92,
              child: CircularProgressIndicator(
                color: AppTheme.primary,
                strokeWidth: 3.0,
              ),
            ),
            if (logoUrl != null && logoUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: CachedNetworkImage(
                  imageUrl: logoUrl!,
                  width: 62,
                  height: 62,
                  fit: BoxFit.contain,
                  errorWidget: (context, url, error) => const Icon(
                    Icons.movie_filter_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              )
            else if (posterUrl != null && posterUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: CachedNetworkImage(
                  imageUrl: posterUrl!,
                  width: 66,
                  height: 66,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => const Icon(
                    Icons.play_circle_fill_rounded,
                    color: AppTheme.primary,
                    size: 38,
                  ),
                ),
              )
            else
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.live_tv_rounded,
                  color: AppTheme.primary,
                  size: 34,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.dns_rounded, color: AppTheme.primary, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Servidor ${playerState.currentSourceIndex + 1}/${playerState.sources.length}: ${playerState.currentSource.label}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (playerState.hasAlternativeSources)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            icon: const Icon(Icons.skip_next_rounded, size: 16),
            label: const Text('Siguiente Servidor', style: TextStyle(fontSize: 12)),
            onPressed: onNextServer,
          ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Reintentar', style: TextStyle(fontSize: 12)),
          onPressed: onRetry,
        ),
        if (playerState.hasAlternativeSources)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            icon: const Icon(Icons.layers_rounded, size: 16),
            label: Text(
              'Fuentes (${playerState.sources.length})',
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: onOpenServerSelector,
          ),
      ],
    );
  }
}
