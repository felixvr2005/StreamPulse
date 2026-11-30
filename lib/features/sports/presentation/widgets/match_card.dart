import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../../domain/entities/alternative_signal_entity.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/entities/signal_quality_tier.dart';

class MatchCard extends StatelessWidget {
  final MatchEntity match;

  const MatchCard({super.key, required this.match});

  void _showBroadcastPicker(BuildContext context) {
    if (match.broadcastLinks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay señales de transmisión enlazadas para este partido.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Elegir Transmisión (${match.localTeam} vs ${match.awayTeam})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...match.broadcastLinks.map((source) => _buildBroadcastTile(context, ctx, source)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBroadcastTile(BuildContext context, BuildContext sheetCtx, StreamSource source) {
    return ListTile(
      leading: const Icon(Icons.live_tv, color: AppTheme.primary),
      title: Text(
        source.label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        source.headerProfile.name,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
      trailing: const Icon(Icons.play_arrow, color: Colors.white70),
      onTap: () {
        Navigator.of(sheetCtx).pop();
        final altSignals = match.broadcastLinks.map((s) {
          final tier = SignalQualityTier.fromResolution(label: s.label);
          return AlternativeSignalEntity(
            id: 'alt-${s.url.hashCode}',
            name: s.label,
            streamSource: s,
            tier: tier,
          );
        }).toList();

        PlayerLaunchCoordinator.instance.pushPlayerRoute(
          Navigator.of(context),
          MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              title: '${match.localTeam} vs ${match.awayTeam}',
              sources: [source, ...match.broadcastLinks.where((s) => s != source)],
              logoUrl: match.localBadgeUrl,
              posterUrl: match.localBadgeUrl,
              alternativeSignals: altSignals,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: 290,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: match.isLive
              ? const Color(0xFF00E676).withValues(alpha: 0.5)
              : Colors.white10,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _showBroadcastPicker(context),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Liga e Indicador EN VIVO
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      match.leagueName,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (match.isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E676).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          match.eventStatus?.formattedDisplay != null
                              ? 'EN VIVO • ${match.eventStatus!.formattedDisplay}'
                              : 'EN VIVO',
                          style: const TextStyle(
                            color: Color(0xFF00E676),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                    else
                      Text(
                        match.formattedLocalStartTime,
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                  ],
                ),
                const Spacer(),

                // Equipos y Marcador
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Equipo Local
                    Expanded(
                      child: Column(
                        children: [
                          _buildTeamBadge(match.localBadgeUrl),
                          const SizedBox(height: 6),
                          Text(
                            match.localTeam,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Marcador o VS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        match.score ?? 'VS',
                        style: TextStyle(
                          color: match.isLive ? const Color(0xFF00E676) : Colors.white54,
                          fontSize: match.score != null ? 18 : 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    // Equipo Visitante
                    Expanded(
                      child: Column(
                        children: [
                          _buildTeamBadge(match.awayBadgeUrl),
                          const SizedBox(height: 6),
                          Text(
                            match.awayTeam,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // Contador de señales
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.sensors, size: 14, color: AppTheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${match.broadcastLinks.length} señales disponibles',
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildTeamBadge(String? url) {
    if (url != null && url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        httpHeaders: kIsWeb ? null : const {'User-Agent': 'Mozilla/5.0'},
        width: 38,
        height: 38,
        fit: BoxFit.contain,
        errorWidget: (context, errorUrl, error) =>
            const Icon(Icons.shield, color: Colors.white24, size: 36),
      );
    }
    return const Icon(Icons.shield, color: Colors.white24, size: 36);
  }
}
