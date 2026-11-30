import 'package:flutter/material.dart';
import '../../domain/entities/scraping_execution_result.dart';
import '../../domain/entities/scraping_execution_status.dart';

/// Tarjeta de telemetría en tiempo real de la ejecución en sandbox
class ScrapingTelemetryCard extends StatelessWidget {
  final ScrapingExecutionResult? result;
  final bool isExecuting;

  const ScrapingTelemetryCard({
    super.key,
    this.result,
    this.isExecuting = false,
  });

  @override
  Widget build(BuildContext context) {
    final status = isExecuting
        ? ScrapingExecutionStatus.running
        : (result?.status ?? ScrapingExecutionStatus.idle);

    final statusColor = _resolveStatusColor(status);

    return Card(
      key: const Key('scraping_telemetry_card'),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withValues(alpha: 0.4), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.speed, size: 20, color: statusColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Telemetría',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(context, status, statusColor),
              ],
            ),
            const SizedBox(height: 12),
            _buildMetricsWrap(context),
            if (result?.errorMessage != null) ...[
              const SizedBox(height: 10),
              _buildErrorBanner(context, result!.errorMessage!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, ScrapingExecutionStatus status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        status.name,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildMetricsWrap(BuildContext context) {
    final timeMs = result?.executionTimeMs ?? 0;
    final memoryBytes = result?.memoryEstimateBytes ?? 0;
    final recordsCount = result?.extractedRecords.length ?? 0;

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildMetricItem(context, Icons.timer_outlined, '$timeMs ms', 'Tiempo CPU'),
        _buildMetricItem(
          context,
          Icons.memory_outlined,
          '${(memoryBytes / 1024).toStringAsFixed(1)} KB',
          'Memoria',
        ),
        _buildMetricItem(
          context,
          Icons.data_object_outlined,
          '$recordsCount',
          'Registros',
        ),
      ],
    );
  }

  Widget _buildMetricItem(BuildContext context, IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey[400], fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red[300]),
            ),
          ),
        ],
      ),
    );
  }

  Color _resolveStatusColor(ScrapingExecutionStatus status) {
    switch (status) {
      case ScrapingExecutionStatus.completed:
        return Colors.green;
      case ScrapingExecutionStatus.timeoutKilled:
        return Colors.orange;
      case ScrapingExecutionStatus.memoryLimitExceeded:
      case ScrapingExecutionStatus.blockedSsrf:
      case ScrapingExecutionStatus.executionError:
        return Colors.red;
      case ScrapingExecutionStatus.running:
        return Colors.blue;
      case ScrapingExecutionStatus.idle:
        return Colors.grey;
    }
  }
}
