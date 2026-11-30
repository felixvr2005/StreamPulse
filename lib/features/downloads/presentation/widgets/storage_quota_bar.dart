import 'package:flutter/material.dart';
import '../../domain/entities/storage_quota.dart';

/// Barra visual de cuotas de almacenamiento y estadísticas locales.
class StorageQuotaBar extends StatelessWidget {
  final StorageStats stats;
  final VoidCallback? onPurgeExpired;
  final VoidCallback? onConfigureQuota;

  const StorageQuotaBar({
    super.key,
    required this.stats,
    this.onPurgeExpired,
    this.onConfigureQuota,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = stats.usedRatio;
    final isCritical = stats.isNearFull;
    final isFull = stats.isFull;

    final progressColor = isFull
        ? Colors.redAccent
        : isCritical
            ? Colors.orangeAccent
            : const Color(0xFF00E5FF);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2230),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCritical ? progressColor.withValues(alpha: 0.5) : const Color(0xFF2C3246),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.sd_storage_rounded,
                      size: 20,
                      color: progressColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Almacenamiento Local Seguro',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(ratio * 100).toStringAsFixed(1)}%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: progressColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: const Color(0xFF12151F),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${stats.usedBytesFormatted} usados de ${stats.maxStorageBytesFormatted}',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${stats.freeBytesFormatted} libres',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
          if (stats.expiredCount > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.amberAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${stats.expiredCount} licencia(s) offline expirada(s)',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.amberAccent),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onPurgeExpired != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onPurgeExpired,
                      child: const Text(
                        'Liberar espacio',
                        style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
