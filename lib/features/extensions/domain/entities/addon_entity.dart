import 'package:flutter/foundation.dart';
import 'addon_manifest.dart';
import 'addon_permission.dart';

/// Instancia de un Complemento Instalado en StreamPulse
/// Contiene el manifiesto, estado de activación, permisos aprobados por el usuario
/// y fecha de instalación.
@immutable
class AddonEntity {
  final String id;
  final AddonManifest manifest;
  final bool isEnabled;
  final Set<AddonPermission> grantedPermissions;
  final DateTime installedAt;

  const AddonEntity({
    required this.id,
    required this.manifest,
    this.isEnabled = true,
    required this.grantedPermissions,
    required this.installedAt,
  });

  bool hasPermission(AddonPermission permission) {
    return isEnabled && grantedPermissions.contains(permission);
  }

  AddonEntity copyWith({
    String? id,
    AddonManifest? manifest,
    bool? isEnabled,
    Set<AddonPermission>? grantedPermissions,
    DateTime? installedAt,
  }) {
    return AddonEntity(
      id: id ?? this.id,
      manifest: manifest ?? this.manifest,
      isEnabled: isEnabled ?? this.isEnabled,
      grantedPermissions: grantedPermissions ?? this.grantedPermissions,
      installedAt: installedAt ?? this.installedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'manifest': manifest.toJson(),
        'isEnabled': isEnabled,
        'grantedPermissions': grantedPermissions.map((p) => p.name).toList(),
        'installedAt': installedAt.toIso8601String(),
      };

  factory AddonEntity.fromJson(Map<String, dynamic> json) {
    final perms = (json['grantedPermissions'] as List<dynamic>?)
            ?.map((p) => AddonPermission.values.firstWhere(
                  (v) => v.name == p.toString(),
                  orElse: () => AddonPermission.networkExternal,
                ))
            .toSet() ??
        {};

    return AddonEntity(
      id: json['id'] as String,
      manifest: AddonManifest.fromJson(json['manifest'] as Map<String, dynamic>),
      isEnabled: json['isEnabled'] as bool? ?? true,
      grantedPermissions: perms,
      installedAt: DateTime.tryParse(json['installedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
