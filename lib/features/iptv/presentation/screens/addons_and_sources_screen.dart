import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/iptv_source_entity.dart';
import '../providers/iptv_providers.dart';
import '../providers/iptv_sources_manager_provider.dart';

class AddonsAndSourcesScreen extends ConsumerStatefulWidget {
  const AddonsAndSourcesScreen({super.key});

  @override
  ConsumerState<AddonsAndSourcesScreen> createState() =>
      _AddonsAndSourcesScreenState();
}

class _AddonsAndSourcesScreenState
    extends ConsumerState<AddonsAndSourcesScreen> {
  void _showAddSourceDialog() {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    IptvSourceType selectedType = IptvSourceType.m3u;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Añadir Lista / Addon / Mod',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white60),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Nombre de la Lista o Addon',
                      labelStyle: const TextStyle(color: Colors.white60),
                      hintText: 'Ej. Mi Lista Premium / Torrentio Mod',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.black26,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'URL (M3U / M3U8 / Manifest Stremio)',
                      labelStyle: const TextStyle(color: Colors.white60),
                      hintText: 'https://ejemplo.com/playlist.m3u',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.black26,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tipo de Conexión:',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Lista M3U / IPTV'),
                        selected: selectedType == IptvSourceType.m3u,
                        selectedColor: AppTheme.primary,
                        onSelected: (val) {
                          if (val) setModalState(() => selectedType = IptvSourceType.m3u);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Addon Stremio / Mod'),
                        selected: selectedType == IptvSourceType.stremioAddon,
                        selectedColor: AppTheme.primary,
                        onSelected: (val) {
                          if (val) {
                            setModalState(
                                () => selectedType = IptvSourceType.stremioAddon);
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('FAST / Pluto TV'),
                        selected: selectedType == IptvSourceType.fastPluto,
                        selectedColor: AppTheme.primary,
                        onSelected: (val) {
                          if (val) {
                            setModalState(
                                () => selectedType = IptvSourceType.fastPluto);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final url = urlController.text.trim();
                        if (url.isNotEmpty) {
                          ref.read(iptvSourcesProvider.notifier).addCustomSource(
                                name: nameController.text.trim(),
                                url: url,
                                type: selectedType,
                              );
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('¡Lista o Addon añadido con éxito! Actualizando canales...'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_link),
                      label: const Text(
                        'Conectar e Integrar al Catálogo',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sources = ref.watch(iptvSourcesProvider);
    final channelsAsync = ref.watch(iptvChannelsProvider);
    final totalLoaded = channelsAsync.asData?.value.length ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gestor de Listas M3U & Addons',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              'Conexiones múltiples, EPG y Mods de streaming',
              style: TextStyle(fontSize: 11, color: Colors.white54),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Añadir nueva lista',
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primary),
            onPressed: _showAddSourceDialog,
          ),
          IconButton(
            tooltip: 'Restablecer por defecto',
            icon: const Icon(Icons.restore, color: Colors.white60),
            onPressed: () {
              ref.read(iptvSourcesProvider.notifier).resetToDefaults();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fuentes y Addons restablecidos')),
              );
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Banner informativo de total de canales sincronizados
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.25),
                    const Color(0xFF1E1E1E),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_sync, color: AppTheme.primary, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Catálogo Global Unificado',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$totalLoaded canales en vivo y eventos sincronizados de ${sources.where((s) => s.isEnabled).length} listas activas.',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lista de Fuentes y Addons
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final source = sources[index];
                return _buildSourceTile(source);
              },
              childCount: sources.length,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: _showAddSourceDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Añadir Lista / Addon',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSourceTile(IptvSourceEntity source) {
    IconData icon;
    Color badgeColor;
    String badgeText;

    switch (source.type) {
      case IptvSourceType.m3u:
        icon = Icons.live_tv;
        badgeColor = Colors.blueAccent;
        badgeText = 'M3U';
        break;
      case IptvSourceType.stremioAddon:
        icon = Icons.extension;
        badgeColor = const Color(0xFF8A2BE2);
        badgeText = 'ADDON MOD';
        break;
      case IptvSourceType.fastPluto:
        icon = Icons.movie;
        badgeColor = Colors.amber;
        badgeText = 'FAST';
        break;
      case IptvSourceType.xtreamCodes:
        icon = Icons.dns;
        badgeColor = Colors.teal;
        badgeText = 'XTREAM';
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: source.isEnabled
              ? badgeColor.withValues(alpha: 0.35)
              : Colors.white10,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: source.isEnabled
              ? badgeColor.withValues(alpha: 0.2)
              : Colors.white10,
          child: Icon(icon, color: source.isEnabled ? badgeColor : Colors.white38),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                source.name,
                style: TextStyle(
                  color: source.isEnabled ? Colors.white : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            '${source.description} • ${source.category}',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (source.isCustom)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                onPressed: () {
                  ref.read(iptvSourcesProvider.notifier).removeCustomSource(source.id);
                },
              ),
            Switch(
              value: source.isEnabled,
              activeThumbColor: AppTheme.primary,
              onChanged: (_) {
                ref.read(iptvSourcesProvider.notifier).toggleSource(source.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
