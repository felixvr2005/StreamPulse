import 'package:flutter/material.dart';

/// Botón reactivo para activar o desactivar recordatorios de estreno digital en Isar.
class CinemaReminderButton extends StatelessWidget {
  final bool hasReminder;
  final VoidCallback onToggle;
  final bool compact;

  const CinemaReminderButton({
    super.key,
    required this.hasReminder,
    required this.onToggle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return IconButton(
        onPressed: onToggle,
        icon: Icon(
          hasReminder
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
          color: hasReminder ? const Color(0xFFFFD600) : Colors.white70,
          size: 20,
        ),
        tooltip: hasReminder ? 'Recordatorio activo' : 'Avisar cuando esté en HD',
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onToggle,
      icon: Icon(
        hasReminder
            ? Icons.notifications_active_rounded
            : Icons.notification_add_outlined,
        color: hasReminder ? const Color(0xFFFFD600) : Colors.white,
        size: 16,
      ),
      label: Text(
        hasReminder ? 'Recordatorio Activo' : 'Avisar Estreno HD',
        style: TextStyle(
          color: hasReminder ? const Color(0xFFFFD600) : Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: hasReminder
            ? const Color(0xFFFFD600).withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.12),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: hasReminder
                ? const Color(0xFFFFD600).withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
    );
  }
}
