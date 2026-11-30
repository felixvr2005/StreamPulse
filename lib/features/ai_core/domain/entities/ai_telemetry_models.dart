import 'package:flutter/foundation.dart';

/// Outcome of a stream / server connection or playback attempt observed by the local AI.
enum AiServerOutcome {
  success,
  blackScreen,
  timeout,
  httpError,
  latinoWrongAudio,
  botChallenge,
  freeze,
}

/// Persistent per-server telemetry and Bayesian bandit statistics.
@immutable
class AiServerTelemetry {
  final String serverKey;
  final String baseHost;
  final double alphaSuccess;
  final double betaFailure;
  final double emaLatencyMs;
  final int totalAttempts;
  final int blackScreenCount;
  final int timeoutCount;
  final int latinoMismatchCount;
  final int castellanoVerifiedCount;
  final double avgFps;
  final int consecutiveFailures;
  final DateTime? circuitOpenUntil;
  final DateTime? lastVerifiedAt;

  const AiServerTelemetry({
    required this.serverKey,
    required this.baseHost,
    this.alphaSuccess = 2.0,
    this.betaFailure = 1.0,
    this.emaLatencyMs = 450.0,
    this.totalAttempts = 0,
    this.blackScreenCount = 0,
    this.timeoutCount = 0,
    this.latinoMismatchCount = 0,
    this.castellanoVerifiedCount = 0,
    this.avgFps = 60.0,
    this.consecutiveFailures = 0,
    this.circuitOpenUntil,
    this.lastVerifiedAt,
  });

  double get successRate => alphaSuccess / (alphaSuccess + betaFailure);
  double get blackScreenRate => totalAttempts == 0 ? 0.0 : (blackScreenCount / totalAttempts).clamp(0.0, 1.0);
  double get castellanoConfidence => totalAttempts == 0
      ? 0.5
      : ((castellanoVerifiedCount - latinoMismatchCount * 2.0) / totalAttempts).clamp(-1.0, 1.0);

  bool get isCircuitOpen => circuitOpenUntil != null && DateTime.now().isBefore(circuitOpenUntil!);

  AiServerTelemetry copyWith({
    double? alphaSuccess,
    double? betaFailure,
    double? emaLatencyMs,
    int? totalAttempts,
    int? blackScreenCount,
    int? timeoutCount,
    int? latinoMismatchCount,
    int? castellanoVerifiedCount,
    double? avgFps,
    int? consecutiveFailures,
    DateTime? circuitOpenUntil,
    bool clearCircuit = false,
    DateTime? lastVerifiedAt,
  }) {
    return AiServerTelemetry(
      serverKey: serverKey,
      baseHost: baseHost,
      alphaSuccess: alphaSuccess ?? this.alphaSuccess,
      betaFailure: betaFailure ?? this.betaFailure,
      emaLatencyMs: emaLatencyMs ?? this.emaLatencyMs,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      blackScreenCount: blackScreenCount ?? this.blackScreenCount,
      timeoutCount: timeoutCount ?? this.timeoutCount,
      latinoMismatchCount: latinoMismatchCount ?? this.latinoMismatchCount,
      castellanoVerifiedCount: castellanoVerifiedCount ?? this.castellanoVerifiedCount,
      avgFps: avgFps ?? this.avgFps,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      circuitOpenUntil: clearCircuit ? null : (circuitOpenUntil ?? this.circuitOpenUntil),
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'serverKey': serverKey,
        'baseHost': baseHost,
        'alphaSuccess': alphaSuccess,
        'betaFailure': betaFailure,
        'emaLatencyMs': emaLatencyMs,
        'totalAttempts': totalAttempts,
        'blackScreenCount': blackScreenCount,
        'timeoutCount': timeoutCount,
        'latinoMismatchCount': latinoMismatchCount,
        'castellanoVerifiedCount': castellanoVerifiedCount,
        'avgFps': avgFps,
        'consecutiveFailures': consecutiveFailures,
        'circuitOpenUntil': circuitOpenUntil?.toIso8601String(),
        'lastVerifiedAt': lastVerifiedAt?.toIso8601String(),
      };

  factory AiServerTelemetry.fromJson(Map<String, dynamic> json) {
    return AiServerTelemetry(
      serverKey: json['serverKey'] as String? ?? '',
      baseHost: json['baseHost'] as String? ?? '',
      alphaSuccess: (json['alphaSuccess'] as num?)?.toDouble() ?? 2.0,
      betaFailure: (json['betaFailure'] as num?)?.toDouble() ?? 1.0,
      emaLatencyMs: (json['emaLatencyMs'] as num?)?.toDouble() ?? 450.0,
      totalAttempts: (json['totalAttempts'] as num?)?.toInt() ?? 0,
      blackScreenCount: (json['blackScreenCount'] as num?)?.toInt() ?? 0,
      timeoutCount: (json['timeoutCount'] as num?)?.toInt() ?? 0,
      latinoMismatchCount: (json['latinoMismatchCount'] as num?)?.toInt() ?? 0,
      castellanoVerifiedCount: (json['castellanoVerifiedCount'] as num?)?.toInt() ?? 0,
      avgFps: (json['avgFps'] as num?)?.toDouble() ?? 60.0,
      consecutiveFailures: (json['consecutiveFailures'] as num?)?.toInt() ?? 0,
      circuitOpenUntil: json['circuitOpenUntil'] != null
          ? DateTime.tryParse(json['circuitOpenUntil'].toString())
          : null,
      lastVerifiedAt: json['lastVerifiedAt'] != null
          ? DateTime.tryParse(json['lastVerifiedAt'].toString())
          : null,
    );
  }
}

/// Online Stochastic Gradient Descent (SGD) feature weights for ranking servers & routes.
@immutable
class AiModelWeights {
  final double wLatency;
  final double wSuccessRate;
  final double wCastellano;
  final double wNoBlackScreen;
  final double wFpsStability;
  final double bias;
  final double learningRate;
  final int trainedEpochs;
  final int totalSamples;

  const AiModelWeights({
    this.wLatency = 1.45,
    this.wSuccessRate = 2.10,
    this.wCastellano = 2.60,
    this.wNoBlackScreen = 1.85,
    this.wFpsStability = 0.90,
    this.bias = 0.15,
    this.learningRate = 0.06,
    this.trainedEpochs = 1,
    this.totalSamples = 0,
  });

  AiModelWeights copyWith({
    double? wLatency,
    double? wSuccessRate,
    double? wCastellano,
    double? wNoBlackScreen,
    double? wFpsStability,
    double? bias,
    double? learningRate,
    int? trainedEpochs,
    int? totalSamples,
  }) {
    return AiModelWeights(
      wLatency: wLatency ?? this.wLatency,
      wSuccessRate: wSuccessRate ?? this.wSuccessRate,
      wCastellano: wCastellano ?? this.wCastellano,
      wNoBlackScreen: wNoBlackScreen ?? this.wNoBlackScreen,
      wFpsStability: wFpsStability ?? this.wFpsStability,
      bias: bias ?? this.bias,
      learningRate: learningRate ?? this.learningRate,
      trainedEpochs: trainedEpochs ?? this.trainedEpochs,
      totalSamples: totalSamples ?? this.totalSamples,
    );
  }

  Map<String, dynamic> toJson() => {
        'wLatency': wLatency,
        'wSuccessRate': wSuccessRate,
        'wCastellano': wCastellano,
        'wNoBlackScreen': wNoBlackScreen,
        'wFpsStability': wFpsStability,
        'bias': bias,
        'learningRate': learningRate,
        'trainedEpochs': trainedEpochs,
        'totalSamples': totalSamples,
      };

  factory AiModelWeights.fromJson(Map<String, dynamic> json) {
    return AiModelWeights(
      wLatency: (json['wLatency'] as num?)?.toDouble() ?? 1.45,
      wSuccessRate: (json['wSuccessRate'] as num?)?.toDouble() ?? 2.10,
      wCastellano: (json['wCastellano'] as num?)?.toDouble() ?? 2.60,
      wNoBlackScreen: (json['wNoBlackScreen'] as num?)?.toDouble() ?? 1.85,
      wFpsStability: (json['wFpsStability'] as num?)?.toDouble() ?? 0.90,
      bias: (json['bias'] as num?)?.toDouble() ?? 0.15,
      learningRate: (json['learningRate'] as num?)?.toDouble() ?? 0.06,
      trainedEpochs: (json['trainedEpochs'] as num?)?.toInt() ?? 1,
      totalSamples: (json['totalSamples'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Structured training record stored locally so Felix's real device sessions can train
/// and export models across future releases.
@immutable
class AiTrainingSample {
  final String sampleId;
  final DateTime timestamp;
  final String mediaId;
  final String title;
  final String contentType; // 'movie' | 'tv' | 'live'
  final String serverKey;
  final int ttfbMs;
  final int startupMs;
  final double fpsAvg;
  final int stallCount;
  final String audioLangDetected; // 'es-ES' | 'es-419' | 'en' | 'unknown'
  final bool subtitlesVerified;
  final AiServerOutcome outcome;
  final double reward;

  const AiTrainingSample({
    required this.sampleId,
    required this.timestamp,
    required this.mediaId,
    required this.title,
    required this.contentType,
    required this.serverKey,
    required this.ttfbMs,
    required this.startupMs,
    required this.fpsAvg,
    required this.stallCount,
    required this.audioLangDetected,
    required this.subtitlesVerified,
    required this.outcome,
    required this.reward,
  });

  Map<String, dynamic> toJson() => {
        'sampleId': sampleId,
        'timestamp': timestamp.toIso8601String(),
        'mediaId': mediaId,
        'title': title,
        'contentType': contentType,
        'serverKey': serverKey,
        'ttfbMs': ttfbMs,
        'startupMs': startupMs,
        'fpsAvg': fpsAvg,
        'stallCount': stallCount,
        'audioLangDetected': audioLangDetected,
        'subtitlesVerified': subtitlesVerified,
        'outcome': outcome.name,
        'reward': reward,
      };

  factory AiTrainingSample.fromJson(Map<String, dynamic> json) {
    final outName = json['outcome'] as String? ?? 'success';
    final outcome = AiServerOutcome.values.firstWhere(
      (e) => e.name == outName,
      orElse: () => AiServerOutcome.httpError,
    );
    return AiTrainingSample(
      sampleId: json['sampleId'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      mediaId: json['mediaId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      contentType: json['contentType'] as String? ?? 'movie',
      serverKey: json['serverKey'] as String? ?? '',
      ttfbMs: (json['ttfbMs'] as num?)?.toInt() ?? 0,
      startupMs: (json['startupMs'] as num?)?.toInt() ?? 0,
      fpsAvg: (json['fpsAvg'] as num?)?.toDouble() ?? 60.0,
      stallCount: (json['stallCount'] as num?)?.toInt() ?? 0,
      audioLangDetected: json['audioLangDetected'] as String? ?? 'unknown',
      subtitlesVerified: json['subtitlesVerified'] as bool? ?? false,
      outcome: outcome,
      reward: (json['reward'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Real-time log event of autonomous actions performed by StreamPulse AI Copilot.
@immutable
class AiDecisionEvent {
  final DateTime timestamp;
  final String action;
  final String target;
  final String reason;
  final int? latencySavedMs;

  const AiDecisionEvent({
    required this.timestamp,
    required this.action,
    required this.target,
    required this.reason,
    this.latencySavedMs,
  });
}
