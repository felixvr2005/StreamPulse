import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../dazn/presentation/screens/dazn_hub_screen.dart';
import '../../../extensions/presentation/screens/addons_hub_screen.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../../vod/presentation/screens/cinema_hub_screen.dart';
import '../../../vod/presentation/screens/platform_hub_screen.dart';

/// Barra de acceso rápido con logotipos oficiales de todas las plataformas en España.
class MinimalPlatformPills extends StatelessWidget {
  const MinimalPlatformPills({super.key});

  @override
  Widget build(BuildContext context) {
    const platforms = [
      PlatformBadge.netflix,
      PlatformBadge.primeVideo,
      PlatformBadge.hboMax,
      PlatformBadge.crunchyroll,
      PlatformBadge.disneyPlus,
      PlatformBadge.appleTv,
      PlatformBadge.skyShowtime,
      PlatformBadge.movistarPlus,
      PlatformBadge.atresplayer,
      PlatformBadge.filmin,
      PlatformBadge.rtvePlay,
    ];

    return RepaintBoundary(
      child: Container(
        height: 48,
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _buildPill(
              context: context,
              label: context.tr('cinema.pill'),
              badgeColor: const Color(0xFFE50914),
              icon: Icons.theaters_rounded,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CinemaHubScreen()),
              ),
            ),
            for (final platform in platforms)
              _buildPill(
                context: context,
                label: platform.label,
                badgeColor: Color(platform.colorValue),
                logoUrl: platform.logoUrl,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PlatformHubScreen(platform: platform)),
                ),
              ),
            _buildPill(
              context: context,
              label: 'DAZN',
              badgeColor: Color(PlatformBadge.dazn.colorValue),
              logoUrl: PlatformBadge.dazn.logoUrl,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DaznHubScreen()),
              ),
            ),
            _buildPill(
              context: context,
              label: 'Addon Hub',
              badgeColor: const Color(0xFF00E676),
              icon: Icons.extension_rounded,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddonsHubScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPill({
    required BuildContext context,
    required String label,
    required Color badgeColor,
    required VoidCallback onTap,
    String? logoUrl,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          splashColor: badgeColor.withValues(alpha: 0.2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: OptimizedNetworkImage(
                      imageUrl: logoUrl,
                      width: 18,
                      height: 18,
                      fit: BoxFit.cover,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, size: 15, color: badgeColor)
                else
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
                  ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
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
