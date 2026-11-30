import 'package:flutter/material.dart';

import '../performance/scroll_performance_config.dart';

/// ListView horizontal hiperoptimizado para carruseles de pósters a 60/120 FPS.
///
/// 1. Emplea [itemExtent] fijo para evitar pasadas de medición de layout durante el scroll.
/// 2. Limita la precarga fuera de pantalla a solo [cacheExtent: 150.0] (~1 elemento offscreen).
/// 3. Habilita [addRepaintBoundaries: true] para aislar la pintura de cada tarjeta.
/// 4. Deshabilita [addAutomaticKeepAlives: false] para permitir la recolección inmediata de elementos fuera del viewport.
class VirtualizedHorizontalList extends StatelessWidget {
  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final double itemExtent;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics physics;
  final ScrollController? controller;
  final Key? pageStorageKey;

  const VirtualizedHorizontalList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemExtent,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.physics = ScrollPerformanceConfig.defaultScrollPhysics,
    this.controller,
    this.pageStorageKey,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: pageStorageKey != null ? PageStorageKey(pageStorageKey) : null,
      controller: controller,
      scrollDirection: Axis.horizontal,
      physics: physics,
      padding: padding,
      itemCount: itemCount,
      itemExtent: itemExtent,
      scrollCacheExtent: ScrollPerformanceConfig.scrollCacheExtentHorizontal,
      addRepaintBoundaries: true,
      addAutomaticKeepAlives: false,
      itemBuilder: itemBuilder,
    );
  }
}
