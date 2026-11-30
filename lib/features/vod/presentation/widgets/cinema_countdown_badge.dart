import 'package:flutter/material.dart';
import '../../domain/entities/cinema_release_status.dart';

/// Badge visual OLED True Black que indica el estado cinematográfico o cuenta atrás de días.
class CinemaCountdownBadge extends StatelessWidget {
  final CinemaReleaseStatus status;
  final int daysUntilRelease;

  const CinemaCountdownBadge({
    super.key,
    required this.status,
    this.daysUntilRelease = 0,
  });

  @override
  Widget build(BuildContext context) {
    final config = _resolveConfig();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: config.backgroundColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: config.borderColor.withValues(alpha: 0.6),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: config.backgroundColor.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            config.text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _resolveConfig() {
    switch (status) {
      case CinemaReleaseStatus.digitalAvailable:
        return const _BadgeConfig(
          text: 'ESTRENO HD',
          backgroundColor: Color(0xFF00C853),
          borderColor: Color(0xFF69F0AE),
          icon: Icons.play_arrow_rounded,
        );
      case CinemaReleaseStatus.inTheaters:
        return const _BadgeConfig(
          text: 'EN CINES',
          backgroundColor: Color(0xFFD50000),
          borderColor: Color(0xFFFF5252),
          icon: Icons.local_movies_rounded,
        );
      case CinemaReleaseStatus.upcoming:
        final label = daysUntilRelease == 0
            ? 'HOY EN CINES'
            : 'EN $daysUntilRelease ${daysUntilRelease == 1 ? "DÍA" : "DÍAS"}';
        return _BadgeConfig(
          text: label,
          backgroundColor: const Color(0xFFFF6D00),
          borderColor: const Color(0xFFFFD180),
          icon: Icons.calendar_today_rounded,
        );
    }
  }
}

class _BadgeConfig {
  final String text;
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;

  const _BadgeConfig({
    required this.text,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
  });
}
