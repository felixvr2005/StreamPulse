import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/tokens/app_colors.dart';
import '../../../../../core/theme/tokens/app_radii.dart';
import '../../../../cast/data/services/cast_service.dart';
import '../../../../cast/presentation/widgets/cast_dialog.dart';
import '../../../../cast/presentation/widgets/cast_remote_control_sheet.dart';
import '../../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../../iptv/presentation/screens/channel_catalog_screen.dart';
import '../../../../p2p/presentation/screens/p2p_network_screen.dart';
import '../../../../sports/presentation/screens/match_center_screen.dart';
import '../../../../theme/presentation/providers/theme_providers.dart';
import '../../../../vod/domain/entities/platform_badge.dart';
import '../../../../vod/presentation/screens/platform_hub_screen.dart';
import '../accent_selector/neon_accent_selector.dart';
import '../command_bar/linear_command_bar.dart';

/// Ítem de acción rápida para el dock flotante
class DockActionItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? activeColor;
  final bool hasBadge;

  const DockActionItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.activeColor,
    this.hasBadge = false,
  });
}

/// Dock de navegación flotante de 1 solo toque inspirado en Arc Browser y Linear.
class QuickActionDock extends ConsumerWidget {
  const QuickActionDock({super.key});

  List<DockActionItem> _buildItems(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final accentColor = themeConfig.neonAccent.color;
    final castState = ref.watch(castServiceProvider);
    final isCastConnected = castState.connectedDevice != null;

    return [
      DockActionItem(
        label: 'TV',
        icon: Icons.live_tv_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChannelCatalogScreen()),
        ),
      ),
      DockActionItem(
        label: 'Deportes',
        icon: Icons.sports_soccer_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MatchCenterScreen()),
        ),
      ),
      DockActionItem(
        label: 'VOD',
        icon: Icons.movie_filter_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const PlatformHubScreen(platform: PlatformBadge.netflix),
          ),
        ),
      ),
      DockActionItem(
        label: 'Descargas',
        icon: Icons.download_for_offline_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const DownloadsScreen()),
        ),
      ),
      DockActionItem(
        label: 'Red P2P',
        icon: Icons.hub_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const P2PNetworkScreen()),
        ),
      ),
      DockActionItem(
        label: 'Cast TV',
        icon: isCastConnected ? Icons.cast_connected_rounded : Icons.cast_rounded,
        activeColor: isCastConnected ? accentColor : null,
        hasBadge: isCastConnected,
        onTap: () {
          if (isCastConnected) {
            CastRemoteControlSheet.show(context);
          } else {
            CastDialog.show(context);
          }
        },
      ),
      DockActionItem(
        label: 'Búsqueda',
        icon: Icons.search_rounded,
        onTap: () => LinearCommandBar.show(context),
      ),
      DockActionItem(
        label: 'Acento',
        icon: Icons.palette_rounded,
        activeColor: accentColor,
        onTap: () => NeonAccentSelector.show(context),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final items = _buildItems(context, ref);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 420;

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 12, right: 12),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ConcentricRadii.dock),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 620),
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 6 : 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.resolveSurfaceGlass(oledPureBlack: themeConfig.oledPureBlack),
                  borderRadius: BorderRadius.circular(ConcentricRadii.dock),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.50),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: items.map((item) {
                    return _buildDockButton(
                      item: item,
                      isCompact: isCompact,
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildDockButton({
    required DockActionItem item,
    required bool isCompact,
  }) {
    return Tooltip(
      message: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(
            ConcentricRadii.inner(ConcentricRadii.dock, 4),
          ),
          splashColor: (item.activeColor ?? Colors.white).withValues(alpha: 0.20),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 6 : 10,
              vertical: 8,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  item.icon,
                  size: isCompact ? 20 : 22,
                  color: item.activeColor ?? AppColors.textPrimary,
                ),
                if (item.hasBadge)
                  Positioned(
                    top: -2,
                    right: -4,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: item.activeColor ?? AppColors.neonCyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
