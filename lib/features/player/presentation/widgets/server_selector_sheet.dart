import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/stream_source.dart';

/// Modal flotante para seleccionar servidores espejo y fuentes de streaming (Prompt 10 & 70).
class ServerSelectorSheet extends StatelessWidget {
  final List<StreamSource> sources;
  final int currentIndex;
  final ValueChanged<int> onSelectServer;

  const ServerSelectorSheet({
    super.key,
    required this.sources,
    required this.currentIndex,
    required this.onSelectServer,
  });

  static void show({
    required BuildContext context,
    required List<StreamSource> sources,
    required int currentIndex,
    required ValueChanged<int> onSelectServer,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ServerSelectorSheet(
        sources: sources,
        currentIndex: currentIndex,
        onSelectServer: onSelectServer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.65,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E26),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildTitleBar(),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: sources.length,
                itemBuilder: (context, index) {
                  final source = sources[index];
                  final isSelected = index == currentIndex;
                  return _buildServerTile(context, source, index, isSelected);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitleBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.dns_rounded, color: AppTheme.primary, size: 22),
          const SizedBox(width: 10),
          Text(
            'Servidores Espejo (${sources.length})',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerTile(
    BuildContext context,
    StreamSource source,
    int index,
    bool isSelected,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary : Colors.white12,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          title: Text(
            source.label.isNotEmpty ? source.label : 'Servidor ${index + 1}',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            'Perfil: ${source.headerProfile.name} • ${_extractHost(source.url)}',
            style: const TextStyle(color: Colors.white38, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
          trailing: isSelected
              ? const Icon(Icons.check_circle_rounded, color: AppTheme.primary)
              : const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
          onTap: () {
            Navigator.pop(context);
            if (!isSelected) {
              onSelectServer(index);
            }
          },
        ),
      ),
    );
  }

  static String _extractHost(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.isNotEmpty ? uri.host : url;
    } catch (_) {
      return url;
    }
  }
}
