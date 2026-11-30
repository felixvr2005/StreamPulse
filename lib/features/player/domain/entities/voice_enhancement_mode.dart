/// Modos de realce de claridad vocal y aislamiento de diálogos mediante IA ligera.
enum VoiceEnhancementMode {
  off,
  naturalVocal,
  whisperBoost,
  aggressiveIsolation;

  bool get isAiActive => this != VoiceEnhancementMode.off;

  String get label {
    switch (this) {
      case VoiceEnhancementMode.off:
        return 'Desactivado';
      case VoiceEnhancementMode.naturalVocal:
        return 'Vocal Natural';
      case VoiceEnhancementMode.whisperBoost:
        return 'Whisper Boost';
      case VoiceEnhancementMode.aggressiveIsolation:
        return 'Aislamiento Agresivo';
    }
  }

  String get description {
    switch (this) {
      case VoiceEnhancementMode.off:
        return 'Sin procesamiento acústico';
      case VoiceEnhancementMode.naturalVocal:
        return 'Realce vocal sutil y balanceado';
      case VoiceEnhancementMode.whisperBoost:
        return 'Amplificación de susurros y diálogos bajos';
      case VoiceEnhancementMode.aggressiveIsolation:
        return 'Supresión profunda de música y ruido de fondo';
    }
  }
}
