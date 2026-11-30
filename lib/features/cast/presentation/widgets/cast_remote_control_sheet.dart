import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/cast_service.dart';
import '../../domain/entities/cast_device_entity.dart';
import '../../domain/entities/remote_playback_state.dart';
import '../providers/remote_playback_coordinator.dart';
import 'cast_sync_indicator.dart';
import 'cast_transport_controls.dart';
import 'cast_volume_slider.dart';

/// Hoja interactiva de Control Remoto Virtual para pantallas externas en transmisión.
class CastRemoteControlSheet extends ConsumerWidget {
  const CastRemoteControlSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CastRemoteControlSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final castState = ref.watch(castServiceProvider);
    final remoteState = ref.watch(remotePlaybackCoordinatorProvider);
    final coordinator = ref.read(remotePlaybackCoordinatorProvider.notifier);
    final castService = ref.read(castServiceProvider.notifier);

    final device = castState.connectedDevice;
    final title = remoteState.mediaTitle ?? castState.currentMediaTitle ?? 'Emisión en directo';

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF141724),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0xFF262D42))),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          const SizedBox(height: 12),
          _buildHeader(context, device, remoteState.syncLatencyMs, () async {
            await castService.disconnect();
            if (context.mounted) Navigator.of(context).pop();
          }),
          const SizedBox(height: 16),
          _buildMediaInfo(title),
          const SizedBox(height: 16),
          _buildScrubbingBar(remoteState, coordinator),
          const SizedBox(height: 16),
          CastTransportControls(
            isPlaying: remoteState.isPlaying,
            isBuffering: remoteState.isBuffering,
            onPlayPause: () => coordinator.togglePlayPause(),
            onSeekBackward: () => coordinator.seekBy(const Duration(seconds: -10)),
            onSeekForward: () => coordinator.seekBy(const Duration(seconds: 10)),
            onStop: () => coordinator.stop(),
          ),
          const SizedBox(height: 16),
          CastVolumeSlider(
            volume: remoteState.volume,
            isMuted: remoteState.isMuted,
            onVolumeChanged: (vol) => coordinator.setVolume(vol),
            onMuteToggled: () => coordinator.setMute(!remoteState.isMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    CastDeviceEntity? device,
    int latencyMs,
    VoidCallback onDisconnect,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              const Icon(Icons.cast_connected_rounded, color: Color(0xFF00FF66), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  device?.name ?? 'Pantalla Conectada',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        CastSyncIndicator(latencyMs: latencyMs),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.link_off_rounded, color: Colors.redAccent, size: 20),
          tooltip: 'Desconectar emisión',
          onPressed: onDisconnect,
        ),
      ],
    );
  }

  Widget _buildMediaInfo(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2032),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF262D42)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.live_tv_rounded, color: Color(0xFF00E5FF), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Transmitiendo ahora',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrubbingBar(
    RemotePlaybackState remoteState,
    RemotePlaybackCoordinator coordinator,
  ) {
    final currentMs = remoteState.currentPosition.inMilliseconds.toDouble();
    final totalMs = remoteState.totalDuration.inMilliseconds.toDouble();
    final hasDuration = totalMs > 0;

    return Column(
      children: [
        SliderTheme(
          data: const SliderThemeData(
            activeTrackColor: Color(0xFF00E5FF),
            inactiveTrackColor: Color(0xFF262D42),
            thumbColor: Color(0xFF00E5FF),
            trackHeight: 3,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
          child: Slider(
            value: hasDuration ? currentMs.clamp(0.0, totalMs) : 0.0,
            min: 0.0,
            max: hasDuration ? totalMs : 1.0,
            onChanged: hasDuration
                ? (val) => coordinator.seek(Duration(milliseconds: val.round()))
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                remoteState.positionFormatted,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                hasDuration ? remoteState.durationFormatted : 'EN VIVO',
                style: TextStyle(
                  color: hasDuration ? Colors.white70 : const Color(0xFF00FF66),
                  fontWeight: hasDuration ? FontWeight.normal : FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
