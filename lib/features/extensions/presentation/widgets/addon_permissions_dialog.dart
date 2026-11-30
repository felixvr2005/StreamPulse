import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/addon_entity.dart';
import '../../domain/entities/addon_permission.dart';

/// Diálogo Gestor de Permisos de Seguridad (Addon Sandbox Security Manager)
/// Permite inspeccionar y conceder/revocar de forma granular cada capacidad del addon.
class AddonPermissionsDialog extends StatefulWidget {
  final AddonEntity addon;
  final ValueChanged<Set<AddonPermission>> onPermissionsChanged;

  const AddonPermissionsDialog({
    super.key,
    required this.addon,
    required this.onPermissionsChanged,
  });

  @override
  State<AddonPermissionsDialog> createState() => _AddonPermissionsDialogState();
}

class _AddonPermissionsDialogState extends State<AddonPermissionsDialog> {
  late Set<AddonPermission> _currentPermissions;

  @override
  void initState() {
    super.initState();
    _currentPermissions = Set.from(widget.addon.grantedPermissions);
  }

  void _togglePermission(AddonPermission p, bool enable) {
    setState(() {
      if (enable) {
        _currentPermissions.add(p);
      } else {
        _currentPermissions.remove(p);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final manifest = widget.addon.manifest;

    return Dialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Cabecera con Nombre y Distintivo Sandbox
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.security_rounded, color: AppTheme.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                manifest.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (manifest.isOfficial) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.blueAccent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.5)),
                                ),
                                child: const Text(
                                  'OFICIAL',
                                  style: TextStyle(
                                    color: Colors.blueAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Aislamiento Sandbox Activo • Control de Permisos',
                          style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: const Icon(Icons.close, color: Colors.white60, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 12),

              const Text(
                'Recursos y Capacidades Solicitadas:',
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // 2. Lista de Permisos con Switches Granulares
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: AddonPermission.values.map((permission) {
                    final isGranted = _currentPermissions.contains(permission);
                    final isRequested = manifest.requestedPermissions.contains(permission);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isGranted ? permission.color.withValues(alpha: 0.3) : Colors.white10,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(permission.icon, color: permission.color, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        permission.label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (isRequested) ...[
                                      const SizedBox(width: 6),
                                      const Text(
                                        'Requerido',
                                        style: TextStyle(color: Colors.white38, fontSize: 10),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  permission.description,
                                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: isGranted,
                            activeThumbColor: permission.color,
                            onChanged: (val) => _togglePermission(permission, val),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // 3. Botones de Acción
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _currentPermissions.clear();
                      });
                    },
                    child: const Text('Revocar Todo', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    onPressed: () {
                      widget.onPermissionsChanged(_currentPermissions);
                      Navigator.of(context).pop();
                    },
                    child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
