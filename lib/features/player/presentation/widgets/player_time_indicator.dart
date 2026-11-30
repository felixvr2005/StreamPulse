import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/stream_source.dart';
import '../providers/video_player_notifier.dart';

/// Indicador de tiempo y estado en directo aislado con Riverpod .select() (Phase 5).
///
/// Solo se reconstruye en el cambio de segundo, evitando que la barra de botones
/// y controles generales de reproducción vuelvan a renderizarse.
class PlayerTimeIndicator extends ConsumerWidget {
  final List<StreamSource> sources;

  const PlayerTimeIndicator({
    super.key,
    required this.sources,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (posSeconds, durSeconds) = ref.watch(
      videoPlayerFamilyProvider(sources).select(
        (s) => (s.position.inSeconds, s.duration.inSeconds),
      ),
    );

    final position = Duration(seconds: posSeconds);
    final duration = Duration(seconds: durSeconds);

    final isLive = duration == Duration.zero || duration.inSeconds < 1;

    if (isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 3, backgroundColor: Colors.white),
            SizedBox(width: 5),
            Text(
              'EN DIRECTO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    final posStr = _formatDuration(position);
    final durStr = _formatDuration(duration);

    return Text(
      '$posStr / $durStr',
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: 'monospace',
      ),
    );
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
