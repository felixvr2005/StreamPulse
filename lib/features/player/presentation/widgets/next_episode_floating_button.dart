import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../vod/domain/entities/episode_entity.dart';
import '../../domain/entities/stream_source.dart';
import '../providers/video_player_notifier.dart';
import '../../../vod/presentation/providers/next_episode_preload_notifier.dart';

/// Botón HUD flotante para reproducción instantánea (0s de retardo)
/// del siguiente episodio pre-resuelto en segundo plano.
class NextEpisodeFloatingButton extends ConsumerWidget {
  final List<StreamSource> sources;
  final bool isScreenLocked;
  final void Function(EpisodeEntity nextEpisode, StreamSource nextSource)?
      onPlayNextEpisode;

  const NextEpisodeFloatingButton({
    super.key,
    required this.sources,
    required this.isScreenLocked,
    this.onPlayNextEpisode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isScreenLocked || onPlayNextEpisode == null) {
      return const SizedBox.shrink();
    }

    final isPreloadReady = ref.watch(
      nextEpisodePreloadNotifierProvider.select((s) => s.isReady),
    );
    if (!isPreloadReady) return const SizedBox.shrink();

    final nextEpisode = ref.watch(
      nextEpisodePreloadNotifierProvider.select((s) => s.nextEpisode),
    );
    if (nextEpisode == null) return const SizedBox.shrink();

    final showControls = ref.watch(
      videoPlayerFamilyProvider(sources).select((s) => s.showControls),
    );
    if (!showControls) return const SizedBox.shrink();

    return Positioned(
      bottom: 110,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final result =
                ref.read(nextEpisodePreloadNotifierProvider).preloadedResult;
            if (result != null && onPlayNextEpisode != null) {
              onPlayNextEpisode!(nextEpisode, result.selectedSource);
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xE61E1E1E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00E676), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.skip_next,
                    color: Color(0xFF00E676), size: 20),
                const SizedBox(width: 6),
                Text(
                  'Siguiente: T${nextEpisode.seasonNumber} E${nextEpisode.episodeNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
