import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/connectivity/real_dns_connectivity_service.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/performance/app_image_cache_manager.dart';
import '../../../diagnostics/presentation/screens/debug_console_screen.dart';
import '../../../vod/domain/services/vod_server_circuit_breaker.dart';
import '../../data/datasources/ai_brain_storage.dart';
import '../../domain/entities/ai_telemetry_models.dart';
import '../../domain/services/ai_ml_engine.dart';
import '../../domain/services/ai_network_healer.dart';

@immutable
class AiControllerState {
  final bool isInitialized;
  final bool isHealing;
  final bool isNetworkOnline;
  final String activeModeLabel;
  final AiModelWeights weights;
  final Map<String, AiServerTelemetry> serverTelemetry;
  final List<AiTrainingSample> trainingSamples;
  final List<AiDecisionEvent> recentDecisions;
  final DateTime? lastHealAt;

  const AiControllerState({
    this.isInitialized = false,
    this.isHealing = false,
    this.isNetworkOnline = true,
    this.activeModeLabel = 'IA Local Activa • Castellano ES',
    this.weights = const AiModelWeights(),
    this.serverTelemetry = const {},
    this.trainingSamples = const [],
    this.recentDecisions = const [],
    this.lastHealAt,
  });

  int get totalSamples => trainingSamples.length;
  int get healthyServersCount =>
      serverTelemetry.values.where((t) => !t.isCircuitOpen).length;

  double get averageSuccessRate {
    if (serverTelemetry.isEmpty) return 1.0;
    final sum = serverTelemetry.values.fold<double>(0.0, (a, b) => a + b.successRate);
    return (sum / serverTelemetry.length).clamp(0.0, 1.0);
  }

  AiControllerState copyWith({
    bool? isInitialized,
    bool? isHealing,
    bool? isNetworkOnline,
    String? activeModeLabel,
    AiModelWeights? weights,
    Map<String, AiServerTelemetry>? serverTelemetry,
    List<AiTrainingSample>? trainingSamples,
    List<AiDecisionEvent>? recentDecisions,
    DateTime? lastHealAt,
  }) {
    return AiControllerState(
      isInitialized: isInitialized ?? this.isInitialized,
      isHealing: isHealing ?? this.isHealing,
      isNetworkOnline: isNetworkOnline ?? this.isNetworkOnline,
      activeModeLabel: activeModeLabel ?? this.activeModeLabel,
      weights: weights ?? this.weights,
      serverTelemetry: serverTelemetry ?? this.serverTelemetry,
      trainingSamples: trainingSamples ?? this.trainingSamples,
      recentDecisions: recentDecisions ?? this.recentDecisions,
      lastHealAt: lastHealAt ?? this.lastHealAt,
    );
  }
}

final aiBrainStorageProvider = Provider<AiBrainStorage>((ref) => const AiBrainStorage());

final aiNetworkHealerProvider = Provider<AiNetworkHealer>((ref) {
  final dio = ref.watch(dioProvider);
  return AiNetworkHealer(dio: dio);
});

final streamPulseAiControllerProvider =
    NotifierProvider<StreamPulseAiController, AiControllerState>(
  StreamPulseAiController.new,
);

/// Local Autonomous AI & ML Copilot ("Mano Derecha") governing connections, server racing,
/// Castellano verification, black-screen elimination, and online model learning.
class StreamPulseAiController extends Notifier<AiControllerState> {
  static const AiMlEngine _mlEngine = AiMlEngine();
  Timer? _watchdogTimer;
  bool _isDisposed = false;

  @override
  AiControllerState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
      _watchdogTimer?.cancel();
    });
    Future.microtask(_bootstrap);
    return const AiControllerState();
  }

  Future<void> _bootstrap() async {
    final storage = ref.read(aiBrainStorageProvider);
    final snapshot = await storage.load();
    if (_isDisposed) return;

    // Seed baseline priors on fresh install so ML scoring immediately prefers proven ES hosts
    final seeded = Map<String, AiServerTelemetry>.from(snapshot.serverTelemetry);
    final baselineHosts = {
      'UnlimPlay': ('unlimplay.com', 6.0, 1.0, 210.0, 4),
      'Embed69 ESP': ('embed69.org', 5.5, 1.0, 250.0, 4),
      'AutoEmbed Fast': ('player.autoembed.me', 5.0, 1.0, 150.0, 1),
      'VidSrc': ('vidsrc.to', 4.5, 1.2, 190.0, 1),
      'VidPrime': ('vidprime.top', 4.2, 1.2, 240.0, 1),
      'VidSrc Su': ('vidsrc.su', 4.0, 1.2, 260.0, 1),
      'MoviesAPI': ('moviesapi.to', 3.8, 1.3, 270.0, 1),
      '2Embed': ('2embed.org', 3.5, 1.5, 330.0, 1),
    };
    for (final entry in baselineHosts.entries) {
      seeded.putIfAbsent(
        entry.key,
        () => AiServerTelemetry(
          serverKey: entry.key,
          baseHost: entry.value.$1,
          alphaSuccess: entry.value.$2,
          betaFailure: entry.value.$3,
          emaLatencyMs: entry.value.$4,
          castellanoVerifiedCount: entry.value.$5,
          totalAttempts: 3,
        ),
      );
    }

    state = state.copyWith(
      isInitialized: true,
      weights: snapshot.weights,
      serverTelemetry: Map.unmodifiable(seeded),
      trainingSamples: snapshot.samples,
    );

    _startAutonomousWatchdog();
  }

  void _startAutonomousWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer.periodic(const Duration(seconds: 45), (_) async {
      await _checkMemoryAndNetworkHealth();
    });
  }

  Future<void> _checkMemoryAndNetworkHealth() async {
    try {
      final metrics = AppImageCacheManager.getMetrics();
      if (metrics.maximumSizeBytes > 0 &&
          metrics.currentSizeBytes > (metrics.maximumSizeBytes * 0.90)) {
        AppImageCacheManager.onLowMemory();
        _logDecision(
          'Optimización VRAM/RAM',
          'ImageCache',
          'Uso de texturas >90% (${AppImageCacheManager.formatBytes(metrics.currentSizeBytes)}). Liberado preventivamente para 60fps.',
        );
      }
      final connectivity = RealDnsConnectivityService(startPolling: false);
      final online = await connectivity.isReallyConnected;
      connectivity.dispose();
      if (state.isNetworkOnline != online) {
        state = state.copyWith(
          isNetworkOnline: online,
          activeModeLabel: online ? 'IA Local Activa • Castellano ES' : 'IA Modo Offline/Resiliencia',
        );
      }
    } catch (_) {}
  }

  /// Races & re-orders VOD server candidates using parallel HTTP probing + trained ML model.
  Future<List<Map<String, String>>> prepareRankedLiveServers({
    required List<Map<String, String>> rawCandidates,
    required bool prefersCastellano,
    String? title,
    String? imdbId,
    CancelToken? cancelToken,
  }) async {
    if (rawCandidates.isEmpty) return const [];
    final healer = ref.read(aiNetworkHealerProvider);
    final sw = Stopwatch()..start();
    final probed = await healer.raceEmbedServers(
      candidates: rawCandidates,
      telemetryMap: state.serverTelemetry,
      weights: state.weights,
      prefersCastellano: prefersCastellano,
      cancelToken: cancelToken,
    );
    sw.stop();
    if (_isDisposed) return rawCandidates;

    final circuitNotifier = ref.read(vodServerCircuitBreakerProvider.notifier);
    final updatedMap = Map<String, AiServerTelemetry>.from(state.serverTelemetry);

    for (final p in probed) {
      final key = p.server['shortName'] ?? p.server['name'] ?? '';
      if (key.isEmpty) continue;
      if (!p.isHealthy && p.statusCode != null && p.statusCode! >= 400) {
        circuitNotifier.recordFailure(key);
        final prev = updatedMap[key] ??
            AiServerTelemetry(serverKey: key, baseHost: Uri.tryParse(p.server['url'] ?? '')?.host ?? key);
        updatedMap[key] = prev.copyWith(
          betaFailure: prev.betaFailure + 0.5,
          totalAttempts: prev.totalAttempts + 1,
          consecutiveFailures: prev.consecutiveFailures + 1,
        );
      }
    }

    final healthyCount = probed.where((p) => p.isHealthy).length;
    final top = probed.first;
    _logDecision(
      'Carrera Paralela ML',
      top.server['shortName'] ?? 'Mirror',
      '$healthyCount/${probed.length} activos en ${sw.elapsedMilliseconds}ms • ${top.hasCastellanoAudio ? "Castellano Verificado" : "Multi-Idioma"} (${title ?? imdbId ?? ""})',
      latencySavedMs: (probed.length - healthyCount) * 1800,
    );

    state = state.copyWith(serverTelemetry: Map.unmodifiable(updatedMap));
    return List.unmodifiable(probed.map((p) => p.server));
  }

  /// Records a completed playback/failure episode and runs online SGD weight optimization.
  Future<void> recordPlaybackEpisode({
    required String mediaId,
    required String title,
    required String contentType,
    required String serverKey,
    required AiServerOutcome outcome,
    int ttfbMs = 300,
    int startupMs = 450,
    double fpsAvg = 60.0,
    int stallCount = 0,
    String audioLangDetected = 'es-ES',
    bool subtitlesVerified = false,
    bool expectsCastellano = true,
  }) async {
    if (serverKey.trim().isEmpty) return;

    final reward = _mlEngine.computeReward(
      outcome: outcome,
      ttfbMs: ttfbMs,
      fpsAvg: fpsAvg,
      stallCount: stallCount,
      audioLangDetected: audioLangDetected,
      expectsCastellano: expectsCastellano,
    );

    final sample = AiTrainingSample(
      sampleId: 'smp_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      mediaId: mediaId,
      title: title,
      contentType: contentType,
      serverKey: serverKey,
      ttfbMs: ttfbMs,
      startupMs: startupMs,
      fpsAvg: fpsAvg,
      stallCount: stallCount,
      audioLangDetected: audioLangDetected,
      subtitlesVerified: subtitlesVerified,
      outcome: outcome,
      reward: reward,
    );

    final currentTelemetry = state.serverTelemetry[serverKey] ??
        AiServerTelemetry(serverKey: serverKey, baseHost: serverKey.toLowerCase());

    final newWeights = _mlEngine.updateOnlineWeights(
      weights: state.weights,
      telemetryBefore: currentTelemetry,
      reward: reward,
      prefersCastellano: expectsCastellano,
      serverDeclaresSpanish: serverKey.toLowerCase().contains('unlim') ||
          serverKey.toLowerCase().contains('embed69'),
    );

    final newTelemetry = _mlEngine.updateTelemetry(
      currentTelemetry,
      sample,
      prefersCastellano: expectsCastellano,
    );

    final updatedMap = Map<String, AiServerTelemetry>.from(state.serverTelemetry)
      ..[serverKey] = newTelemetry;
    final updatedSamples = [...state.trainingSamples, sample];
    final trimmed = updatedSamples.length > AiBrainStorage.maxStoredSamples
        ? updatedSamples.sublist(updatedSamples.length - AiBrainStorage.maxStoredSamples)
        : updatedSamples;

    final cb = ref.read(vodServerCircuitBreakerProvider.notifier);
    if (outcome == AiServerOutcome.success) {
      cb.recordSuccess(serverKey);
    } else {
      cb.recordFailure(serverKey);
    }

    state = state.copyWith(
      weights: newWeights,
      serverTelemetry: Map.unmodifiable(updatedMap),
      trainingSamples: List.unmodifiable(trimmed),
    );

    _logDecision(
      outcome == AiServerOutcome.success ? 'Aprendizaje Positivo ML' : 'Auto-Curación & Penalización',
      serverKey,
      'Resultado=${outcome.name} ($audioLangDetected, ${ttfbMs}ms, ${fpsAvg.toStringAsFixed(0)}fps) -> Recompensa=${reward.toStringAsFixed(2)}',
    );

    await _persist();
  }

  /// Runs a comprehensive active health scan across TMDB, Cinemeta, IPTORG M3U, and memory caches.
  Future<void> runFullDiagnosticsAndHeal() async {
    if (state.isHealing) return;
    state = state.copyWith(
      isHealing: true,
      activeModeLabel: 'IA Diagnosticando & Reparando...',
    );

    final dio = ref.read(dioProvider);
    final checkTargets = [
      ('TMDB España', 'https://api.themoviedb.org/3/configuration?api_key=4e44d9029b1270a757cddc766a1bcb63'),
      ('Cinemeta V3', 'https://v3-cinemeta.strem.io/manifest.json'),
      ('IPTV España M3U', 'https://iptv-org.github.io/iptv/countries/es.m3u'),
      ('UnlimPlay Castellano', 'https://unlimplay.com/f/embed/movie/tt1375666?lang=espa%C3%B1ol'),
      ('Embed69 ESP', 'https://embed69.org/f/tt1375666'),
      ('AutoEmbed Fast', 'https://player.autoembed.me/embed/movie/tt1375666'),
      ('VidSrc To', 'https://vidsrc.to/embed/movie/tt1375666'),
    ];

    int healthy = 0;
    final updatedMap = Map<String, AiServerTelemetry>.from(state.serverTelemetry);

    await Future.wait(checkTargets.map((target) async {
      final sw = Stopwatch()..start();
      try {
        final res = await dio.head<dynamic>(
          target.$2,
          options: Options(receiveTimeout: const Duration(seconds: 4)),
        );
        sw.stop();
        if ((res.statusCode ?? 0) >= 200 && (res.statusCode ?? 0) < 400) {
          healthy++;
          final prev = updatedMap[target.$1] ?? AiServerTelemetry(serverKey: target.$1, baseHost: target.$1);
          updatedMap[target.$1] = prev.copyWith(
            emaLatencyMs: sw.elapsedMilliseconds.toDouble(),
            alphaSuccess: prev.alphaSuccess + 0.5,
            clearCircuit: true,
            lastVerifiedAt: DateTime.now(),
          );
        }
      } catch (_) {
        sw.stop();
      }
    }));

    AppImageCacheManager.init();
    _logDecision(
      'Curación Completa de Sistema',
      'Fleet',
      '$healthy/${checkTargets.length} servicios troncales en línea (TMDB/Cinemeta/IPTV/Castellano)',
    );

    state = state.copyWith(
      isHealing: false,
      isNetworkOnline: healthy > 0,
      activeModeLabel: 'IA Local Activa • $healthy/${checkTargets.length} Rutas OK',
      serverTelemetry: Map.unmodifiable(updatedMap),
      lastHealAt: DateTime.now(),
    );
    await _persist();
  }

  /// Triggers an offline mini-batch training epoch on stored episodes to refine ranking weights.
  Future<void> retrainFromSamples() async {
    if (state.trainingSamples.isEmpty) return;
    final nextWeights = _mlEngine.retrainEpoch(
      currentWeights: state.weights,
      samples: state.trainingSamples,
      telemetryMap: state.serverTelemetry,
    );
    state = state.copyWith(weights: nextWeights);
    _logDecision(
      'Re-Entrenamiento SGD Completado',
      'Modelo v${nextWeights.trainedEpochs}',
      'Procesadas ${state.trainingSamples.length} muestras reales de sesión.',
    );
    await _persist();
  }

  String exportDatasetJson() {
    return ref.read(aiBrainStorageProvider).exportDatasetJson(
          AiBrainSnapshot(
            weights: state.weights,
            serverTelemetry: state.serverTelemetry,
            samples: state.trainingSamples,
          ),
        );
  }

  void _logDecision(String action, String target, String reason, {int? latencySavedMs}) {
    final event = AiDecisionEvent(
      timestamp: DateTime.now(),
      action: action,
      target: target,
      reason: reason,
      latencySavedMs: latencySavedMs,
    );
    AppLogger.instance.info('[AI Core] $action [$target]: $reason');
    final next = [event, ...state.recentDecisions];
    state = state.copyWith(recentDecisions: List.unmodifiable(next.take(60)));
  }

  Future<void> _persist() async {
    await ref.read(aiBrainStorageProvider).save(
          AiBrainSnapshot(
            weights: state.weights,
            serverTelemetry: state.serverTelemetry,
            samples: state.trainingSamples,
          ),
        );
  }
}
