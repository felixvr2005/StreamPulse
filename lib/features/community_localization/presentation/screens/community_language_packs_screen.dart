import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/community_language_pack.dart';
import '../providers/community_localization_providers.dart';

class CommunityLanguagePacksScreen extends ConsumerStatefulWidget {
  const CommunityLanguagePacksScreen({super.key});

  @override
  ConsumerState<CommunityLanguagePacksScreen> createState() =>
      _CommunityLanguagePacksScreenState();
}

class _CommunityLanguagePacksScreenState
    extends ConsumerState<CommunityLanguagePacksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isCheckingUpdates = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(communityLocalizationNotifierProvider.notifier).init();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityLocalizationNotifierProvider);
    final notifier = ref.read(communityLocalizationNotifierProvider.notifier);

    final filteredPacks = state.availablePacks.where((pack) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return pack.languageName.toLowerCase().contains(q) ||
          pack.nativeName.toLowerCase().contains(q) ||
          pack.languageCode.toLowerCase().contains(q);
    }).toList();

    CommunityLanguagePack? activePack;
    for (final p in state.availablePacks) {
      if (p.languageCode == state.activeLanguageCode || p.id == state.activeLanguageCode) {
        activePack = p;
        break;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        titleSpacing: 12,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Paquetes de Idioma de la Comunidad',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        actions: [
          IconButton(
            icon: _isCheckingUpdates
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
                  )
                : const Icon(Icons.sync_rounded),
            tooltip: 'Comprobar Actualizaciones',
            onPressed: _isCheckingUpdates ? null : () => _checkForUpdates(notifier),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // Barra de búsqueda
            _buildSearchBar(),
            const SizedBox(height: 16),

            // Tarjeta destacada de Idioma Activo
            if (activePack != null) ...[
              _buildActiveLanguageCard(activePack),
              const SizedBox(height: 20),
            ],

            // Encabezado de la lista
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Catálogo de Traducciones OTA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${filteredPacks.length} disponibles',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Lista de paquetes filtrados
            if (filteredPacks.isEmpty)
              _buildEmptySearchResults()
            else
              ...filteredPacks.map((pack) {
                final isCurrent = pack.languageCode == state.activeLanguageCode ||
                    pack.id == state.activeLanguageCode;
                final isDownloading = state.downloadingPackId == pack.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildPackCard(pack, isCurrent, isDownloading, state.downloadProgress, notifier),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2C2C)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: 'Buscar idioma por nombre o código...',
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: Colors.white54, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildActiveLanguageCard(CommunityLanguagePack pack) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.18),
            const Color(0xFF1E1E1E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Idioma Activo',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                pack.version,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(pack.flagEmoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pack.languageName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pack.nativeName} (${pack.languageCode})',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackCard(
    CommunityLanguagePack pack,
    bool isCurrent,
    bool isDownloading,
    double downloadProgress,
    CommunityLocalizationNotifier notifier,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent ? AppTheme.primary.withValues(alpha: 0.5) : const Color(0xFF2B2B2B),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pack.flagEmoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pack.languageName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(pack),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pack.nativeName} • ${pack.formattedSize} • ${pack.formattedCompletion}',
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (pack.authorOrCommunity.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Fuente: ${pack.authorOrCommunity}',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (isDownloading) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: downloadProgress > 0.0 ? downloadProgress : null,
              backgroundColor: const Color(0xFF2D2D2D),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              minHeight: 4,
            ),
          ] else ...[
            const SizedBox(height: 12),
            _buildPackActions(pack, isCurrent, notifier),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(CommunityLanguagePack pack) {
    String label;
    Color color;

    if (pack.isBuiltIn) {
      label = 'Integrado';
      color = Colors.blueAccent;
    } else if (pack.isInstalled) {
      label = 'Instalado';
      color = Colors.greenAccent;
    } else {
      label = 'Comunidad';
      color = Colors.orangeAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildPackActions(
    CommunityLanguagePack pack,
    bool isCurrent,
    CommunityLocalizationNotifier notifier,
  ) {
    if (isCurrent) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, color: AppTheme.primary, size: 16),
            SizedBox(width: 6),
            Text(
              'En uso',
              style: TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    if (pack.isInstalled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.touch_app_rounded, size: 16),
            label: const Text('Aplicar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => notifier.selectLanguage(pack.languageCode.isNotEmpty ? pack.languageCode : pack.id),
          ),
          if (!pack.isBuiltIn) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
              tooltip: 'Desinstalar paquete',
              onPressed: () => _confirmUninstall(pack, notifier),
            ),
          ],
        ],
      );
    }

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2C2C2C),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.cloud_download_rounded, size: 16, color: AppTheme.primary),
      label: const Text('Descargar OTA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      onPressed: () => notifier.downloadPack(pack),
    );
  }

  Widget _buildEmptySearchResults() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, color: Colors.white38, size: 48),
            SizedBox(height: 12),
            Text(
              'No se encontraron paquetes para esta búsqueda',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkForUpdates(CommunityLocalizationNotifier notifier) async {
    setState(() => _isCheckingUpdates = true);
    final updates = await notifier.checkForUpdates();
    if (!mounted) return;
    setState(() => _isCheckingUpdates = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updates.isEmpty
              ? 'Todos los paquetes de idioma están actualizados.'
              : 'Se encontraron ${updates.length} actualizaciones disponibles.',
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmUninstall(CommunityLanguagePack pack, CommunityLocalizationNotifier notifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text('¿Desinstalar ${pack.languageName}?'),
        content: const Text(
          'El archivo de traducción descargado se eliminará del almacenamiento local.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Desinstalar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await notifier.uninstallPack(pack.id);
    }
  }
}
