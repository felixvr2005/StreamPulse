import 'package:flutter/material.dart';

import '../../application/addon_auto_update_coordinator.dart';
import '../../domain/entities/addon_permission.dart';

/// Diálogo de Revisión de Actualización Crítica de Complementos.
/// Permite al usuario auditar saltos de versión mayores y autorizar nuevos permisos
/// de forma consciente antes de aplicar la actualización en el sistema.
class AddonUpdateReviewDialog extends StatelessWidget {
  final PendingAddonUpdate update;
  final Future<void> Function()? onApprove;
  final VoidCallback? onDismiss;

  const AddonUpdateReviewDialog({
    super.key,
    required this.update,
    this.onApprove,
    this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required PendingAddonUpdate update,
    required Future<void> Function() onApprove,
    VoidCallback? onDismiss,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AddonUpdateReviewDialog(
        update: update,
        onApprove: onApprove,
        onDismiss: onDismiss,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF161922),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFFFB300).withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      title: Row(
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
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              update.addonName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVersionRow(),
            const SizedBox(height: 12),
            if (update.hasEscalatedPermissions) ...[
              _buildPermissionsWarning(),
              const SizedBox(height: 10),
              _buildEscalatedPermissionsList(),
            ] else ...[
              _buildMajorNotice(),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDismiss?.call();
          },
          child: const Text(
            'Posponer',
            style: TextStyle(color: Colors.white60),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(context).pop();
            if (onApprove != null) {
              await onApprove!();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFB300),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Aceptar y Actualizar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildVersionRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'v${update.oldVersion}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.arrow_forward_rounded,
                size: 14, color: Colors.white54),
          ),
          Text(
            'v${update.newVersion}',
            style: const TextStyle(
              color: Color(0xFFFFB300),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMajorNotice() {
    return Text(
      'Esta versión incluye cambios mayores de arquitectura. Los datos y configuraciones existentes se preservarán de manera segura.',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.8),
        fontSize: 13,
      ),
    );
  }

  Widget _buildPermissionsWarning() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFB300).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFFFB300).withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_outlined, color: Color(0xFFFFB300), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'El complemento solicita nuevos permisos de acceso al dispositivo:',
              style: TextStyle(color: Color(0xFFFFB300), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEscalatedPermissionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: update.escalatedPermissions.map((permission) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded,
                  size: 16, color: Color(0xFFFFB300)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  permission.description,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }


}
