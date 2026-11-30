import 'package:flutter/material.dart';
import '../../domain/entities/dazn_channel.dart';
import 'dazn_channel_card.dart';

class DaznChannelsCarousel extends StatelessWidget {
  final List<DaznChannel> channels;

  const DaznChannelsCarousel({
    super.key,
    required this.channels,
  });

  @override
  Widget build(BuildContext context) {
    if (channels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.tv_rounded, color: Color(0xFFF5E400), size: 18),
              SizedBox(width: 8),
              Text(
                'Canales Lineales DAZN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 165,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: channels.length,
            itemBuilder: (context, index) {
              return DaznChannelCard(channel: channels[index]);
            },
          ),
        ),
      ],
    );
  }
}
