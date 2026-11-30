import 'package:flutter/material.dart';
import '../../domain/entities/download_item.dart';

/// Tarjeta individual para visualizar y controlar una descarga.
class DownloadItemTile extends StatelessWidget {
  final DownloadItem item;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  const DownloadItemTile({
    super.key,
    required this.item,
    this.onPlay,
    this.onPause,
    this.onResume,
    this.onCancel,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1E2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isExpired ? Colors.redAccent.withValues(alpha: 0.3) : const Color(0xFF262A3B),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPoster(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _buildSubDetails(theme),
                    const SizedBox(height: 6),
                    _buildStatusBadge(theme),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildActionButtons(),
            ],
          ),
          if (item.isDownloading) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: item.progress.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: const Color(0xFF12141D),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${item.downloadedBytesFormatted} / ${item.totalBytesFormatted}',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
                Text(
                  '${item.downloadSpeedFormatted} • ETA ${item.etaFormatted}',
                  style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF00E5FF)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPoster() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 56,
        height: 78,
        color: const Color(0xFF2C3246),
        child: item.posterUrl != null && item.posterUrl!.isNotEmpty
            ? Image.network(
                item.posterUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.movie_rounded, color: Colors.white38),
              )
            : const Icon(Icons.movie_rounded, color: Colors.white38),
      ),
    );
  }

  Widget _buildSubDetails(ThemeData theme) {
    final metaParts = <String>[];
    if (item.mediaType != null) metaParts.add(item.mediaType!.toUpperCase());
    if (item.seasonNumber != null && item.episodeNumber != null) {
      metaParts.add('T${item.seasonNumber}:E${item.episodeNumber}');
    }
    if (item.platform != null) metaParts.add(item.platform!);

    if (metaParts.isEmpty) return const SizedBox.shrink();

    return Text(
      metaParts.join(' • '),
      style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildStatusBadge(ThemeData theme) {
    if (item.isCompleted) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, size: 12, color: Color(0xFF00E5FF)),
                SizedBox(width: 4),
                Text(
                  'DRM AES-CTR',
                  style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            item.totalBytesFormatted,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60),
          ),
        ],
      );
    }

    if (item.isPaused) {
      return Text(
        'Pausado (${item.downloadedBytesFormatted})',
        style: theme.textTheme.bodySmall?.copyWith(color: Colors.orangeAccent),
      );
    }

    if (item.status == DownloadStatus.queued) {
      return Text(
        'En cola de espera...',
        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60),
      );
    }

    if (item.isFailed) {
      return Text(
        item.errorMessage ?? 'Error de descarga',
        style: theme.textTheme.bodySmall?.copyWith(color: Colors.redAccent),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButtons() {
    if (item.canPlay) {
      return IconButton(
        icon: const Icon(Icons.play_circle_fill_rounded, size: 36, color: Color(0xFF00E5FF)),
        onPressed: onPlay,
        tooltip: 'Reproducir offline',
      );
    }

    if (item.isDownloading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.pause_circle_outline_rounded, color: Colors.orangeAccent),
            onPressed: onPause,
            tooltip: 'Pausar',
          ),
          IconButton(
            icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
            onPressed: onCancel,
            tooltip: 'Cancelar',
          ),
        ],
      );
    }

    if (item.canResume) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.play_circle_outline_rounded, color: Color(0xFF00E5FF)),
            onPressed: onResume,
            tooltip: 'Reanudar',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white54),
            onPressed: onDelete,
            tooltip: 'Eliminar',
          ),
        ],
      );
    }

    return IconButton(
      icon: const Icon(Icons.delete_outline_rounded, color: Colors.white54),
      onPressed: onDelete,
      tooltip: 'Eliminar',
    );
  }
}
