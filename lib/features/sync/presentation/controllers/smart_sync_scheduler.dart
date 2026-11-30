import 'dart:async';
import 'package:flutter/widgets.dart';
import '../../../../core/network/connectivity/network_connectivity_service.dart';
import '../../domain/entities/catalog_remote_config.dart';
import '../../domain/services/catalog_sync_engine.dart';

/// Planificador inteligente de sincronización.
/// Se reactiva al volver a primer plano (`AppLifecycleState.resumed`)
/// y ejecuta ciclos periódicos respetando el estado de conectividad de red.
class SmartSyncScheduler with WidgetsBindingObserver {
  final CatalogSyncEngine engine;
  final INetworkConnectivityService connectivityService;
  final CatalogRemoteConfig config;

  Timer? _periodicTimer;
  bool _isRunning = false;

  SmartSyncScheduler({
    required this.engine,
    required this.connectivityService,
    this.config = const CatalogRemoteConfig.defaults(),
  });

  bool get isRunning => _isRunning;

  /// Inicia la observación del ciclo de vida y el temporizador en segundo plano.
  void start() {
    if (_isRunning) return;
    _isRunning = true;
    try {
      WidgetsBinding.instance.addObserver(this);
    } catch (_) {}

    final interval = Duration(minutes: config.intervalMinutes);
    _periodicTimer = Timer.periodic(interval, (_) => _onScheduledTick());
  }

  /// Detiene el temporizador y desregistra el observador.
  void stop() {
    if (!_isRunning) return;
    _isRunning = false;
    try {
      WidgetsBinding.instance.removeObserver(this);
    } catch (_) {}
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isRunning) {
      _triggerResumedSync();
    }
  }

  Future<void> _triggerResumedSync() async {
    final isOnline = connectivityService.currentStatus.isConnected;
    if (isOnline && !engine.currentState.isSyncing) {
      await engine.syncAll();
    }
  }

  Future<void> _onScheduledTick() async {
    final isOnline = connectivityService.currentStatus.isConnected;
    if (isOnline && !engine.currentState.isSyncing) {
      await engine.syncAll();
    }
  }
}
