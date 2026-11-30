import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/stream_source.dart';
import '../providers/video_player_notifier.dart';

/// Barra de deslizamiento (timeline scrubber) aislada con Riverpod .select() (Phase 5).
///
/// Solo se reconstruye cuando cambian `position` o `duration`, aislando
/// el resto del árbol de controles del tick de 1 segundo del motor de video.
class PlayerTimelineScrubber extends ConsumerWidget {
  final List<StreamSource> sources;
  final ValueChanged<Duration> onSeek;
  final Color? accentColor;

  const PlayerTimelineScrubber({
    super.key,
    required this.sources,
    required this.onSeek,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (position, duration) = ref.watch(
      videoPlayerFamilyProvider(sources).select(
        (s) => (s.position, s.duration),
      ),
    );

    final isLive = duration == Duration.zero || duration.inSeconds < 1;
    if (isLive) return const SizedBox.shrink();

    final maxMs = duration.inMilliseconds.toDouble();
    final currentMs = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
    final effectiveColor = accentColor ?? AppTheme.primary;

    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        activeTrackColor: effectiveColor,
        inactiveTrackColor: Colors.white24,
        thumbColor: effectiveColor,
        overlayColor: effectiveColor.withValues(alpha: 0.25),
      ),
      child: Slider(
        value: currentMs,
        min: 0.0,
        max: maxMs > 0 ? maxMs : 1.0,
        onChanged: (val) => onSeek(Duration(milliseconds: val.round())),
      ),
    );
  }
}
