import 'package:flutter/material.dart';

import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../../core/widgets/virtualized_horizontal_list.dart';
import '../../../../core/widgets/virtualized_media_grid.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/platform_badge.dart';
import '../widgets/media_format_badge_overlay.dart';

/// Widgets visuales modulares de alto rendimiento (60 FPS) para [PlatformHubScreen].
/// Renderiza ClearLogos oficiales en el Hero, Top 10 numerado y tarjetas sin iconos genéricos.
class PlatformHubHeroBillboard extends StatelessWidget {
  final MediaEntity item;
  final String? clearLogoUrl;
  final PlatformBadge platform;
  final String subtag;
  final Color primaryColor;
  final VoidCallback onPlay;
  final VoidCallback onTrailer;
  final VoidCallback onDetails;

  const PlatformHubHeroBillboard({
    super.key,
    required this.item,
    this.clearLogoUrl,
    required this.platform,
    required this.subtag,
    required this.primaryColor,
    required this.onPlay,
    required this.onTrailer,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveLogo = clearLogoUrl ?? item.logoUrl;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      height: 385,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned.fill(
              child: OptimizedNetworkImage(
                imageUrl: item.backdropUrl ?? item.posterUrl ?? '',
                tier: ImageDimensionTier.billboard,
                fit: BoxFit.cover,
                errorWidget: _TypographyPosterFallback(
                  title: item.title,
                  year: item.releaseYear,
                  accent: primaryColor,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.22),
                      Colors.black.withValues(alpha: 0.88),
                      Colors.black,
                    ],
                    stops: const [0.0, 0.35, 0.72, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (platform.logoUrl != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: OptimizedNetworkImage(
                            imageUrl: platform.logoUrl!,
                            width: 20,
                            height: 20,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          'DESTACADO • ${platform.label.toUpperCase()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (effectiveLogo != null && effectiveLogo.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 54, maxWidth: 240),
                      child: OptimizedNetworkImage(
                        imageUrl: effectiveLogo,
                        fit: BoxFit.contain,
                        errorWidget: Text(
                          item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  else
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        item.rating > 0 ? item.rating.toStringAsFixed(1) : '8.5',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      if (item.releaseYear != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${item.releaseYear}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white30),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          item.isSeries ? 'SERIE' : 'PELÍCULA',
                          style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.overview ?? subtag,
                    style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.25),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: ElevatedButton.icon(
                          onPressed: onPlay,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 20),
                          label: const Text('Reproducir', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: OutlinedButton.icon(
                          onPressed: onTrailer,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          icon: const Icon(Icons.movie_outlined, size: 16),
                          label: const Text('Tráiler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        icon: const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 22),
                        tooltip: 'Detalles y Episodios',
                        onPressed: onDetails,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlatformHubTop10Row extends StatelessWidget {
  final List<MediaEntity> items;
  final Color primaryColor;
  final ValueChanged<MediaEntity> onItemTap;

  const PlatformHubTop10Row({
    super.key,
    required this.items,
    required this.primaryColor,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Top 10 Hoy',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 175,
          child: VirtualizedHorizontalList(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length > 10 ? 10 : items.length,
            itemExtent: 142.0,
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () => onItemTap(item),
                child: SizedBox(
                  width: 142,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        bottom: 4,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 78,
                            fontWeight: FontWeight.w900,
                            height: 0.9,
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 0,
                        bottom: 0,
                        width: 105,
                        child: _PosterCardArt(
                          media: item,
                          accent: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class PlatformHubThematicCarousel extends StatelessWidget {
  final String title;
  final List<MediaEntity> items;
  final Color primaryColor;
  final ValueChanged<MediaEntity> onItemTap;

  const PlatformHubThematicCarousel({
    super.key,
    required this.title,
    required this.items,
    required this.primaryColor,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 170,
          child: VirtualizedHorizontalList(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemExtent: 122.0,
            itemBuilder: (context, index) {
              final media = items[index];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => onItemTap(media),
                  child: _PosterCardArt(media: media, accent: primaryColor),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class PlatformHubCatalogGrid extends StatelessWidget {
  final List<MediaEntity> items;
  final Color primaryColor;
  final ValueChanged<MediaEntity> onItemTap;

  const PlatformHubCatalogGrid({
    super.key,
    required this.items,
    required this.primaryColor,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return VirtualizedMediaGrid(
      isSliver: true,
      itemCount: items.length,
      crossAxisCount: 3,
      childAspectRatio: 0.65,
      crossAxisSpacing: 10,
      mainAxisSpacing: 12,
      padding: const EdgeInsets.all(14),
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () => onItemTap(item),
          child: _PosterCardArt(media: item, accent: primaryColor),
        );
      },
    );
  }
}

class _PosterCardArt extends StatelessWidget {
  final MediaEntity media;
  final Color accent;

  const _PosterCardArt({required this.media, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Positioned.fill(
            child: OptimizedNetworkImage(
              imageUrl: media.posterUrl ?? media.backdropUrl ?? '',
              tier: ImageDimensionTier.posterCard,
              fit: BoxFit.cover,
              useRepaintBoundary: false,
              errorWidget: _TypographyPosterFallback(
                title: media.title,
                year: media.releaseYear,
                accent: accent,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.84),
                  ],
                  stops: const [0.64, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            left: 6,
            right: 6,
            bottom: 6,
            child: Text(
              media.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Positioned(
            top: 6,
            left: 6,
            right: 6,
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
    );
  }
}

class _TypographyPosterFallback extends StatelessWidget {
  final String title;
  final int? year;
  final Color accent;

  const _TypographyPosterFallback({
    required this.title,
    this.year,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.35),
            const Color(0xFF14161D),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        year != null ? '$title\n($year)' : title,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          height: 1.25,
        ),
      ),
    );
  }
}
