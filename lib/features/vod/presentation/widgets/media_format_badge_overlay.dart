import 'package:flutter/material.dart';
import '../../domain/entities/media_format_info.dart';

/// Superposición de sellos minimalistas (4K, DV, HDR, Atmos, etc.) para carátulas y pósters.
class MediaFormatBadgeOverlay extends StatelessWidget {
  final MediaFormatInfo? formatInfo;
  final int maxBadges;
  final double spacing;

  const MediaFormatBadgeOverlay({
    super.key,
    this.formatInfo,
    this.maxBadges = 3,
    this.spacing = 3.0,
  });

  @override
  Widget build(BuildContext context) {
    if (formatInfo == null || !formatInfo!.hasAnyBadge) {
      return const SizedBox.shrink();
    }

    final badgeItems = formatInfo!.prioritizedBadgeItems(maxBadges: maxBadges);
    if (badgeItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < badgeItems.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              SubtleFormatPill(
                label: badgeItems[i].label,
                type: badgeItems[i].type,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Píldora individual ultra-compacta con estética Linear / Revolut Dark Mode.
class SubtleFormatPill extends StatelessWidget {
  final String label;
  final FormatBadgeType type;

  const SubtleFormatPill({
    super.key,
    required this.label,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = _getBorderColor(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
      decoration: BoxDecoration(
        color: const Color(0xCC08090C),
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: borderColor, width: 0.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 2.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.95),
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Color _getBorderColor(FormatBadgeType type) {
    switch (type) {
      case FormatBadgeType.dolbyVision:
        return const Color(0x99B026FF); // Acento púrpura neón sutil
      case FormatBadgeType.resolution:
        return const Color(0x8000F0FF); // Acento cian neón sutil
      case FormatBadgeType.hdr:
        return const Color(0x80FFD700); // Acento dorado / ámbar sutil
      case FormatBadgeType.audio:
        return const Color(0x8000FFA3); // Acento menta / verde sutil
      case FormatBadgeType.codec:
        return const Color(0x60FFFFFF); // Blanco semitransparente
      case FormatBadgeType.general:
        return const Color(0x30FFFFFF);
    }
  }
}
