import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/presentation/widgets/channel_logo_badge.dart';

/// Tarjeta de canal IPTV hiperoptimizada para scroll a 60/120 fps.
///
/// 1. Aislada con [RepaintBoundary] para que animaciones de foco o scroll
///    no invaliden capas de render ajenas.
/// 2. Utiliza [OptimizedNetworkImage] con límites de memoria de textura
///    [memCacheWidth] y [memCacheHeight] para suprimir pausas del Garbage Collector.
/// 3. Placeholder estático de cero consumo de CPU sin spinners animados.
class ChannelCard extends StatefulWidget {
  final ChannelEntity channel;
  final VoidCallback onTap;
  final double width;
  final double height;

  const ChannelCard({
    super.key,
    required this.channel,
    required this.onTap,
    this.width = 150,
    this.height = 210,
  });

  @override
  State<ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<ChannelCard> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Focus(
        onFocusChange: (focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
          }
        },
        child: AnimatedScale(
          scale: _isFocused ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: Container(
            width: widget.width,
            height: widget.height,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isFocused ? Colors.white : Colors.white.withValues(alpha: 0.06),
                width: _isFocused ? 2.5 : 1.0,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                        spreadRadius: 1,
                      )
                    ]
                  : null,
            ),
            child: Material(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(7),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onTap,
                splashColor: AppTheme.primary.withValues(alpha: 0.25),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Imagen / Logo optimizado en memoria con fallback OLED
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ChannelLogoBadge(
                        channelName: widget.channel.name,
                        logoUrl: widget.channel.urlLogo,
                        width: widget.width,
                        height: widget.height,
                        fit: BoxFit.contain,
                      ),
                    ),

                    // 2. Gradiente inferior de legibilidad
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.4),
                              Colors.black.withValues(alpha: 0.95),
                            ],
                            stops: const [0.4, 0.7, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),

                    // 3. Indicador sutil de reproducción en foco (DPAD / Hover)
                    if (_isFocused)
                      const Center(
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppTheme.primary,
                          child: Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 26),
                        ),
                      ),

                    // 4. Metadatos del canal (Título y categoría)
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.channel.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.channel.category,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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
