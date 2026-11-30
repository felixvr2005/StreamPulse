import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/repositories/addon_repository_impl.dart';
import '../domain/entities/addon_entity.dart';
import '../domain/entities/addon_manifest.dart';
import '../domain/entities/addon_permission.dart';
import '../domain/entities/addon_update_severity.dart';
import '../domain/services/addon_update_classifier.dart';

/// Representa una actualización crítica retenida pendiente de aprobación del usuario.
@immutable
class PendingAddonUpdate {
  final AddonEntity currentAddon;
  final AddonManifest candidateManifest;
  final AddonUpdateSeverity severity;
  final Set<AddonPermission> escalatedPermissions;
  final DateTime detectedAt;

  const PendingAddonUpdate({
    required this.currentAddon,
    required this.candidateManifest,
    required this.severity,
    this.escalatedPermissions = const {},
    required this.detectedAt,
  });

  String get addonId => currentAddon.id;
  String get addonName => candidateManifest.name;
  String get oldVersion => currentAddon.manifest.version;
  String get newVersion => candidateManifest.version;
  bool get hasEscalatedPermissions => escalatedPermissions.isNotEmpty;
}

/// Registro histórico de actualización silenciosa aplicada en segundo plano.
@immutable
class SilentUpdateLog {
  final String addonId;
  final String addonName;
  final String oldVersion;
  final String newVersion;
  final DateTime appliedAt;

  const SilentUpdateLog({
    required this.addonId,
    required this.addonName,
    required this.oldVersion,
    required this.newVersion,
    required this.appliedAt,
  });
}

/// Informe consolidado tras una verificación de actualizaciones.
@immutable
class AddonAutoUpdateReport {
  final int checkedCount;
  final List<SilentUpdateLog> silentUpdates;
  final List<PendingAddonUpdate> criticalUpdates;
  final Map<String, String> failedAddonIds;

  const AddonAutoUpdateReport({
    required this.checkedCount,
    this.silentUpdates = const [],
    this.criticalUpdates = const [],
    this.failedAddonIds = const {},
  });

  bool get hasAnyChanges => silentUpdates.isNotEmpty || criticalUpdates.isNotEmpty;
}

/// Coordinador de Actualizaciones Automáticas y Silenciosas para Extensiones.
/// Maneja la comprobación en background, aplicación silenciosa de parches menores,
/// cuarentena de actualizaciones críticas y tolerancia a fallos por addon.
class AddonAutoUpdateCoordinator {
  final AddonRepository repository;
  final AddonUpdateClassifier classifier;
  final Future<void> Function()? onAddonsReloadNeeded;

  final List<PendingAddonUpdate> _pendingCriticalUpdates = [];
  final List<SilentUpdateLog> _silentUpdateHistory = [];
  bool _isChecking = false;
  Timer? _timer;
  DateTime? _lastCheckedAt;
  bool _isDisposed = false;

  AddonAutoUpdateCoordinator({
    required this.repository,
    this.classifier = const AddonUpdateClassifier(),
    this.onAddonsReloadNeeded,
  });

  List<PendingAddonUpdate> get pendingCriticalUpdates =>
      List.unmodifiable(_pendingCriticalUpdates);

  List<SilentUpdateLog> get silentUpdateHistory =>
      List.unmodifiable(_silentUpdateHistory);

  bool get isChecking => _isChecking;

  bool get isPeriodicCheckRunning => _timer != null && _timer!.isActive;

  DateTime? get lastCheckedAt => _lastCheckedAt;

  void startPeriodicChecks({Duration interval = const Duration(hours: 4)}) {
    stopPeriodicChecks();
    _timer = Timer.periodic(interval, (_) {
      checkForUpdates();
    });
  }

  void stopPeriodicChecks() {
    _timer?.cancel();
    _timer = null;
  }

  Future<AddonAutoUpdateReport> checkForUpdates() async {
    if (_isChecking || _isDisposed) {
      return const AddonAutoUpdateReport(checkedCount: 0);
    }

    _isChecking = true;

    try {
      final installed = await repository.getInstalledAddons();
      final silentUpdates = <SilentUpdateLog>[];
      final criticalUpdates = <PendingAddonUpdate>[];
      final failedAddonIds = <String, String>{};
      bool reloadNeeded = false;

      for (final addon in installed) {
        try {
          final candidate = await repository.fetchManifestFromUrl(
            addon.manifest.transportUrl,
          );
          final classification = classifier.classifyDetailed(addon, candidate);

          if (classification.isSilent) {
            // Aplicar parche o actualización menor silenciosamente conservando permisos actuales
            await repository.installAddon(
              candidate,
              permissions: addon.grantedPermissions,
            );
            final log = SilentUpdateLog(
              addonId: addon.id,
              addonName: addon.manifest.name,
              oldVersion: addon.manifest.version,
              newVersion: candidate.version,
              appliedAt: DateTime.now(),
            );
            silentUpdates.add(log);
            _silentUpdateHistory.insert(0, log);
            reloadNeeded = true;
          } else if (classification.isCritical) {
            // Retener en cuarentena a la espera de autorización del usuario
            _pendingCriticalUpdates.removeWhere((p) => p.addonId == addon.id);
            final pending = PendingAddonUpdate(
              currentAddon: addon,
              candidateManifest: candidate,
              severity: classification.severity,
              escalatedPermissions: classification.escalatedPermissions,
              detectedAt: DateTime.now(),
            );
            _pendingCriticalUpdates.add(pending);
            criticalUpdates.add(pending);
          }
        } catch (e) {
          failedAddonIds[addon.id] = e.toString();
        }
      }

      if (reloadNeeded && onAddonsReloadNeeded != null) {
        await onAddonsReloadNeeded!();
      }

      _lastCheckedAt = DateTime.now();

      return AddonAutoUpdateReport(
        checkedCount: installed.length,
        silentUpdates: silentUpdates,
        criticalUpdates: criticalUpdates,
        failedAddonIds: failedAddonIds,
      );
    } finally {
      _isChecking = false;
    }
  }

  Future<bool> approveCriticalUpdate(String addonId) async {
    final index =
        _pendingCriticalUpdates.indexWhere((p) => p.addonId == addonId);
    if (index == -1) return false;

    final pending = _pendingCriticalUpdates.removeAt(index);
    final combinedPermissions = {
      ...pending.currentAddon.grantedPermissions,
      ...pending.escalatedPermissions,
    };

    await repository.installAddon(
      pending.candidateManifest,
      permissions: combinedPermissions,
    );

    if (onAddonsReloadNeeded != null) {
      await onAddonsReloadNeeded!();
    }

    return true;
  }

  void dismissCriticalUpdate(String addonId) {
    _pendingCriticalUpdates.removeWhere((p) => p.addonId == addonId);
  }

  void clearHistory() {
    _silentUpdateHistory.clear();
  }

  void dispose() {
    _isDisposed = true;
    stopPeriodicChecks();
  }
}
