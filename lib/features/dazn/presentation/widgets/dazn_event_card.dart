import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../domain/entities/dazn_event.dart';
import '../../domain/entities/dazn_event_status.dart';
import '../services/dazn_playback_helper.dart';

class DaznEventCard extends ConsumerWidget {
  final DaznEvent event;

  const DaznEventCard({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 12),
      child: Material(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => DaznPlaybackHelper.playEvent(
            context: context,
            ref: ref,
            event: event,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: event.isLive
                    ? const Color(0xFFFF2A2A).withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThumbnailHeader(),
                _buildEventInfo(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailHeader() {
    final imageUrl = event.bannerUrl ?? event.thumbnailUrl;

    return Container(
      height: 110,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
        color: Color(0xFF1C1C1C),
      ),
      child: Stack(
        children: [
          if (imageUrl != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                child: OptimizedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  tier: ImageDimensionTier.backdropBanner,
                  fallbackIcon: Icons.sports_score_rounded,
                ),
              ),
            ),
          Positioned(
            top: 8,
            left: 8,
            child: _buildStatusBadge(),
          ),
          if (event.channelCallsign != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  event.channelCallsign!,
                  style: const TextStyle(
                    color: Color(0xFFF5E400),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventInfo() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.competition.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFF5E400),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            event.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (event.subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              event.subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    switch (event.status) {
      case DaznEventStatus.live:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFFF1E1E),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, color: Colors.white, size: 6),
              SizedBox(width: 4),
              Text(
                'EN DIRECTO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        );
      case DaznEventStatus.upcoming:
        final inMinutes = event.timeUntilStart.inMinutes;
        final label = inMinutes > 0 && inMinutes <= 180
            ? 'EN ${inMinutes}m'
            : 'PRÓXIMAMENTE';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white30, width: 0.8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      case DaznEventStatus.onDemand:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF262626),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'A LA CARTA',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
    }
  }
}
