import 'package:flutter/material.dart';

import 'oled_shimmer.dart';

/// Un contenedor esquelético ultraligero y de mínimo impacto en CPU/GPU.
/// Diseñado para estados de carga sub-100ms con soporte opcional de OledShimmer.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color color;
  final bool shimmer;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.color = const Color(0xFF1E1E1E),
    this.shimmer = false,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius ?? BorderRadius.circular(6),
      ),
    );

    if (shimmer) {
      return RepaintBoundary(
        child: OledShimmer(child: box),
      );
    }

    return RepaintBoundary(child: box);
  }
}

