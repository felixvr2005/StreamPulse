import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import 'channel_card.dart';

/// Carrusel horizontal por categoría de canales IPTV con virtualización
/// acotada y aislamiento de capa de repintado.
class CategoryCarousel extends StatelessWidget {
  final String category;
  final List<ChannelEntity> channels;
  final void Function(ChannelEntity channel) onChannelSelected;

  const CategoryCarousel({
    super.key,
    required this.category,
    required this.channels,
    required this.onChannelSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (channels.isEmpty) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título de la categoría con indicador de color elegante
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Container(
                    width: 3.5,
                    height: 15,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${channels.length})',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Carrusel horizontal con reciclaje óptimo
            SizedBox(
              height: 200,
              child: ListView.builder(
                key: PageStorageKey('cat_carousel_$category'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: channels.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final channel = channels[index];
                  return ChannelCard(
                    channel: channel,
                    onTap: () => onChannelSelected(channel),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
