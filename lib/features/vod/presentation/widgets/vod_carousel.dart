import 'package:flutter/material.dart';

import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/image/domain/services/media_artwork_resolver.dart';
import '../../../../core/performance/scroll_performance_config.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../../core/widgets/virtualized_horizontal_list.dart';
import '../../../dazn/presentation/screens/dazn_hub_screen.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/platform_badge.dart';
import '../screens/details_screen.dart';
import '../screens/platform_hub_screen.dart';
import 'media_format_badge_overlay.dart';

/// Carrusel de VOD hiperoptimizado para series y películas de plataformas.
///
/// 1. Conserva la posición de scroll horizontal con [PageStorageKey].
/// 2. Precarga acotada mediante [cacheExtent: 150] (solo 1 tarjeta fuera de pantalla).
/// 3. Aislamiento estricto de capas con [RepaintBoundary].
class VodCarousel extends StatelessWidget {
  final String title;
  final PlatformBadge platform;
  final List<MediaEntity> items;

  const VodCarousel({
    super.key,
    required this.title,
    required this.platform,
    required this.items,
  });

  void _openPlatformHub(BuildContext context) {
    if (platform == PlatformBadge.dazn) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DaznHubScreen(),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlatformHubScreen(platform: platform),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _openPlatformHub(context),
                  child: platform.logoUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: OptimizedNetworkImage(
                            imageUrl: platform.logoUrl!,
                            width: 24,
                            height: 24,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Color(platform.colorValue),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            platform.tag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _openPlatformHub(context),
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _openPlatformHub(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ver todo',
                          style: TextStyle(
                            color: Color(platform.colorValue),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 11,
                          color: Color(platform.colorValue),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 220,
            child: VirtualizedHorizontalList(
              pageStorageKey: Key('vod_carousel_${platform.tag}_$title'),
              itemCount: items.length,
              itemExtent: ScrollPerformanceConfig.itemExtentVodCard,
              itemBuilder: (context, index) {
                final media = items[index];
                return _VodCard(media: media);
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _VodCard extends StatelessWidget {
  final MediaEntity media;
  static const double _ratingBadgeReservedWidth = 52.0;

  const _VodCard({required this.media});

  @override
  Widget build(BuildContext context) {
    final effectiveImage = MediaArtworkResolver.resolveArtwork(
      title: media.title,
      currentUrl: media.posterUrl ?? media.backdropUrl,
    );

    return RepaintBoundary(
      child: Container(
        width: 135,
        margin: const EdgeInsets.symmetric(horizontal: 5.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DetailsScreen(media: media),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster con borde redondeado y badge de rating
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: (effectiveImage != null && effectiveImage.isNotEmpty)
                          ? OptimizedNetworkImage(
                              imageUrl: effectiveImage,
                              fit: BoxFit.cover,
                              tier: ImageDimensionTier.posterCard,
                              errorWidget: _buildPosterFallback(),
                            )
                          : _buildPosterFallback(),
                    ),
                    if (media.rating > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.amber, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: Colors.amber, size: 11),
                              const SizedBox(width: 2),
                              Text(
                                media.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      left: 6,
                      right: media.rating > 0 ? _ratingBadgeReservedWidth : 6,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: MediaFormatBadgeOverlay(
                          formatInfo: media.resolvedFormatInfo,
                          maxBadges: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                media.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${media.releaseYear ?? ""} • ${media.genre.split("/").first.trim()}',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPosterFallback() {
    return Container(
      color: const Color(0xFF1A1D24),
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            media.platform.tag,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(media.platform.colorValue),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          if (media.releaseYear != null) ...[
            const SizedBox(height: 4),
            Text(
              '${media.releaseYear}',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
