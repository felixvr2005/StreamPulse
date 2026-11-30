import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sports/domain/entities/camera_feed_entity.dart';

class MultiFeedFloatingBar extends StatelessWidget {
  final List<CameraFeedEntity> feeds;
  final CameraAngleType activeAngle;
  final ValueChanged<CameraAngleType> onSelectAngle;

  const MultiFeedFloatingBar({
    super.key,
    required this.feeds,
    required this.activeAngle,
    required this.onSelectAngle,
  });

  @override
  Widget build(BuildContext context) {
    if (feeds.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xE6121216),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: feeds.map((feed) {
          final isSelected = feed.angleType == activeAngle;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: _buildFeedPill(context, feed, isSelected),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeedPill(BuildContext context, CameraFeedEntity feed, bool isSelected) {
    final (icon, shortLabel) = _getAngleMeta(feed.angleType);
    final label = feed.hasDriver ? '#${feed.driverNumber ?? ""} ${feed.driverName ?? shortLabel}' : shortLabel;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelectAngle(feed.angleType),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppTheme.primary : Colors.white12,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : Colors.white70,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, String) _getAngleMeta(CameraAngleType angle) {
    switch (angle) {
      case CameraAngleType.main:
        return (Icons.tv_rounded, 'Principal');
      case CameraAngleType.onboard:
        return (Icons.sports_motorsports_rounded, 'Onboard');
      case CameraAngleType.pitlane:
        return (Icons.build_circle_outlined, 'Pitlane');
      case CameraAngleType.timing:
        return (Icons.timer_outlined, 'Tiempos');
      case CameraAngleType.helicopter:
        return (Icons.flight_takeoff_rounded, 'Aérea');
      case CameraAngleType.driverTracker:
        return (Icons.map_outlined, 'Circuito');
    }
  }
}
