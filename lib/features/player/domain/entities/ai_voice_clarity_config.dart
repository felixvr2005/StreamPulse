import 'package:flutter/foundation.dart';

import 'voice_enhancement_mode.dart';

/// Configuración inmutable para el realce vocal y whisper boost inteligente.
@immutable
class AiVoiceClarityConfig {
  static const double minIntensity = 0.0;
  static const double maxIntensity = 1.0;

  static const double minWhisperGainDb = 0.0;
  static const double maxWhisperGainDb = 24.0;

  static const double minNoiseSuppression = 0.0;
  static const double maxNoiseSuppression = 1.0;

  final bool enabled;
  final VoiceEnhancementMode mode;
  final double intensity;
  final double whisperGainDb;
  final bool voiceBandBoost;
  final double noiseSuppressionLevel;
  final bool dialogueNormalized;

  const AiVoiceClarityConfig({
    this.enabled = false,
    this.mode = VoiceEnhancementMode.off,
    double intensity = 0.0,
    double whisperGainDb = 0.0,
    this.voiceBandBoost = false,
    double noiseSuppressionLevel = 0.0,
    this.dialogueNormalized = false,
  })  : intensity = intensity < minIntensity
            ? minIntensity
            : (intensity > maxIntensity ? maxIntensity : intensity),
        whisperGainDb = whisperGainDb < minWhisperGainDb
            ? minWhisperGainDb
            : (whisperGainDb > maxWhisperGainDb ? maxWhisperGainDb : whisperGainDb),
        noiseSuppressionLevel = noiseSuppressionLevel < minNoiseSuppression
            ? minNoiseSuppression
            : (noiseSuppressionLevel > maxNoiseSuppression
                ? maxNoiseSuppression
                : noiseSuppressionLevel);

  const AiVoiceClarityConfig.off()
      : this(
          enabled: false,
          mode: VoiceEnhancementMode.off,
          intensity: 0.0,
          whisperGainDb: 0.0,
          voiceBandBoost: false,
          noiseSuppressionLevel: 0.0,
          dialogueNormalized: false,
        );

  const AiVoiceClarityConfig.natural()
      : this(
          enabled: true,
          mode: VoiceEnhancementMode.naturalVocal,
          intensity: 0.5,
          whisperGainDb: 3.0,
          voiceBandBoost: true,
          noiseSuppressionLevel: 0.3,
          dialogueNormalized: true,
        );

  const AiVoiceClarityConfig.whisperBoost()
      : this(
          enabled: true,
          mode: VoiceEnhancementMode.whisperBoost,
          intensity: 0.85,
          whisperGainDb: 9.0,
          voiceBandBoost: true,
          noiseSuppressionLevel: 0.5,
          dialogueNormalized: true,
        );

  const AiVoiceClarityConfig.aggressive()
      : this(
          enabled: true,
          mode: VoiceEnhancementMode.aggressiveIsolation,
          intensity: 1.0,
          whisperGainDb: 12.0,
          voiceBandBoost: true,
          noiseSuppressionLevel: 0.8,
          dialogueNormalized: true,
        );

  factory AiVoiceClarityConfig.forMode(VoiceEnhancementMode mode) {
    switch (mode) {
      case VoiceEnhancementMode.off:
        return const AiVoiceClarityConfig.off();
      case VoiceEnhancementMode.naturalVocal:
        return const AiVoiceClarityConfig.natural();
      case VoiceEnhancementMode.whisperBoost:
        return const AiVoiceClarityConfig.whisperBoost();
      case VoiceEnhancementMode.aggressiveIsolation:
        return const AiVoiceClarityConfig.aggressive();
    }
  }

  AiVoiceClarityConfig copyWith({
    bool? enabled,
    VoiceEnhancementMode? mode,
    double? intensity,
    double? whisperGainDb,
    bool? voiceBandBoost,
    double? noiseSuppressionLevel,
    bool? dialogueNormalized,
  }) {
    return AiVoiceClarityConfig(
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      intensity: intensity ?? this.intensity,
      whisperGainDb: whisperGainDb ?? this.whisperGainDb,
      voiceBandBoost: voiceBandBoost ?? this.voiceBandBoost,
      noiseSuppressionLevel: noiseSuppressionLevel ?? this.noiseSuppressionLevel,
      dialogueNormalized: dialogueNormalized ?? this.dialogueNormalized,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiVoiceClarityConfig &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          mode == other.mode &&
          intensity == other.intensity &&
          whisperGainDb == other.whisperGainDb &&
          voiceBandBoost == other.voiceBandBoost &&
          noiseSuppressionLevel == other.noiseSuppressionLevel &&
          dialogueNormalized == other.dialogueNormalized;

  @override
  int get hashCode => Object.hash(
        enabled,
        mode,
        intensity,
        whisperGainDb,
        voiceBandBoost,
        noiseSuppressionLevel,
        dialogueNormalized,
      );

  @override
  String toString() =>
      'AiVoiceClarityConfig(enabled: $enabled, mode: ${mode.name}, intensity: $intensity, whisperGainDb: $whisperGainDb, voiceBandBoost: $voiceBandBoost, noiseSuppression: $noiseSuppressionLevel)';
}
