import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/tokens/app_colors.dart';
import '../../../../../core/theme/tokens/app_radii.dart';
import '../../../../../core/theme/tokens/app_typography.dart';
import '../../../../cast/data/services/cast_service.dart';
import '../../../../cast/presentation/widgets/cast_dialog.dart';
import '../../../../cast/presentation/widgets/cast_remote_control_sheet.dart';
import '../../../../community_localization/presentation/screens/community_language_packs_screen.dart';
import '../../../../community_localization/presentation/widgets/community_language_selector_sheet.dart';
import '../../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../../extensions/presentation/screens/addons_hub_screen.dart';
import '../../../../extensions/presentation/screens/scraping_playground_screen.dart';
import '../../../../iptv/presentation/screens/addons_and_sources_screen.dart';
import '../../../../iptv/presentation/screens/channel_catalog_screen.dart';
import '../../../../metadata_language/presentation/widgets/metadata_language_selector_sheet.dart';
import '../../../../player/presentation/widgets/media_language_preferences_sheet.dart';
import '../../../../p2p/presentation/screens/p2p_network_screen.dart';
import '../../../../personalization/presentation/widgets/app_personalization_sheet.dart';
import '../../../../sports/presentation/screens/match_center_screen.dart';
import '../../../../sports/presentation/screens/paddock_screen.dart';
import '../../../../theme/presentation/providers/theme_providers.dart';
import '../../../../vod/domain/entities/platform_badge.dart';
import '../../../../vod/presentation/screens/platform_hub_screen.dart';
import '../accent_selector/neon_accent_selector.dart';

/// Ítem ejecutable en la barra de comandos Linear
class CommandBarItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final String category;
  final VoidCallback onSelect;

  const CommandBarItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor,
    required this.category,
    required this.onSelect,
  });
}

/// Linear-style Speed / Command Bar (`Cmd+K` / `Ctrl+K` / 1-Tap)
class LinearCommandBar extends ConsumerStatefulWidget {
  const LinearCommandBar({super.key});

  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar barra de comandos',
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (ctx, anim1, anim2) => const LinearCommandBar(),
    );
  }

  @override
  ConsumerState<LinearCommandBar> createState() => _LinearCommandBarState();
}

class _LinearCommandBarState extends ConsumerState<LinearCommandBar> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() => _selectedIndex = 0));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<CommandBarItem> _buildCommands(BuildContext context, Color accentColor) {
    return [
      CommandBarItem(
        title: 'Ver Canales de Televisión',
        subtitle: 'Catálogo de emisiones IPTV en directo',
        icon: Icons.live_tv_rounded,
        iconColor: accentColor,
        category: 'Navegación Rápida',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ChannelCatalogScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Match Center (Fútbol en Vivo)',
        subtitle: 'Marcadores, directos y alineaciones',
        icon: Icons.sports_soccer_rounded,
        iconColor: Colors.greenAccent,
        category: 'Navegación Rápida',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MatchCenterScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Motorsport Hub (F1 & MotoGP)',
        subtitle: 'Paddock, onboards y telemetría en tiempo real',
        icon: Icons.sports_motorsports_rounded,
        iconColor: Colors.orangeAccent,
        category: 'Navegación Rápida',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PaddockScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Catálogo VOD (Películas & Series)',
        subtitle: 'Netflix, Prime Video, HBO Max, Crunchyroll y Disney+',
        icon: Icons.movie_filter_rounded,
        iconColor: const Color(0xFFE50914),
        category: 'Navegación Rápida',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const PlatformHubScreen(platform: PlatformBadge.netflix),
            ),
          );
        },
      ),
      CommandBarItem(
        title: 'Disney+ (Marvel, Star Wars, Pixar)',
        subtitle: 'The Mandalorian, Loki, Andor, Avatar, Star y clásicos',
        icon: Icons.auto_awesome_rounded,
        iconColor: const Color(0xFF113CCF),
        category: 'Navegación Rápida',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const PlatformHubScreen(platform: PlatformBadge.disneyPlus),
            ),
          );
        },
      ),
      CommandBarItem(
        title: 'Descargas Offline & DRM',
        subtitle: 'Almacenamiento seguro y reproducción sin conexión',
        icon: Icons.download_for_offline_rounded,
        iconColor: AppColors.neonCyan,
        category: 'Herramientas',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DownloadsScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Red P2P & Enjambre',
        subtitle: 'Enrutamiento de nodos y limitador de ancho de banda',
        icon: Icons.hub_rounded,
        iconColor: AppColors.neonMint,
        category: 'Herramientas',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const P2PNetworkScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Transmitir a Pantalla / Control Remoto TV',
        subtitle: 'Google Cast, Apple AirPlay, DLNA y Smart TVs',
        icon: Icons.cast_connected_rounded,
        iconColor: accentColor,
        category: 'Transmisión',
        onSelect: () {
          Navigator.of(context).pop();
          final castService = ref.read(castServiceProvider);
          if (castService.connectedDevice != null) {
            CastRemoteControlSheet.show(context);
          } else {
            CastDialog.show(context);
          }
        },
      ),
      CommandBarItem(
        title: 'Personalización Completa de la App',
        subtitle: 'Acentos, OLED pure black, densidad, pistas de audio y sincronización',
        icon: Icons.tune_rounded,
        iconColor: const Color(0xFFFF007F),
        category: 'Diseño',
        onSelect: () {
          Navigator.of(context).pop();
          AppPersonalizationSheet.show(context);
        },
      ),
      CommandBarItem(
        title: 'Acentos Neón (Personalizar Interfaz)',
        subtitle: 'Cyan, Menta, Morado, Amarillo Racing (Arc Browser)',
        icon: Icons.palette_rounded,
        iconColor: accentColor,
        category: 'Diseño',
        onSelect: () {
          Navigator.of(context).pop();
          NeonAccentSelector.show(context);
        },
      ),
      CommandBarItem(
        title: 'Idioma de Metadatos & Sinopsis',
        subtitle: 'Español, Inglés, Francés, Alemán, Italiano, Portugués (TMDB)',
        icon: Icons.translate_rounded,
        iconColor: accentColor,
        category: 'Diseño',
        onSelect: () {
          Navigator.of(context).pop();
          MetadataLanguageSelectorSheet.show(context);
        },
      ),
      CommandBarItem(
        title: 'Idioma de Audio y Subtítulos Automáticos',
        subtitle: 'Español de España (Castellano), V.O., anime y política de subtítulos',
        icon: Icons.record_voice_over_rounded,
        iconColor: const Color(0xFF00FFA3),
        category: 'Reproductor',
        onSelect: () {
          Navigator.of(context).pop();
          MediaLanguagePreferencesSheet.show(context);
        },
      ),
      CommandBarItem(
        title: 'Traducciones Comunitarias (OTA)',
        subtitle: 'Paquetes de idioma JSON/YAML, Weblate, Crowdin y descargas al vuelo',
        icon: Icons.language_rounded,
        iconColor: accentColor,
        category: 'Diseño',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CommunityLanguagePacksScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Seleccionar Idioma de Interfaz (1-Tap)',
        subtitle: 'Cambiar al vuelo el idioma activo del sistema',
        icon: Icons.g_translate_rounded,
        iconColor: AppColors.neonMint,
        category: 'Diseño',
        onSelect: () {
          Navigator.of(context).pop();
          CommunityLanguageSelectorSheet.show(context);
        },
      ),
      CommandBarItem(
        title: 'Addon Hub (Extensiones Sandbox)',
        subtitle: 'Instalación y gestión de plugins comunitarios',
        icon: Icons.extension_rounded,
        iconColor: Colors.tealAccent,
        category: 'Extensiones',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddonsHubScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Sandbox de Scraping (Playground)',
        subtitle: 'Entorno aislado para probar scripts de extracción',
        icon: Icons.terminal_rounded,
        iconColor: Colors.amberAccent,
        category: 'Extensiones',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ScrapingPlaygroundScreen()),
          );
        },
      ),
      CommandBarItem(
        title: 'Gestor de Listas M3U & Fuentes',
        subtitle: 'Añadir o renovar listas remotas y EPG',
        icon: Icons.playlist_add_check_circle_rounded,
        iconColor: Colors.purpleAccent,
        category: 'Ajustes',
        onSelect: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddonsAndSourcesScreen()),
          );
        },
      ),
    ];
  }

  List<CommandBarItem> _filterCommands(List<CommandBarItem> all) {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return all;

    return all.where((item) {
      final inTitle = item.title.toLowerCase().contains(query);
      final inSubtitle = item.subtitle.toLowerCase().contains(query);
      final inCategory = item.category.toLowerCase().contains(query);
      return inTitle || inSubtitle || inCategory;
    }).toList();
  }

  void _handleKeyEvent(KeyEvent event, List<CommandBarItem> filtered) {
    if (event is! KeyDownEvent || filtered.isEmpty) return;

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _selectedIndex = (_selectedIndex + 1) % filtered.length);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() => _selectedIndex = (_selectedIndex - 1 + filtered.length) % filtered.length);
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      filtered[_selectedIndex.clamp(0, filtered.length - 1)].onSelect();
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeConfig = ref.watch(themeConfigProvider);
    final accentColor = themeConfig.neonAccent.color;
    final allCommands = _buildCommands(context, accentColor);
    final filtered = _filterCommands(allCommands);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final barWidth = screenWidth > 640 ? 580.0 : (screenWidth - 32.0);

    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (e) => _handleKeyEvent(e, filtered),
      autofocus: true,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ConcentricRadii.xl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24.0, sigmaY: 24.0),
              child: Container(
                width: barWidth,
                constraints: const BoxConstraints(maxHeight: 520),
                decoration: BoxDecoration(
                  color: AppColors.surface3.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(ConcentricRadii.xl),
                  border: Border.all(color: AppColors.borderHover, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.60),
                      blurRadius: 36,
                      offset: const Offset(0, 16),
                    ),
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.08),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Campo de búsqueda con estilo Linear
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded, color: accentColor, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              autofocus: true,
                              style: AppTypography.titleLarge.copyWith(fontSize: 16),
                              cursorColor: accentColor,
                              decoration: const InputDecoration(
                                hintText: 'Escribe un comando o busca contenido...',
                                hintStyle: AppTypography.bodyMedium,
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(ConcentricRadii.xs),
                              border: Border.all(color: AppColors.borderSubtle, width: 1),
                            ),
                            child: const Text('ESC', style: AppTypography.labelSmall),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),

                    // Lista de resultados
                    Flexible(
                      child: filtered.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.search_off_rounded, color: AppColors.textTertiary, size: 36),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No se encontraron comandos para "${_searchCtrl.text}"',
                                    style: AppTypography.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: filtered.length,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                final isSelected = index == _selectedIndex;

                                return InkWell(
                                  onTap: item.onSelect,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accentColor.withValues(alpha: 0.12)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(
                                        ConcentricRadii.inner(ConcentricRadii.xl, 8),
                                      ),
                                      border: Border.all(
                                        color: isSelected
                                            ? accentColor.withValues(alpha: 0.35)
                                            : Colors.transparent,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: (item.iconColor ?? accentColor).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(ConcentricRadii.sm),
                                          ),
                                          child: Icon(
                                            item.icon,
                                            size: 18,
                                            color: item.iconColor ?? accentColor,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                style: AppTypography.titleMedium.copyWith(
                                                  color: isSelected
                                                      ? AppColors.textPrimary
                                                      : AppColors.textSecondary,
                                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                                ),
                                              ),
                                              Text(
                                                item.subtitle,
                                                style: AppTypography.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(ConcentricRadii.xs),
                                          ),
                                          child: Text(
                                            item.category,
                                            style: AppTypography.labelSmall.copyWith(
                                              color: AppColors.textTertiary,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
