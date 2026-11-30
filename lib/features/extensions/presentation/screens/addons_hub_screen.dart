import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/addon_entity.dart';
import '../../domain/entities/addon_manifest.dart';
import '../providers/extension_providers.dart';
import '../widgets/addon_permissions_dialog.dart';
import '../widgets/install_addon_dialog.dart';
import 'scraping_playground_screen.dart';

/// Pantalla Oficial de Gestión de Extensiones (Addon Hub)
/// Arquitectura modular aislada en Sandbox para instalar complementos
/// de subtítulos automáticos (OpenSubtitles), anime (Kitsu), catálogos y streams en 1 clic.
class AddonsHubScreen extends ConsumerStatefulWidget {
  const AddonsHubScreen({super.key});

  @override
  ConsumerState<AddonsHubScreen> createState() => _AddonsHubScreenState();
}

class _AddonsHubScreenState extends ConsumerState<AddonsHubScreen> {
  String _selectedCategory = 'Todos';

  void _showInstallUrlDialog() {
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController();
    bool isFetching = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.add_link_rounded, color: AppTheme.primary, size: 22),
                SizedBox(width: 8),
                Text(
                  'Instalar Addon por URL',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Introduce la URL del manifiesto del complemento (compatible con Stremio v3 y custom extensions):',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'https://ejemplo.com/manifest.json',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                    filled: true,
                    fillColor: Colors.black26,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                if (isFetching) ...[
                  const SizedBox(height: 14),
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar', style: TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                onPressed: isFetching
                    ? null
                    : () async {
                        final url = controller.text.trim();
                        if (url.isEmpty) return;

                        setDialogState(() => isFetching = true);
                        try {
                          final notifier = ref.read(installedAddonsProvider.notifier);
                          await notifier.installFromUrl(url);
                          if (!mounted) return;
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Complemento instalado y activado en el Sandbox con éxito.'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          setDialogState(() => isFetching = false);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Error al instalar el addon: $e'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                child: const Text('Instalar', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openPermissionsDialog(AddonEntity addon) {
    showDialog(
      context: context,
      builder: (_) => AddonPermissionsDialog(
        addon: addon,
        onPermissionsChanged: (newPerms) {
          ref.read(installedAddonsProvider.notifier).updatePermissions(addon.id, newPerms);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Permisos de "${addon.manifest.name}" actualizados.'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _show1ClickInstallConfirm(AddonManifest manifest) {
    showDialog(
      context: context,
      builder: (_) => InstallAddonDialog(
        manifest: manifest,
        onConfirmInstall: (grantedPermissions) async {
          final notifier = ref.read(installedAddonsProvider.notifier);
          await notifier.installAddon(manifest, permissions: grantedPermissions);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡"${manifest.name}" instalado y activado en 1 clic!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final installedAsync = ref.watch(installedAddonsProvider);
    final storeAsync = ref.watch(storeAddonsProvider);

    final installedList = installedAsync.asData?.value ?? [];
    final storeList = storeAsync.asData?.value ?? [];

    // Filtrar por categoría seleccionada
    final filteredInstalled = installedList.where((a) {
      if (_selectedCategory == 'Todos') return true;
      return a.manifest.category.toLowerCase() == _selectedCategory.toLowerCase();
    }).toList();

    final filteredStore = storeList.where((m) {
      if (_selectedCategory == 'Todos') return true;
      return m.category.toLowerCase() == _selectedCategory.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        top: false,
        bottom: true,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Barra de Navegación Oficial
            SliverAppBar(
              backgroundColor: const Color(0xFF121212),
              pinned: true,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                tooltip: 'Volver',
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gestor de Extensiones',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Sandbox Modular • Subtítulos, Anime y Fuentes',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Sandbox Playground (Devs)',
                  icon: const Icon(Icons.terminal_rounded, size: 20, color: Colors.orangeAccent),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ScrapingPlaygroundScreen(),
                      ),
                    );
                  },
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: _showInstallUrlDialog,
                  icon: const Icon(Icons.add_link_rounded, size: 18, color: Colors.blueAccent),
                  label: const Text('URL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 4),
              ],
            ),

            // 2. Banner de Información de Seguridad Sandbox
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blueAccent.withValues(alpha: 0.15),
                      const Color(0xFF1A1A1A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: Colors.blueAccent, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Arquitectura Aislada en Sandbox',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Cada complemento opera con permisos restringidos. Ningún fallo o lentitud externa afecta la estabilidad de la app.',
                            style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.25),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Píldoras de Filtro por Categorías
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildCategoryPill('Todos'),
                    _buildCategoryPill('Subtítulos'),
                    _buildCategoryPill('Anime'),
                    _buildCategoryPill('Catálogos'),
                    _buildCategoryPill('Fuentes de Vídeo'),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            // 4. Sección 1: Complementos Instalados
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Complementos Instalados (${filteredInstalled.length})',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            if (filteredInstalled.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No hay complementos instalados en esta categoría.',
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final addon = filteredInstalled[index];
                      return _buildInstalledAddonCard(addon);
                    },
                    childCount: filteredInstalled.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // 5. Sección 2: Tienda Oficial de Addons (Instalación en 1 Clic)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Tienda Oficial de Complementos (1 Clic)',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final storeManifest = filteredStore[index];
                    final isInstalled = installedList.any((a) => a.id == storeManifest.id);
                    return _buildStoreAddonCard(storeManifest, isInstalled: isInstalled);
                  },
                  childCount: filteredStore.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPill(String category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        label: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 11,
          ),
        ),
        selected: isSelected,
        selectedColor: AppTheme.primary,
        backgroundColor: Colors.white.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isSelected ? AppTheme.primary : Colors.white12),
        ),
        onSelected: (_) {
          setState(() => _selectedCategory = category);
        },
      ),
    );
  }

  Widget _buildInstalledAddonCard(AddonEntity addon) {
    final manifest = addon.manifest;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: addon.isEnabled ? Colors.white12 : Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  manifest.category == 'Subtítulos'
                      ? Icons.subtitles_rounded
                      : (manifest.category == 'Anime' ? Icons.animation_rounded : Icons.extension_rounded),
                  color: addon.isEnabled ? Colors.greenAccent : Colors.white38,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            manifest.name,
                            style: TextStyle(
                              color: addon.isEnabled ? Colors.white : Colors.white54,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (manifest.isOfficial) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'OFICIAL',
                              style: TextStyle(color: Colors.blueAccent, fontSize: 8, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v${manifest.version} • ${manifest.category}',
                      style: const TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Switch(
                value: addon.isEnabled,
                activeThumbColor: Colors.greenAccent,
                onChanged: (val) {
                  ref.read(installedAddonsProvider.notifier).toggleAddon(addon.id, val);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            manifest.description,
            style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.25),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          // Barra de Acciones del Addon: Permisos & Desinstalar
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () => _openPermissionsDialog(addon),
                icon: const Icon(Icons.security_rounded, size: 14, color: Colors.blueAccent),
                label: Text(
                  'Permisos (${addon.grantedPermissions.length})',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                tooltip: 'Desinstalar complemento',
                onPressed: () async {
                  await ref.read(installedAddonsProvider.notifier).uninstallAddon(addon.id);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Complemento "${manifest.name}" desinstalado.')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoreAddonCard(AddonManifest manifest, {required bool isInstalled}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: Icon(
              manifest.category == 'Subtítulos'
                  ? Icons.subtitles_rounded
                  : (manifest.category == 'Anime' ? Icons.animation_rounded : Icons.extension_rounded),
              color: AppTheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        manifest.name,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (manifest.isOfficial) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'OFICIAL',
                          style: TextStyle(color: Colors.blueAccent, fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  manifest.description,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isInstalled)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 14),
                  SizedBox(width: 4),
                  Text('Listo', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 2,
              ),
              onPressed: () => _show1ClickInstallConfirm(manifest),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, size: 14),
                  SizedBox(width: 2),
                  Text('1 Clic', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
