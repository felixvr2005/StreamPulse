import 'package:flutter/material.dart';
import '../../application/addon_auto_update_coordinator.dart';

/// Banner No Intrusivo para Notificar Actualizaciones Críticas de Extensiones.
/// Muestra un aviso discreto cuando hay parches con cambios mayores o permisos nuevos,
/// permitiendo al usuario revisar o descartar sin bloquear la interfaz ni interrumpir reproducción.
class SubtleUpdateBanner extends StatelessWidget {
  final List<PendingAddonUpdate> updates;
  final void Function(PendingAddonUpdate update)? onReview;
  final void Function(PendingAddonUpdate update)? onDismiss;

  const SubtleUpdateBanner({
    super.key,
    required this.updates,
    this.onReview,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (updates.isEmpty) {
      return const SizedBox.shrink();
    }

    final update = updates.first;
    final moreCount = updates.length - 1;

    return Semantics(
      container: true,
      label: 'Actualización crítica disponible para ${update.addonName}',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF161922),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFFFB300).withValues(alpha: 0.5),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.security_update_warning_rounded,
                color: Color(0xFFFFB300),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    update.addonName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${update.oldVersion} → ${update.newVersion}'
                    '${update.hasEscalatedPermissions ? " • Nuevos permisos" : ""}'
                    '${moreCount > 0 ? " (+$moreCount más)" : ""}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => onReview?.call(update),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFFB300),
                backgroundColor: const Color(0xFFFFB300).withValues(alpha: 0.15),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Revisar',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              color: Colors.white60,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              splashRadius: 16,
              onPressed: () => onDismiss?.call(update),
              tooltip: 'Descartar aviso',
            ),
          ],
        ),
      ),
    );
  }
}
