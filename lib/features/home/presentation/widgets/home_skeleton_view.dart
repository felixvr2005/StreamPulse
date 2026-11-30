import 'package:flutter/material.dart';

import '../../../../core/widgets/skeleton_loader.dart';

/// Vista de esqueleto de primer fotograma (<30ms) para arranque en frío.
/// No utiliza animaciones continuas de CPU/GPU para mantener latencia ultra baja.
class HomeSkeletonView extends StatelessWidget {
  const HomeSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        // 1. Hero Skeleton
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 60, 16, 24),
            child: SkeletonBox(
              height: 280,
              color: Color(0xFF181818),
            ),
          ),
        ),

        // 2. Platform Pills Skeleton
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 5,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => const SkeletonBox(
                width: 90,
                height: 36,
                color: Color(0xFF1C1C1C),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // 3. Fila de tarjetas 1
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 140, height: 16),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 4,
                    separatorBuilder: (context, index) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => const SkeletonBox(
                      width: 130,
                      height: 180,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
