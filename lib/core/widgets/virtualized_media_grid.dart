import 'package:flutter/material.dart';

import '../performance/scroll_performance_config.dart';

/// Cuadrícula virtualizada con reciclaje estricto de viewport y aislamiento de capas.
///
/// Diseñada para catálogos masivos de cientos o miles de pósters en VOD o colecciones IPTV.
class VirtualizedMediaGrid extends StatelessWidget {
  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final int crossAxisCount;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics physics;
  final ScrollController? controller;
  final bool isSliver;

  const VirtualizedMediaGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 3,
    this.childAspectRatio = 0.65,
    this.crossAxisSpacing = 10.0,
    this.mainAxisSpacing = 12.0,
    this.padding = const EdgeInsets.all(14.0),
    this.physics = ScrollPerformanceConfig.defaultScrollPhysics,
    this.controller,
    this.isSliver = false,
  });

  @override
  Widget build(BuildContext context) {
    final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      childAspectRatio: childAspectRatio,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
    );

    if (isSliver) {
      return SliverPadding(
        padding: padding,
        sliver: SliverGrid(
          gridDelegate: gridDelegate,
          delegate: SliverChildBuilderDelegate(
            itemBuilder,
            childCount: itemCount,
            addRepaintBoundaries: true,
            addAutomaticKeepAlives: false,
          ),
        ),
      );
    }

    return GridView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      gridDelegate: gridDelegate,
      itemCount: itemCount,
      scrollCacheExtent: ScrollPerformanceConfig.scrollCacheExtentVertical,
      addRepaintBoundaries: true,
      addAutomaticKeepAlives: false,
      itemBuilder: itemBuilder,
    );
  }
}
