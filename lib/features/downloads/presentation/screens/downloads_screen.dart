import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/download_item.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../providers/downloads_providers.dart';
import '../widgets/download_item_tile.dart';
import '../widgets/offline_empty_state.dart';
import '../widgets/storage_quota_bar.dart';

enum _DownloadFilter { all, completed, inProgress }

/// Pantalla principal de gestión de descargas offline y almacenamiento seguro.
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  _DownloadFilter _selectedFilter = _DownloadFilter.all;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(downloadsNotifierProvider);
    final notifier = ref.read(downloadsNotifierProvider.notifier);
    final theme = Theme.of(context);

    final filteredItems = _filterItems(state.downloads);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1019),
      appBar: AppBar(
        title: const Text('Descargas Offline & Seguridad'),
        backgroundColor: const Color(0xFF131722),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustar cuota de almacenamiento',
            onPressed: () => _showQuotaSettingsDialog(context),
          ),
          if (state.storageStats.expiredCount > 0)
            IconButton(
              icon: const Icon(Icons.auto_delete_outlined, color: Colors.amberAccent),
              tooltip: 'Purgar licencias caducadas',
              onPressed: () => _purgeExpired(context),
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
          : Column(
              children: [
                StorageQuotaBar(
                  stats: state.storageStats,
                  onPurgeExpired: () => _purgeExpired(context),
                  onConfigureQuota: () => _showQuotaSettingsDialog(context),
                ),
                _buildFilterChips(theme),
                const SizedBox(height: 8),
                Expanded(
                  child: filteredItems.isEmpty
                      ? const OfflineEmptyState()
                      : ListView.builder(
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return DownloadItemTile(
                              key: ValueKey(item.id),
                              item: item,
                              onPlay: () => _playOfflineItem(context, item),
                              onPause: () => notifier.pauseDownload(item.id),
                              onResume: () => notifier.resumeDownload(item.id),
                              onCancel: () => notifier.cancelDownload(item.id),
                              onDelete: () => notifier.deleteDownload(item.id),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterChips(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip('Todas', _DownloadFilter.all),
            const SizedBox(width: 8),
            _buildChip('Descargadas', _DownloadFilter.completed),
            const SizedBox(width: 8),
            _buildChip('En curso', _DownloadFilter.inProgress),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, _DownloadFilter filter) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.black : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFF00E5FF),
      backgroundColor: const Color(0xFF1B1E2B),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = filter;
          });
        }
      },
    );
  }

  List<DownloadItem> _filterItems(List<DownloadItem> items) {
    switch (_selectedFilter) {
      case _DownloadFilter.all:
        return items;
      case _DownloadFilter.completed:
        return items.where((it) => it.isCompleted).toList();
      case _DownloadFilter.inProgress:
        return items.where((it) => !it.isCompleted).toList();
    }
  }

  Future<void> _playOfflineItem(BuildContext context, DownloadItem item) async {
    try {
      await PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
        Navigator.of(context),
        () async {
          final playbackUrl = await ref.read(downloadsNotifierProvider.notifier).getPlaybackUrl(item);
          if (!context.mounted) return null;
          return MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              title: item.title,
              sources: [
                StreamSource(
                  label: 'Offline Loopback (DRM AES-CTR)',
                  url: playbackUrl,
                ),
              ],
              posterUrl: item.posterUrl,
            ),
          );
        },
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al inicializar streaming offline: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _purgeExpired(BuildContext context) async {
    final count = await ref.read(downloadsNotifierProvider.notifier).purgeExpired();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Se purgaron $count descargas con licencias vencidas'
              : 'No hay descargas vencidas pendientes de purga',
        ),
        backgroundColor: const Color(0xFF00E5FF),
      ),
    );
  }

  Future<void> _showQuotaSettingsDialog(BuildContext context) async {
    final currentConfig = ref.read(downloadsNotifierProvider).quotaConfig;
    final options = [
      {'label': '5 GB', 'bytes': 5 * 1024 * 1024 * 1024},
      {'label': '10 GB (Recomendado)', 'bytes': 10 * 1024 * 1024 * 1024},
      {'label': '25 GB', 'bytes': 25 * 1024 * 1024 * 1024},
      {'label': '50 GB', 'bytes': 50 * 1024 * 1024 * 1024},
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B1E2B),
          title: const Text('Límite de Almacenamiento Offline', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((opt) {
              final bytes = opt['bytes'] as int;
              final label = opt['label'] as String;
              final isCurrent = currentConfig.maxStorageBytes == bytes;

              return ListTile(
                title: Text(label, style: const TextStyle(color: Colors.white)),
                leading: Icon(
                  isCurrent ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: isCurrent ? const Color(0xFF00E5FF) : Colors.white54,
                ),
                trailing: isCurrent ? const Icon(Icons.check, color: Color(0xFF00E5FF)) : null,
                onTap: () {
                  ref.read(downloadsNotifierProvider.notifier).updateQuotaConfig(
                        currentConfig.copyWith(maxStorageBytes: bytes),
                      );
                  Navigator.of(dialogCtx).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cerrar', style: TextStyle(color: Color(0xFF00E5FF))),
            ),
          ],
        );
      },
    );
  }
}
