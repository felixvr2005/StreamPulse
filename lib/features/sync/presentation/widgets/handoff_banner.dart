import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/header_profile.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../providers/sync_providers.dart';

class HandoffBanner extends ConsumerWidget {
  const HandoffBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handoffAsync = ref.watch(activeHandoffStateProvider);
    final handoff = handoffAsync.asData?.value;

    if (handoff == null) {
      return const SizedBox.shrink();
    }

    final item = handoff.item;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.devices_other_rounded,
              color: Colors.blueAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: Colors.amber, size: 14),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        'Reproduciendo en ${handoff.activeDeviceName}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Segundo exacto: ${item.formattedPosition}',
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              ref.read(cloudSyncServiceProvider).dismissHandoff();
              PlayerLaunchCoordinator.instance.pushPlayerRoute(
                Navigator.of(context),
                MaterialPageRoute<void>(
                  builder: (_) => VideoPlayerScreen(
                    title: item.title,
                    sources: [
                      StreamSource(
                        label: 'Sincronizado Cloud (${handoff.activeDeviceName})',
                        url: item.streamUrl,
                        headerProfile: HeaderProfile.standard,
                      ),
                    ],
                    initialPositionInSeconds: item.positionInSeconds,
                    posterUrl: item.posterUrl,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text(
              'Continuar',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
            tooltip: 'Ocultar aviso',
            onPressed: () {
              ref.read(cloudSyncServiceProvider).dismissHandoff();
            },
          ),
        ],
      ),
    );
  }
}
