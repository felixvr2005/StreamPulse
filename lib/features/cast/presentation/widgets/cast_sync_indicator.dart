import 'package:flutter/material.dart';

/// Indicador visual del estado de sincronización y latencia de control con la pantalla remota.
class CastSyncIndicator extends StatelessWidget {
  final int latencyMs;
  final bool isSynchronized;

  const CastSyncIndicator({
    super.key,
    required this.latencyMs,
    this.isSynchronized = true,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = latencyMs < 80
        ? const Color(0xFF00FF66)
        : latencyMs < 200
            ? const Color(0xFFFFB300)
            : const Color(0xFFFF3B30);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isSynchronized ? 'Sincronizado • ${latencyMs}ms' : 'Reconectando...',
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
