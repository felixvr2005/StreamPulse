import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/addon_auto_update_coordinator.dart';
import '../../data/repositories/addon_repository_impl.dart';
import 'extension_providers.dart';

/// Estado inmutable de la comprobación y actualización de complementos en segundo plano.
class AddonAutoUpdateState {
  final List<PendingAddonUpdate> pendingCriticalUpdates;
  final List<SilentUpdateLog> silentUpdateHistory;
  final bool isChecking;
  final DateTime? lastCheckedAt;

  const AddonAutoUpdateState({
    this.pendingCriticalUpdates = const [],
    this.silentUpdateHistory = const [],
    this.isChecking = false,
    this.lastCheckedAt,
  });

  bool get hasCriticalUpdates => pendingCriticalUpdates.isNotEmpty;

  AddonAutoUpdateState copyWith({
    List<PendingAddonUpdate>? pendingCriticalUpdates,
    List<SilentUpdateLog>? silentUpdateHistory,
    bool? isChecking,
    DateTime? lastCheckedAt,
  }) {
    return AddonAutoUpdateState(
      pendingCriticalUpdates:
          pendingCriticalUpdates ?? this.pendingCriticalUpdates,
      silentUpdateHistory: silentUpdateHistory ?? this.silentUpdateHistory,
      isChecking: isChecking ?? this.isChecking,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    );
  }
}

/// Notificador de gestión de actualizaciones automáticas para extensiones.
class AddonAutoUpdateNotifier extends Notifier<AddonAutoUpdateState> {
  late final AddonAutoUpdateCoordinator _coordinator;

  @override
  AddonAutoUpdateState build() {
    final repository = ref.watch(addonRepositoryProvider);
    _coordinator = AddonAutoUpdateCoordinator(
      repository: repository,
      onAddonsReloadNeeded: () async {
        await ref.read(installedAddonsProvider.notifier).loadAddons();
      },
    );

    ref.onDispose(() {
      _coordinator.dispose();
    });

    // Iniciar timer periódico de 4 horas para comprobaciones en background
    _coordinator.startPeriodicChecks(interval: const Duration(hours: 4));

    return const AddonAutoUpdateState();
  }

  /// Ejecuta la comprobación manual o disparada por eventos en segundo plano
  Future<AddonAutoUpdateReport> checkForUpdates() async {
    state = state.copyWith(isChecking: true);
    final report = await _coordinator.checkForUpdates();
    state = state.copyWith(
      isChecking: false,
      lastCheckedAt: _coordinator.lastCheckedAt,
      pendingCriticalUpdates: _coordinator.pendingCriticalUpdates,
      silentUpdateHistory: _coordinator.silentUpdateHistory,
    );
    return report;
  }

  /// Aprueba una actualización crítica retenida otorgando los permisos solicitados
  Future<bool> approveCriticalUpdate(String addonId) async {
    final success = await _coordinator.approveCriticalUpdate(addonId);
    if (success) {
      state = state.copyWith(
        pendingCriticalUpdates: _coordinator.pendingCriticalUpdates,
        silentUpdateHistory: _coordinator.silentUpdateHistory,
      );
    }
    return success;
  }

  /// Descarta el aviso de actualización crítica sin instalar
  void dismissCriticalUpdate(String addonId) {
    _coordinator.dismissCriticalUpdate(addonId);
    state = state.copyWith(
      pendingCriticalUpdates: _coordinator.pendingCriticalUpdates,
    );
  }
}

/// Provider principal del servicio de actualización automática de extensiones
final addonAutoUpdateProvider =
    NotifierProvider<AddonAutoUpdateNotifier, AddonAutoUpdateState>(
  AddonAutoUpdateNotifier.new,
);

/// Selector de lista de actualizaciones críticas pendientes de autorización
final pendingCriticalUpdatesProvider =
    Provider<List<PendingAddonUpdate>>((ref) {
  return ref.watch(addonAutoUpdateProvider).pendingCriticalUpdates;
});

/// Selector booleano para indicar si hay actualizaciones críticas pendientes
final hasCriticalUpdatesProvider = Provider<bool>((ref) {
  return ref.watch(addonAutoUpdateProvider).hasCriticalUpdates;
});
