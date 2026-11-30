import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../favorites/domain/entities/continue_watching_item.dart';
import '../../../favorites/presentation/providers/continue_watching_provider.dart';
import '../../domain/entities/episode_entity.dart';
import 'media_download_action_button.dart';

/// Elemento de lista para episodios de series de televisión.
/// Incluye miniatura con indicador de reproducción, barra de progreso milimétrica,
/// badge "✓ Visto" si se ha visualizado al >= 98% y tiempo restante reactivo.
class EpisodeListTile extends ConsumerWidget {
  final EpisodeEntity episode;
  final String seriesTitle;
  final VoidCallback onTap;

  const EpisodeListTile({
    super.key,
    required this.episode,
    required this.seriesTitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(watchProgressItemForUrlProvider(episode.streamUrl));
    final progressItem = progressAsync.asData?.value;
    final isCompleted = progressItem?.isCompleted ?? false;
    final progressFraction = progressItem?.progressFraction ?? 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Material(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                _buildThumbnail(isCompleted, progressFraction),
                const SizedBox(width: 14),
                _buildInfo(progressItem, isCompleted, progressFraction),
                if (episode.streamUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  MediaDownloadActionButton(
                    id: 'episode_${episode.id}',
                    url: episode.streamUrl,
                    title: '$seriesTitle - T${episode.seasonNumber}:E${episode.episodeNumber} ${episode.title}',
                    posterUrl: episode.thumbnailUrl,
                    mediaType: 'episode',
                    seasonNumber: episode.seasonNumber,
                    episodeNumber: episode.episodeNumber,
                    isCompact: true,
                    onTap: onTap,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(bool isCompleted, double progressFraction) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 100,
        height: 62,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            if (episode.thumbnailUrl != null)
              CachedNetworkImage(
                imageUrl: episode.thumbnailUrl!,
                httpHeaders: kIsWeb ? null : const {'User-Agent': 'Mozilla/5.0'},
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: const Color(0xFF242424)),
                errorWidget: (_, _, _) => _buildPlaceholder(),
              )
            else
              _buildPlaceholder(),
            const Center(
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.black54,
                child: Icon(Icons.play_arrow, color: Colors.white, size: 20),
              ),
            ),
            if (isCompleted)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF00FFA3), width: 0.8),
                  ),
                  child: const Text(
                    '✓ Visto',
                    style: TextStyle(
                      color: Color(0xFF00FFA3),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (progressFraction > 0.0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: LinearProgressIndicator(
                  value: progressFraction,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? const Color(0xFF00FFA3) : const Color(0xFF00F0FF),
                  ),
                  minHeight: 3.0,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: const Icon(Icons.movie, color: Colors.white24),
    );
  }

  Widget _buildInfo(ContinueWatchingItem? progressItem, bool isCompleted, double progressFraction) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${episode.episodeNumber}. ${episode.title}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${episode.durationMinutes} min',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              if (progressItem != null && !isCompleted && progressFraction > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '• ${progressItem.formattedRemaining}',
                  style: const TextStyle(
                    color: Color(0xFF00F0FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
