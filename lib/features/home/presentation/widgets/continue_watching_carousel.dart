import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/image/domain/services/media_artwork_resolver.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../favorites/domain/entities/continue_watching_item.dart';
import '../../../favorites/presentation/providers/continue_watching_provider.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';

/// Carrusel horizontal milimétrico de "Continuar Viendo" para la pantalla principal.
/// Muestra tarjetas en relación de aspecto 16:9 con indicador de progreso de visualización,
/// insignias de tiempo restante y sello "✓ Visto" para contenidos completados (>= 98%).
class ContinueWatchingCarousel extends ConsumerWidget {
  final List<ContinueWatchingItem>? items;
  final void Function(ContinueWatchingItem item)? onResume;

  const ContinueWatchingCarousel({
    super.key,
    this.items,
    this.onResume,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = items ?? ref.watch(continueWatchingProvider).asData?.value ?? const [];

    if (list.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, list.length),
        const SizedBox(height: 8),
        SizedBox(
          height: 185,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _ContinueWatchingCard(
                item: list[index],
                onResume: onResume,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.neonCyan.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              size: 16,
              color: AppColors.neonCyan,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Continuar Viendo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueWatchingCard extends StatelessWidget {
  final ContinueWatchingItem item;
  final void Function(ContinueWatchingItem item)? onResume;

  const _ContinueWatchingCard({
    required this.item,
    this.onResume,
  });

  void _handleTap(BuildContext context) {
    if (onResume != null) {
      onResume!(item);
      return;
    }

    PlayerLaunchCoordinator.instance.pushPlayerRoute(
      Navigator.of(context),
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerScreen(
          title: item.title,
          sources: [
            StreamSource(
              label: 'Continuar',
              url: item.streamUrl,
            ),
          ],
          initialPositionInSeconds: item.positionInSeconds,
          posterUrl: MediaArtworkResolver.resolveArtwork(
            title: item.title,
            currentUrl: item.posterUrl,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const cardWidth = 220.0;

    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: '${item.title}, ${item.isCompleted ? "completado" : item.formattedRemaining}',
        child: InkWell(
          onTap: () => _handleTap(context),
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: cardWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildThumbnail(),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.isCompleted
                      ? 'Finalizado'
                      : '${item.formattedPosition} / ${item.formattedDuration}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildPosterImage(),
            _buildGradientOverlay(),
            _buildCenterPlayButton(),
            _buildBadge(),
            _buildProgressBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildPosterImage() {
    final effectiveUrl = MediaArtworkResolver.resolveArtwork(
      title: item.title,
      currentUrl: item.posterUrl,
    );

    if (effectiveUrl != null && effectiveUrl.isNotEmpty) {
      return OptimizedNetworkImage(
        imageUrl: effectiveUrl,
        fit: BoxFit.cover,
        errorWidget: _buildPlaceholder(),
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surface2,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.play_circle_outline_rounded,
            color: AppColors.neonCyan,
            size: 28,
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.1),
            Colors.black.withValues(alpha: 0.65),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterPlayButton() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.55),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
        child: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBadge() {
    if (item.isCompleted) {
      return Positioned(
        top: 6,
        right: 6,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceOled3.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: AppColors.neonMint,
              width: 0.8,
            ),
          ),
          child: const Text(
            '✓ Visto',
            style: TextStyle(
              color: AppColors.neonMint,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Positioned(
      top: 6,
      right: 6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 0.6,
          ),
        ),
        child: Text(
          item.formattedRemaining,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final accentColor = item.isCompleted ? AppColors.neonMint : AppColors.neonCyan;

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: LinearProgressIndicator(
        value: item.progressFraction,
        backgroundColor: Colors.white.withValues(alpha: 0.2),
        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
        minHeight: 3.5,
      ),
    );
  }
}
