import 'package:flutter/material.dart';

import '../../domain/entities/stream_source.dart';
import '../../domain/entities/video_aspect_ratio.dart';
import 'player_time_indicator.dart';
import 'player_timeline_scrubber.dart';

/// Barra inferior flotante rediseñada: simétrica, equilibrada y accesible (Prompt 5).
class FloatingPlayerBottomBar extends StatelessWidget {
  final List<StreamSource>? sources;
  final bool isPlaying;
  final Duration? position;
  final Duration? duration;
  final VideoAspectRatio aspectRatio;
  final bool hasAlternativeSources;
  final VoidCallback onPlayOrPause;
  final ValueChanged<Duration> onSeek;
  final VoidCallback? onRewind10;
  final VoidCallback? onForward10;
  final VoidCallback onToggleAspectRatio;
  final VoidCallback? onPreviousServer;
  final VoidCallback? onNextServer;
  final VoidCallback onToggleOrientation;
  final VoidCallback? onOpenAudioSheet;
  final VoidCallback? onOpenSubtitleSheet;
  final VoidCallback? onOpenDisplaySheet;
  final VoidCallback? onOpenServerSelector;
  final VoidCallback? onToggleAudioSync;
  final ValueChanged<double>? onNudgeAudioDelay;
  final double audioDelayMs;
  final bool isVoiceClarityActive;
  final VoidCallback? onToggleVoiceClarity;
  final Color accentColor;
  final double controlsBackgroundOpacity;
  final double buttonSizeScale;

  const FloatingPlayerBottomBar({
    super.key,
    this.sources,
    required this.isPlaying,
    this.position,
    this.duration,
    required this.aspectRatio,
    required this.hasAlternativeSources,
    required this.onPlayOrPause,
    required this.onSeek,
    this.onRewind10,
    this.onForward10,
    required this.onToggleAspectRatio,
    this.onPreviousServer,
    this.onNextServer,
    required this.onToggleOrientation,
    this.onOpenAudioSheet,
    this.onOpenSubtitleSheet,
    this.onOpenDisplaySheet,
    this.onOpenServerSelector,
    this.onToggleAudioSync,
    this.onNudgeAudioDelay,
    this.audioDelayMs = 0.0,
    this.isVoiceClarityActive = false,
    this.onToggleVoiceClarity,
    this.accentColor = const Color(0xFF00E676),
    this.controlsBackgroundOpacity = 0.75,
    this.buttonSizeScale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final scale = buttonSizeScale;
    final opacity = controlsBackgroundOpacity;

    final resolvedDuration = duration ?? Duration.zero;
    final isLive = resolvedDuration == Duration.zero || resolvedDuration.inSeconds < 1;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: opacity),
              Colors.black.withValues(alpha: opacity * 0.5),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTimelineSection(isLive, accentColor),
                const SizedBox(height: 6),
                _buildPlaybackCenterRow(accentColor, scale),
                const SizedBox(height: 6),
                _buildSecondaryActionsRow(context, accentColor, scale),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineSection(bool isLive, Color accentColor) {
    if (sources != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlayerTimelineScrubber(
            sources: sources!,
            onSeek: onSeek,
            accentColor: accentColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PlayerTimeIndicator(sources: sources!),
              ],
            ),
          ),
        ],
      );
    }

    if (isLive) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _buildLiveBadge(),
      );
    }

    final posStr = _formatDuration(position ?? Duration.zero);
    final durStr = _formatDuration(duration ?? Duration.zero);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildFallbackTimelineScrubber(accentColor),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$posStr / $durStr',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.5),
            blurRadius: 6,
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
          SizedBox(width: 5),
          Text(
            'EN DIRECTO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackCenterRow(Color accentColor, double scale) {
    final playBtnSize = (52.0 * scale).clamp(48.0, 64.0);
    final iconBtnMin = (44.0 * scale).clamp(44.0, 56.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (hasAlternativeSources)
          IconButton(
            icon: const Icon(Icons.skip_previous_rounded, color: Colors.white70),
            iconSize: 24 * scale.clamp(0.9, 1.2),
            onPressed: onPreviousServer,
            tooltip: 'Servidor Anterior',
            constraints: BoxConstraints(minWidth: iconBtnMin, minHeight: iconBtnMin),
          )
        else
          SizedBox(width: iconBtnMin, height: iconBtnMin),
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
          iconSize: 26 * scale.clamp(0.9, 1.2),
          onPressed: onRewind10 ??
              () {
                final pos = position ?? Duration.zero;
                final target = pos - const Duration(seconds: 10);
                onSeek(target < Duration.zero ? Duration.zero : target);
              },
          tooltip: 'Retroceder 10s',
          constraints: BoxConstraints(minWidth: iconBtnMin, minHeight: iconBtnMin),
        ),
        const SizedBox(width: 12),
        Container(
          width: playBtnSize,
          height: playBtnSize,
          decoration: BoxDecoration(
            color: accentColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.45),
                blurRadius: 12,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.black,
              size: 32 * scale.clamp(0.9, 1.2),
            ),
            onPressed: onPlayOrPause,
            tooltip: isPlaying ? 'Pausar' : 'Reproducir',
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
          iconSize: 26 * scale.clamp(0.9, 1.2),
          onPressed: onForward10 ??
              () {
                final pos = position ?? Duration.zero;
                final dur = duration ?? Duration.zero;
                final target = pos + const Duration(seconds: 10);
                onSeek(dur > Duration.zero && target > dur ? dur : target);
              },
          tooltip: 'Adelantar 10s',
          constraints: BoxConstraints(minWidth: iconBtnMin, minHeight: iconBtnMin),
        ),
        const SizedBox(width: 4),
        if (hasAlternativeSources)
          IconButton(
            icon: const Icon(Icons.skip_next_rounded, color: Colors.white70),
            iconSize: 24 * scale.clamp(0.9, 1.2),
            onPressed: onNextServer,
            tooltip: 'Siguiente Servidor',
            constraints: BoxConstraints(minWidth: iconBtnMin, minHeight: iconBtnMin),
          )
        else
          SizedBox(width: iconBtnMin, height: iconBtnMin),
      ],
    );
  }

  Widget _buildSecondaryActionsRow(
    BuildContext context,
    Color accentColor,
    double scale,
  ) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onOpenAudioSheet != null)
                _buildSecondaryActionButton(
                  icon: Icons.audiotrack_rounded,
                  label: 'Audio',
                  badge: audioDelayMs != 0.0 ? '${audioDelayMs.round()}ms' : null,
                  accentColor: accentColor,
                  scale: scale,
                  onTap: onOpenAudioSheet,
                )
              else if (onToggleAudioSync != null)
                _buildSecondaryActionButton(
                  icon: Icons.sync_rounded,
                  label: 'Sync',
                  badge: audioDelayMs != 0.0 ? '${audioDelayMs.round()}ms' : null,
                  accentColor: accentColor,
                  scale: scale,
                  onTap: onToggleAudioSync,
                ),
              if (onToggleVoiceClarity != null) ...[
                const SizedBox(width: 4),
                _buildSecondaryActionButton(
                  icon: Icons.record_voice_over_rounded,
                  label: isVoiceClarityActive ? 'Voz IA' : 'Voz',
                  accentColor: accentColor,
                  scale: scale,
                  isActive: isVoiceClarityActive,
                  onTap: onToggleVoiceClarity,
                ),
              ],
              const SizedBox(width: 4),
              _buildSecondaryActionButton(
                icon: Icons.subtitles_rounded,
                label: 'Subtítulos',
                accentColor: accentColor,
                scale: scale,
                onTap: onOpenSubtitleSheet,
              ),
              const SizedBox(width: 4),
              _buildSecondaryActionButton(
                icon: Icons.aspect_ratio_rounded,
                label: aspectRatio.compactLabel,
                accentColor: accentColor,
                scale: scale,
                onTap: onToggleAspectRatio,
              ),
              const SizedBox(width: 4),
              _buildSecondaryActionButton(
                icon: Icons.tune_rounded,
                label: 'Ajustes',
                accentColor: accentColor,
                scale: scale,
                onTap: onOpenDisplaySheet,
              ),
              if (hasAlternativeSources) ...[
                const SizedBox(width: 4),
                _buildSecondaryActionButton(
                  icon: Icons.dns_rounded,
                  label: 'Espejos',
                  accentColor: accentColor,
                  scale: scale,
                  onTap: onOpenServerSelector ?? onNextServer,
                ),
              ],
              const SizedBox(width: 4),
              _buildSecondaryActionButton(
                icon: Icons.screen_rotation_rounded,
                label: 'Rotar',
                accentColor: accentColor,
                scale: scale,
                onTap: onToggleOrientation,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryActionButton({
    required IconData icon,
    required String label,
    String? badge,
    required Color accentColor,
    required double scale,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    final minSize = (44.0 * scale).clamp(44.0, 56.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    color: isActive ? accentColor : Colors.white70,
                    size: 20 * scale.clamp(0.9, 1.15),
                  ),
                  if (badge != null)
                    Positioned(
                      top: -4,
                      right: -10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? accentColor : Colors.white70,
                  fontSize: 10 * scale.clamp(0.9, 1.1),
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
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

  Widget _buildFallbackTimelineScrubber(Color accentColor) {
    final dur = duration ?? Duration.zero;
    final pos = position ?? Duration.zero;
    final maxMs = dur.inMilliseconds.toDouble();
    final currentMs = pos.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        activeTrackColor: accentColor,
        inactiveTrackColor: Colors.white24,
        thumbColor: accentColor,
        overlayColor: accentColor.withValues(alpha: 0.25),
      ),
      child: Slider(
        value: currentMs,
        min: 0.0,
        max: maxMs > 0 ? maxMs : 1.0,
        onChanged: (val) => onSeek(Duration(milliseconds: val.round())),
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
