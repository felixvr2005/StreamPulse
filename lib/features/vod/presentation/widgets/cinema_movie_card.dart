import 'package:flutter/material.dart';
import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../domain/entities/cinema_release_status.dart';
import 'cinema_countdown_badge.dart';

/// Tarjeta optimizada OLED True Black para películas de cine y cartelera.
class CinemaMovieCard extends StatelessWidget {
  final CinemaMovie movie;
  final VoidCallback onTap;
  final bool hasReminder;
  final VoidCallback? onToggleReminder;
  final double width;
  final double height;

  const CinemaMovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.hasReminder = false,
    this.onToggleReminder,
    this.width = 135,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPosterStack(),
            const SizedBox(height: 8),
            _buildTitle(),
            const SizedBox(height: 2),
            _buildMetadataRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildPosterStack() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (movie.posterUrl != null && movie.posterUrl!.isNotEmpty)
              OptimizedNetworkImage(
                imageUrl: movie.posterUrl!,
                fit: BoxFit.cover,
                tier: ImageDimensionTier.posterCard,
              )
            else
              const Center(
                child: Icon(Icons.movie_outlined, color: Colors.white24, size: 36),
              ),
            Positioned(
              top: 6,
              left: 6,
              child: CinemaCountdownBadge(
                status: movie.status,
                daysUntilRelease: movie.daysUntilRelease,
              ),
            ),
            if (movie.status.requiresTrailerOrReminder && onToggleReminder != null)
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onToggleReminder,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      hasReminder
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      color: hasReminder ? const Color(0xFFFFD600) : Colors.white70,
                      size: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      movie.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildMetadataRow() {
    return Row(
      children: [
        if (movie.rating > 0) ...[
          const Icon(Icons.star_rounded, color: Color(0xFFFFD600), size: 13),
          const SizedBox(width: 2),
          Text(
            movie.rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            movie.genre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
