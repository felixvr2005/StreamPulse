import 'package:flutter/material.dart';
import '../../domain/entities/p2p_traffic_stats.dart';

/// Velocímetro dual y medidor de eficiencia del enjambre P2P.
class SwarmSpeedometerGauge extends StatelessWidget {
  final P2PTrafficStats stats;
  final bool isSwarmActive;

  const SwarmSpeedometerGauge({
    super.key,
    required this.stats,
    this.isSwarmActive = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF242A3D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme),
          const SizedBox(height: 16),
          _buildSpeedRow(theme),
          const SizedBox(height: 14),
          _buildFooter(theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSwarmActive ? const Color(0xFF00FF66) : Colors.grey,
                  boxShadow: isSwarmActive
                      ? [
                          BoxShadow(
                            color: const Color(0xFF00FF66).withValues(alpha: 0.6),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Enjambre P2P Activo (${stats.activeThreadsCount} Hilos)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF00FF66).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF00FF66).withValues(alpha: 0.4)),
          ),
          child: Text(
            'LAN Offload ${stats.lanOffloadingPercentage}',
            style: const TextStyle(
              color: Color(0xFF00FF66),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeedRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _buildSpeedMetric(
            label: 'Bajada P2P',
            speed: stats.downloadSpeedFormatted,
            color: const Color(0xFF00E5FF),
            icon: Icons.arrow_downward_rounded,
            theme: theme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSpeedMetric(
            label: 'Subida / Siembra',
            speed: stats.uploadSpeedFormatted,
            color: const Color(0xFF00FF66),
            icon: Icons.arrow_upward_rounded,
            theme: theme,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'Total descargado: ${stats.totalDownloadedFormatted}',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Eficiencia: ${stats.efficiencyPercentage}',
            style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF00E5FF)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSpeedMetric({
    required String label,
    required String speed,
    required Color color,
    required IconData icon,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2030),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            speed,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
