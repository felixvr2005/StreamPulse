import 'package:flutter/foundation.dart';

import '../services/audio_filter_graph_builder.dart';
import 'ai_voice_clarity_config.dart';
import 'audio_hardware_profile.dart';
import 'voice_enhancement_mode.dart';

/// Configuración acústica, sincronización labial y realce vocal inteligente por hardware.
@immutable
class AudioHardwareConfig {
  static const double minDelayMs = -2000.0;
  static const double maxDelayMs = 2000.0;

  static const double bluetoothPresetMs = 150.0;
  static const double hdmiArcPresetMs = -40.0;
  static const double toslinkPresetMs = 50.0;

  final AudioHardwareProfile profile;
  final double delayMs;
  final bool dialogueEnhancement;
  final bool passthrough;
  final bool pitchCorrection;
  final AiVoiceClarityConfig voiceClarity;

  const AudioHardwareConfig({
    this.profile = AudioHardwareProfile.stereo,
    double delayMs = 0.0,
    this.dialogueEnhancement = false,
    this.passthrough = false,
    this.pitchCorrection = true,
    this.voiceClarity = const AiVoiceClarityConfig.off(),
  }) : delayMs = delayMs < minDelayMs
            ? minDelayMs
            : (delayMs > maxDelayMs ? maxDelayMs : delayMs);

  const AudioHardwareConfig.standard({
    double delayMs = 0.0,
    AiVoiceClarityConfig voiceClarity = const AiVoiceClarityConfig.off(),
  }) : this(
          profile: AudioHardwareProfile.stereo,
          delayMs: delayMs,
          dialogueEnhancement: false,
          passthrough: false,
          pitchCorrection: true,
          voiceClarity: voiceClarity,
        );

  const AudioHardwareConfig.soundbar({
    double delayMs = -40.0,
    AiVoiceClarityConfig voiceClarity = const AiVoiceClarityConfig.off(),
  }) : this(
          profile: AudioHardwareProfile.soundbarArc,
          delayMs: delayMs,
          dialogueEnhancement: true,
          passthrough: false,
          pitchCorrection: true,
          voiceClarity: voiceClarity,
        );

  const AudioHardwareConfig.surround51({
    double delayMs = 0.0,
    AiVoiceClarityConfig voiceClarity = const AiVoiceClarityConfig.off(),
  }) : this(
          profile: AudioHardwareProfile.surround51,
          delayMs: delayMs,
          dialogueEnhancement: false,
          passthrough: false,
          pitchCorrection: true,
          voiceClarity: voiceClarity,
        );

  const AudioHardwareConfig.surround71({
    double delayMs = 0.0,
    AiVoiceClarityConfig voiceClarity = const AiVoiceClarityConfig.off(),
  }) : this(
          profile: AudioHardwareProfile.surround71,
          delayMs: delayMs,
          dialogueEnhancement: false,
          passthrough: false,
          pitchCorrection: true,
          voiceClarity: voiceClarity,
        );

  const AudioHardwareConfig.passthrough({
    double delayMs = 0.0,
    AiVoiceClarityConfig voiceClarity = const AiVoiceClarityConfig.off(),
  }) : this(
          profile: AudioHardwareProfile.passthroughBitstream,
          delayMs: delayMs,
          dialogueEnhancement: false,
          passthrough: true,
          pitchCorrection: true,
          voiceClarity: voiceClarity,
        );

  AudioHardwareConfig copyWith({
    AudioHardwareProfile? profile,
    double? delayMs,
    bool? dialogueEnhancement,
    bool? passthrough,
    bool? pitchCorrection,
    AiVoiceClarityConfig? voiceClarity,
  }) {
    return AudioHardwareConfig(
      profile: profile ?? this.profile,
      delayMs: delayMs ?? this.delayMs,
      dialogueEnhancement: dialogueEnhancement ?? this.dialogueEnhancement,
      passthrough: passthrough ?? this.passthrough,
      pitchCorrection: pitchCorrection ?? this.pitchCorrection,
      voiceClarity: voiceClarity ?? this.voiceClarity,
    );
  }

  bool get isBitstream =>
      passthrough || profile == AudioHardwareProfile.passthroughBitstream;

  String _compileAudioFilters(bool isBitstream) {
    if (isBitstream) return '';

    final filterParts = <String>[];

    if (dialogueEnhancement) {
      filterParts.add('acompressor=threshold=-21dB:ratio=3:attack=5:release=50:makeup=2dB');
    }

    if (voiceClarity.enabled && voiceClarity.mode != VoiceEnhancementMode.off) {
      final clarityGraph = const AudioFilterGraphBuilder().buildLavfiFilterString(voiceClarity);
      if (clarityGraph.startsWith('lavfi=[') && clarityGraph.endsWith(']')) {
        final inner = clarityGraph.substring(7, clarityGraph.length - 1);
        if (inner.isNotEmpty) {
          filterParts.add(inner);
        }
      }
    }

    if (filterParts.isEmpty) return '';
    return 'lavfi=[${filterParts.join(',')}]';
  }

  /// Mapea la configuración acústica a propiedades nativas directas de libmpv.
  Map<String, String> toMpvProperties() {
    final seconds = delayMs / 1000.0;
    final isDownmix = profile == AudioHardwareProfile.stereo ||
        profile == AudioHardwareProfile.soundbarArc;

    final isBitstream = passthrough ||
        profile == AudioHardwareProfile.passthroughBitstream;

    final spdifValue = isBitstream
        ? (profile.spdifCodecs != 'no'
            ? profile.spdifCodecs
            : 'ac3,eac3,dts-hd,truehd')
        : 'no';

    return {
      'audio-delay': seconds.toStringAsFixed(3),
      'audio-pitch-correction': pitchCorrection ? 'yes' : 'no',
      'audio-channels': profile.mpvChannels,
      'audio-spdif': spdifValue,
      'ad-lavc-downmix': isDownmix ? 'yes' : 'no',
      'af': _compileAudioFilters(isBitstream),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioHardwareConfig &&
          runtimeType == other.runtimeType &&
          profile == other.profile &&
          delayMs == other.delayMs &&
          dialogueEnhancement == other.dialogueEnhancement &&
          passthrough == other.passthrough &&
          pitchCorrection == other.pitchCorrection &&
          voiceClarity == other.voiceClarity;

  @override
  int get hashCode => Object.hash(
        profile,
        delayMs,
        dialogueEnhancement,
        passthrough,
        pitchCorrection,
        voiceClarity,
      );

  @override
  String toString() =>
      'AudioHardwareConfig(profile: ${profile.name}, delay: ${delayMs}ms, dialogue: $dialogueEnhancement, passthrough: $passthrough, voiceClarity: $voiceClarity)';
}
