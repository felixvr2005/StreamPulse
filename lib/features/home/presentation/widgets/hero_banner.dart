import 'package:flutter/material.dart';

import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_typography.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../iptv/domain/entities/channel_entity.dart';

/// Hero Banner cinematográfico limpio con micro-bordes y radios concéntricos.
/// Inspirado en Linear y Revolut Dark Mode con degradados ultra-dark hacia #08090C.
class HeroBanner extends StatelessWidget {
  final ChannelEntity? channel;
  final VoidCallback onPlay;
  final VoidCallback? onAddToList;

  const HeroBanner({
    super.key,
    required this.channel,
    required this.onPlay,
    this.onAddToList,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final heroHeight = (screenSize.height * 0.48).clamp(310.0, 460.0);
    final hasLogo =
        channel?.urlLogo != null && channel!.urlLogo!.trim().isNotEmpty;
    final primaryAccent = Theme.of(context).colorScheme.primary;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;

    return RepaintBoundary(
      child: SizedBox(
        height: heroHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Imagen / Fondo del Hero
            if (hasLogo)
              Container(
                color: AppColors.surface1,
                alignment: Alignment.center,
                padding: const EdgeInsets.only(bottom: 70),
                child: OptimizedNetworkImage(
                  imageUrl: channel!.urlLogo!,
                  fit: BoxFit.contain,
                  height: 160,
                  memCacheHeight: 400,
                  fallbackIcon: Icons.tv_rounded,
                  errorWidget: _buildFallbackBackdrop(),
                ),
              )
            else
              _buildFallbackBackdrop(),

            // 2. Gradientes ultra-dark calibrados hacia el fondo del tema (#000000 en OLED)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.80),
                      Colors.transparent,
                      Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.70),
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                    stops: const [0.0, 0.28, 0.70, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 3. Contenido textual con tipografía High-Contrast y botones concéntricos
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge Neón destacado
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: primaryAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(ConcentricRadii.xs),
                      border: Border.all(
                        color: primaryAccent.withValues(alpha: 0.40),
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      'DESTACADO • EN VIVO',
                      style: AppTypography.labelSmall.copyWith(
                        color: primaryAccent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Título High-Contrast
                  Text(
                    channel?.name ?? 'StreamPulse TV',
                    style: AppTypography.displayMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Categoría secundaria
                  Text(
                    channel?.category ?? 'Streaming & IPTV en Directo',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 16),

                  // Botones de acción 1-Tap con radio concéntrico
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Botón Reproducir (Acento Neón Activo)
                      Flexible(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryAccent,
                            foregroundColor: onPrimaryColor,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ConcentricRadii.sm),
                            ),
                            elevation: 0,
                          ),
                          onPressed: onPlay,
                          icon: Icon(Icons.play_arrow_rounded, size: 22, color: onPrimaryColor),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Reproducir',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Botón Mi Lista (Micro-border translúcido)
                      Flexible(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderHover, width: 1.0),
                            backgroundColor: AppColors.surface3.withValues(alpha: 0.60),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ConcentricRadii.sm),
                            ),
                          ),
                          onPressed: onAddToList ?? () {},
                          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Mi Lista',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackBackdrop() {
    final title = (channel?.name ?? 'STREAMPULSE').trim();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0E131D),
            Color(0xFF151C2B),
            AppColors.surface1,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.only(left: 28, right: 28, bottom: 78),
      child: Text(
        title.toUpperCase(),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.14),
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: 3.0,
        ),
      ),
    );
  }
}
