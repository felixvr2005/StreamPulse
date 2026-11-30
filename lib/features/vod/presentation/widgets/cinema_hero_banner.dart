import 'package:flutter/material.dart';
import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../domain/entities/cinema_release_status.dart';
import 'cinema_countdown_badge.dart';
import 'cinema_reminder_button.dart';

/// Hero Banner OLED True Black para el gran estreno de la semana en cines o digital.
class CinemaHeroBanner extends StatelessWidget {
  final CinemaMovie movie;
  final VoidCallback onPrimaryAction;
  final VoidCallback onWatchTrailer;
  final bool hasReminder;
  final VoidCallback onToggleReminder;

  const CinemaHeroBanner({
    super.key,
    required this.movie,
    required this.onPrimaryAction,
    required this.onWatchTrailer,
    this.hasReminder = false,
    required this.onToggleReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 380,
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackdropImage(),
          _buildGradients(),
          _buildContentOverlay(context),
        ],
      ),
    );
  }

  Widget _buildBackdropImage() {
    final url = movie.backdropUrl ?? movie.posterUrl;
    if (url == null || url.isEmpty) {
      return Container(color: const Color(0xFF121212));
    }
    return OptimizedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      tier: ImageDimensionTier.backdropBanner,
    );
  }

  Widget _buildGradients() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0x99000000),
            Colors.black,
          ],
          stops: [0.35, 0.70, 1.0],
        ),
      ),
    );
  }

  Widget _buildContentOverlay(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CinemaCountdownBadge(
                status: movie.status,
                daysUntilRelease: movie.daysUntilRelease,
              ),
              const SizedBox(width: 8),
              if (movie.rating > 0) ...[
                const Icon(Icons.star_rounded, color: Color(0xFFFFD600), size: 15),
                const SizedBox(width: 3),
                Text(
                  movie.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          if (movie.overview != null && movie.overview!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              movie.overview!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final canStream = movie.status.canStreamImmediately;

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onPrimaryAction,
            icon: Icon(
              canStream ? Icons.play_arrow_rounded : Icons.smart_display_rounded,
              color: Colors.black,
              size: 20,
            ),
            label: Text(
              canStream ? 'Reproducir' : 'Ver Tráiler',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: canStream
                  ? const Color(0xFF00E676)
                  : const Color(0xFFE50914),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 4,
            ),
          ),
        ),
        const SizedBox(width: 10),
        if (canStream)
          OutlinedButton.icon(
            onPressed: onWatchTrailer,
            icon: const Icon(Icons.videocam_outlined, color: Colors.white, size: 18),
            label: const Text(
              'Tráiler',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        else
          CinemaReminderButton(
            hasReminder: hasReminder,
            onToggle: onToggleReminder,
          ),
      ],
    );
  }
}
