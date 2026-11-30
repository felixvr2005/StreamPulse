import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../downloads/domain/entities/download_item.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';

/// Botón interactivo y reactivo para encolar y gestionar descargas offline (Prompt 89).
/// Se adapta a modo compacto (icono individual) o expandido (con etiqueta de texto).
class MediaDownloadActionButton extends ConsumerWidget {
  final String id;
  final String url;
  final String title;
  final String? posterUrl;
  final String? mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final bool isCompact;
  final VoidCallback? onDownloadStarted;
  final VoidCallback? onTap;

  const MediaDownloadActionButton({
    super.key,
    required this.id,
    required this.url,
    required this.title,
    this.posterUrl,
    this.mediaType,
    this.seasonNumber,
    this.episodeNumber,
    this.isCompact = false,
    this.onDownloadStarted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsState = ref.watch(downloadsNotifierProvider);
    final notifier = ref.read(downloadsNotifierProvider.notifier);

    // Búsqueda del ítem por ID o por URL
    final downloadItem = downloadsState.downloads.cast<DownloadItem?>().firstWhere(
          (d) => d != null && (d.id == id || d.url == url),
          orElse: () => null,
        );

    final status = downloadItem?.status ?? DownloadStatus.idle;

    switch (status) {
      case DownloadStatus.downloading:
      case DownloadStatus.queued:
        return _buildDownloading(context, downloadItem, notifier);

      case DownloadStatus.completed:
        return _buildCompleted(context, downloadItem, notifier);

      case DownloadStatus.paused:
        return _buildPaused(context, downloadItem, notifier);

      case DownloadStatus.failed:
        return _buildFailed(context, downloadItem, notifier);

      case DownloadStatus.cancelled:
      case DownloadStatus.idle:
        return _buildIdle(context, notifier);
    }
  }

  Widget _buildIdle(BuildContext context, DownloadsNotifier notifier) {
    void handleTap() {
      final item = DownloadItem(
        id: id,
        url: url,
        title: title,
        posterUrl: posterUrl,
        mediaType: mediaType,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
        status: DownloadStatus.queued,
      );
      notifier.enqueueDownload(item);
      onDownloadStarted?.call();
    }

    if (isCompact) {
      return IconButton(
        icon: const Icon(Icons.download_rounded, color: Colors.white70),
        tooltip: 'Descargar',
        onPressed: handleTap,
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: const Icon(Icons.download_rounded, color: Color(0xFF00F0FF), size: 20),
      label: const Text(
        'Descargar',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      onPressed: handleTap,
    );
  }

  Widget _buildDownloading(
    BuildContext context,
    DownloadItem? item,
    DownloadsNotifier notifier,
  ) {
    final progress = item?.progress ?? 0.0;
    final percentText = '${(progress * 100).toInt()}%';

    if (isCompact) {
      return Tooltip(
        message: 'Descargando: $percentText (Toca para pausar)',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => notifier.pauseDownload(id),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: 24,
              height: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress > 0 ? progress : null,
                    strokeWidth: 2.5,
                    color: const Color(0xFF00F0FF),
                  ),
                  const Icon(Icons.pause, size: 12, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF00F0FF),
        side: const BorderSide(color: Color(0xFF00F0FF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          value: progress > 0 ? progress : null,
          strokeWidth: 2,
          color: const Color(0xFF00F0FF),
        ),
      ),
      label: Text(
        percentText,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      onPressed: () => notifier.pauseDownload(id),
    );
  }

  Widget _buildCompleted(
    BuildContext context,
    DownloadItem? item,
    DownloadsNotifier notifier,
  ) {
    if (isCompact) {
      return Tooltip(
        message: 'Descargado (Listo para ver offline)',
        child: IconButton(
          icon: const Icon(Icons.download_done_rounded, color: Color(0xFF00FFA3)),
          onPressed: onTap,
        ),
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF00FFA3),
        side: const BorderSide(color: Color(0xFF00FFA3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: const Icon(Icons.download_done_rounded, color: Color(0xFF00FFA3), size: 20),
      label: const Text(
        'Descargado',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      onPressed: onTap,
    );
  }

  Widget _buildPaused(
    BuildContext context,
    DownloadItem? item,
    DownloadsNotifier notifier,
  ) {
    void handleResume() => notifier.resumeDownload(id);

    if (isCompact) {
      return IconButton(
        icon: const Icon(Icons.pause_circle_outline_rounded, color: Colors.amberAccent),
        tooltip: 'Reanudar descarga',
        onPressed: handleResume,
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.amberAccent,
        side: const BorderSide(color: Colors.amberAccent),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: const Icon(Icons.pause_circle_outline_rounded, color: Colors.amberAccent, size: 20),
      label: const Text(
        'Reanudar',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      onPressed: handleResume,
    );
  }

  Widget _buildFailed(
    BuildContext context,
    DownloadItem? item,
    DownloadsNotifier notifier,
  ) {
    void handleRetry() => notifier.resumeDownload(id);

    if (isCompact) {
      return IconButton(
        icon: const Icon(Icons.refresh_rounded, color: Colors.redAccent),
        tooltip: 'Reintentar descarga',
        onPressed: handleRetry,
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.redAccent,
        side: const BorderSide(color: Colors.redAccent),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: const Icon(Icons.refresh_rounded, color: Colors.redAccent, size: 20),
      label: const Text(
        'Reintentar',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      onPressed: handleRetry,
    );
  }
}
