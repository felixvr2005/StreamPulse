import 'package:flutter/material.dart';
import '../../domain/entities/peer_node.dart';

/// Tarjeta informativa y de control para un nodo individual del enjambre P2P.
class PeerRosterCard extends StatelessWidget {
  final PeerNode peer;
  final VoidCallback? onToggleConnect;

  const PeerRosterCard({
    super.key,
    required this.peer,
    this.onToggleConnect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latencyColor = _getLatencyColor(peer.latencyMs);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161A28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: peer.isLocalNetwork
              ? const Color(0xFF00FF66).withValues(alpha: 0.35)
              : peer.isConnected
                  ? const Color(0xFF00E5FF).withValues(alpha: 0.25)
                  : const Color(0xFF23293D),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIconBadge(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEndpointRow(theme),
                const SizedBox(height: 6),
                _buildMetricsRow(theme, latencyColor),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildIconBadge() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: peer.isConnected
            ? const Color(0xFF00E5FF).withValues(alpha: 0.12)
            : const Color(0xFF23293D),
        shape: BoxShape.circle,
      ),
      child: Icon(
        peer.isLocalNetwork ? Icons.router_rounded : Icons.hub_rounded,
        size: 20,
        color: peer.isConnected
            ? (peer.isLocalNetwork ? const Color(0xFF00FF66) : const Color(0xFF00E5FF))
            : Colors.white38,
      ),
    );
  }

  Widget _buildEndpointRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            peer.endpoint,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (peer.isLocalNetwork) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF66).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: const Color(0xFF00FF66).withValues(alpha: 0.4),
              ),
            ),
            child: const Text(
              'LAN LOCAL',
              style: TextStyle(
                color: Color(0xFF00FF66),
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricsRow(ThemeData theme, Color latencyColor) {
    return Row(
      children: [
        Icon(Icons.speed_rounded, size: 12, color: latencyColor),
        const SizedBox(width: 4),
        Text(
          peer.latencyFormatted,
          style: theme.textTheme.bodySmall?.copyWith(
            color: latencyColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        const Icon(Icons.arrow_downward_rounded, size: 12, color: Color(0xFF00E5FF)),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            peer.downloadSpeedFormatted,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.arrow_upward_rounded, size: 12, color: Color(0xFF00FF66)),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            peer.uploadSpeedFormatted,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    return IconButton(
      icon: Icon(
        peer.isConnected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
        color: peer.isConnected ? const Color(0xFF00E5FF) : Colors.white30,
        size: 22,
      ),
      tooltip: peer.isConnected ? 'Desconectar nodo' : 'Conectar nodo',
      onPressed: onToggleConnect,
    );
  }

  Color _getLatencyColor(double latencyMs) {
    if (latencyMs <= 30.0) return const Color(0xFF00FF66);
    if (latencyMs <= 90.0) return const Color(0xFF00E5FF);
    if (latencyMs <= 200.0) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}
