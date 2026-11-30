import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/services/background_sync_service.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/theme/tokens/app_colors.dart';
import '../../../../ai_core/presentation/providers/ai_controller_provider.dart';
import '../../../../ai_core/presentation/screens/ai_control_center_screen.dart';
import '../../../../backup/data/services/backup_service.dart';
import '../../../../cast/data/services/cast_service.dart';
import '../../../../cast/presentation/widgets/cast_dialog.dart';
import '../../../../cast/presentation/widgets/cast_remote_control_sheet.dart';
import '../../../../community_localization/presentation/providers/community_localization_providers.dart';
import '../../../../community_localization/presentation/screens/community_language_packs_screen.dart';
import '../../../../diagnostics/presentation/screens/debug_console_screen.dart';
import '../../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../../extensions/presentation/screens/addons_hub_screen.dart';
import '../../../../iptv/presentation/screens/addons_and_sources_screen.dart';
import '../../../../iptv/presentation/screens/channel_catalog_screen.dart';
import '../../../../metadata_language/presentation/providers/metadata_language_providers.dart';
import '../../../../metadata_language/presentation/widgets/metadata_language_selector_sheet.dart';
import '../../../../p2p/presentation/screens/p2p_network_screen.dart';
import '../../../../personalization/presentation/widgets/app_personalization_sheet.dart';
import '../../../../profiles/presentation/providers/profile_providers.dart';
import '../../../../sports/presentation/screens/match_center_screen.dart';
import '../../../../sports/presentation/screens/paddock_screen.dart';
import '../../../../sync/presentation/widgets/cloud_sync_dialog.dart';
import '../../../../theme/presentation/providers/theme_providers.dart';
import '../../../../vod/domain/entities/platform_badge.dart';
import '../../../../vod/presentation/screens/platform_hub_screen.dart';

/// Menú lateral de navegación con scroll elástico (BouncingScrollPhysics)
/// optimizado para pantallas compactas y sin desbordamientos de flex/Spacer.
class HomeNavigationDrawer extends ConsumerWidget {
  const HomeNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentProfile = ref.watch(currentProfileProvider);
    final themeConfig = ref.watch(themeConfigProvider);
    final castState = ref.watch(castServiceProvider);
    final activeMetadataLang = ref.watch(activeMetadataLanguageProvider);
    final communityLocale = ref.watch(communityLocalizationNotifierProvider);

    String tr(String key, String fallback) {
      final val = communityLocale.translations.translate(key);
      return val.isNotEmpty && val != key ? val : fallback;
    }

    return Drawer(
      backgroundColor: AppColors.resolveSurface1(oledPureBlack: themeConfig.oledPureBlack),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Color(currentProfile?.avatarColor ?? 0xFFE50914),
              child: Text(
                (currentProfile?.name.isNotEmpty ?? false)
                    ? currentProfile!.name[0].toUpperCase()
                    : 'P',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            accountName: Text(
              currentProfile?.name ?? 'Principal',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(
              currentProfile?.isKidsMode ?? false
                  ? 'Modo Infantil (Kids)'
                  : 'Perfil Estándar',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Consumer(
            builder: (context, ref, _) {
              final aiState = ref.watch(streamPulseAiControllerProvider);
              final pct = (aiState.averageSuccessRate * 100).round();
              return ListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -2),
                leading: const Icon(Icons.psychology_rounded, color: Color(0xFF00FFA3)),
                title: const Text(
                  'IA Local & Auto-Sanación',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${aiState.healthyServersCount} servidores sanos • $pct% éxito ML',
                  style: const TextStyle(color: Color(0xFF00FFA3), fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white54),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AiControlCenterScreen()),
                  );
                },
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.sports_soccer, color: Colors.greenAccent),
            title: Text(tr('home.drawer.match_center', 'Match Center (Fútbol)'),
                style: const TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MatchCenterScreen()),
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.sports_motorsports, color: AppTheme.primary),
            title: Text(tr('home.drawer.motorsport', 'Motorsport Hub (F1 & MotoGP)'),
                style: const TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaddockScreen()),
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF3B67FF)),
            title: Text(tr('home.drawer.disney', 'Disney+ Hub (Marvel & Star Wars)'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PlatformHubScreen(platform: PlatformBadge.disneyPlus),
                ),
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.grid_view_rounded, color: Colors.amberAccent),
            title: Text(tr('home.drawer.paginated_catalog', 'Catálogo Paginado (60fps)'),
                style: const TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChannelCatalogScreen()),
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.playlist_add_check_circle, color: Color(0xFF8A2BE2)),
            title: Text(tr('home.drawer.sources', 'Gestor de Listas M3U & Addons'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddonsAndSourcesScreen()),
              );
            },
          ),
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -2),
            leading: const Icon(Icons.extension_rounded, color: Color(0xFF00E676)),
            title: Text(tr('home.drawer.addons_hub', 'Addon Hub (Sandbox 1-Clic)'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddonsHubScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.cloud_sync_rounded, color: Colors.blueAccent),
            title: Text(tr('home.drawer.cloud_sync', 'Sincronización en la Nube'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              CloudSyncDialog.show(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.tune_rounded, color: Color(0xFFFF007F)),
            title: Text(tr('home.drawer.personalization', 'Personalización Completa'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: const Text(
              'Acentos, OLED, densidad, audio y sincronización',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            onTap: () {
              Navigator.of(context).pop();
              AppPersonalizationSheet.show(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_for_offline_rounded, color: Color(0xFF00E5FF)),
            title: Text(tr('home.drawer.downloads', 'Descargas Offline & DRM'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DownloadsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.hub_rounded, color: Color(0xFF00FF66)),
            title: Text(tr('home.drawer.p2p', 'Red P2P & Enjambre'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const P2PNetworkScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_remote_rounded, color: Color(0xFF00E5FF)),
            title: Text(tr('home.drawer.remote', 'Control Remoto de TV'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(
              castState.connectedDevice != null
                  ? 'Conectado a ${castState.connectedDevice!.name}'
                  : 'Transmitir a pantalla externa',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
            onTap: () {
              Navigator.of(context).pop();
              if (castState.connectedDevice != null) {
                CastRemoteControlSheet.show(context);
              } else {
                CastDialog.show(context);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.translate_rounded, color: Color(0xFF00FFA3)),
            title: Text(tr('home.drawer.metadata_lang', 'Idioma de Metadatos & Sinopsis'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(
              '${activeMetadataLang.flagEmoji} ${activeMetadataLang.displayName}',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
            onTap: () {
              Navigator.of(context).pop();
              MetadataLanguageSelectorSheet.show(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.language_rounded, color: Color(0xFF00E5FF)),
            title: Text(tr('home.drawer.community_localization', 'Traducciones Comunitarias (OTA)'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(
              '${communityLocale.activeLanguageCode.toUpperCase()} • Actualizaciones al vuelo',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CommunityLanguagePacksScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.sync, color: Colors.lightBlueAccent),
            title: Text(tr('home.drawer.sync_lists', 'Sincronizar Listas y EPG'),
                style: const TextStyle(color: Colors.white)),
            onTap: () async {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sincronizando listas...')),
              );
              final res = await ref.read(backgroundSyncProvider.notifier).syncNow();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(res.success
                        ? 'Sincronizado: ${res.channelsCount} canales'
                        : 'Error: ${res.errorMessage}'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.backup, color: Colors.white70),
            title: Text(tr('home.drawer.export_backup', 'Exportar Backup (.zip)'),
                style: const TextStyle(color: Colors.white)),
            onTap: () async {
              Navigator.of(context).pop();
              final path = await ref.read(backupServiceProvider).exportBackupZip();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Backup guardado: $path')),
                );
              }
            },
          ),
          const Divider(color: Colors.white12),
          GestureDetector(
            onLongPress: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DebugConsoleScreen()),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              child: Text(
                'StreamPulse IPTV & VOD v1.0.0 (Release)\n[Mantén presionado para consola]',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white30, fontSize: 11),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
