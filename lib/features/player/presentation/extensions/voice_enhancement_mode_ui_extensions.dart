import 'package:flutter/material.dart';
import '../../domain/entities/voice_enhancement_mode.dart';

/// Extensiones de presentación para mapeo visual de iconos del modo de realce vocal.
extension VoiceEnhancementModeUiExtensions on VoiceEnhancementMode {
  IconData get icon {
    switch (this) {
      case VoiceEnhancementMode.off:
        return Icons.volume_off_rounded;
      case VoiceEnhancementMode.naturalVocal:
        return Icons.record_voice_over_rounded;
      case VoiceEnhancementMode.whisperBoost:
        return Icons.hearing_rounded;
      case VoiceEnhancementMode.aggressiveIsolation:
        return Icons.spatial_audio_off_rounded;
    }
  }
}
