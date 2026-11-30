import 'package:flutter/material.dart';

import '../../../../core/widgets/optimized_network_image.dart';
import '../../domain/services/channel_logo_resolver.dart';

/// Widget de renderizado de logo de canal de TV hiperoptimizado con fallback OLED.
/// Si la URL es nula, vacía o falla su carga por red (404, CORS, SSL), genera un
/// badge estilizado con las iniciales del canal y gradiente estético True Black.
class ChannelLogoBadge extends StatelessWidget {
  final String channelName;
  final String? logoUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const ChannelLogoBadge({
    super.key,
    required this.channelName,
    this.logoUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveUrl = ChannelLogoResolver.resolveLogoUrl(
      channelName: channelName,
      rawUrl: logoUrl,
    );

    final borderRad = borderRadius ?? BorderRadius.circular(8);

    if (effectiveUrl != null && effectiveUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: borderRad,
        child: OptimizedNetworkImage(
          imageUrl: effectiveUrl,
          width: width,
          height: height,
          fit: fit,
          errorWidget: _buildOledBadge(context, borderRad),
        ),
      );
    }

    return _buildOledBadge(context, borderRad);
  }

  Widget _buildOledBadge(BuildContext context, BorderRadius radius) {
    final initials = ChannelLogoResolver.getInitials(channelName);
    final (color1, color2) = ChannelLogoResolver.getBrandColors(channelName);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: radius,
        border: Border.all(
          color: color2.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color1.withValues(alpha: 0.18),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sutil resplandor de fondo
          Positioned(
            top: -10,
            right: -10,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color2.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Iniciales estilizadas protegidas con FittedBox anti-overflow
          Padding(
            padding: const EdgeInsets.all(3.0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [Colors.white, color2],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ).createShader(bounds),
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (width != null ? (width! * 0.24) : 16.0).clamp(11.0, 24.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
