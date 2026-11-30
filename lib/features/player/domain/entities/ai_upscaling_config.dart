import 'ai_upscaling_mode.dart';

/// Configuración inmutable del subsistema de superresolución y reescalado de video por IA local.
class AiUpscalingConfig {
  final bool enabled;
  final AiUpscalingMode mode;
  final double intensity;

  const AiUpscalingConfig({
    this.enabled = false,
    this.mode = AiUpscalingMode.off,
    this.intensity = 0.5,
  });

  const AiUpscalingConfig.off()
      : enabled = false,
        mode = AiUpscalingMode.off,
        intensity = 0.0;

  const AiUpscalingConfig.balanced([double intensity = 0.65])
      : enabled = true,
        mode = AiUpscalingMode.balanced,
        intensity = intensity > 1.0 ? 1.0 : (intensity < 0.0 ? 0.0 : intensity);

  const AiUpscalingConfig.sharp([double intensity = 0.80])
      : enabled = true,
        mode = AiUpscalingMode.sharp,
        intensity = intensity > 1.0 ? 1.0 : (intensity < 0.0 ? 0.0 : intensity);

  const AiUpscalingConfig.ultra([double intensity = 0.95])
      : enabled = true,
        mode = AiUpscalingMode.ultraAi,
        intensity = intensity > 1.0 ? 1.0 : (intensity < 0.0 ? 0.0 : intensity);

  AiUpscalingConfig copyWith({
    bool? enabled,
    AiUpscalingMode? mode,
    double? intensity,
  }) {
    final newIntensity = intensity ?? this.intensity;
    return AiUpscalingConfig(
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      intensity: newIntensity.clamp(0.0, 1.0),
    );
  }

  /// Genera las directivas de renderizado por GPU (Metal / Vulkan / GLSL) para libmpv.
  Map<String, String> toMpvProperties() {
    if (!enabled || mode == AiUpscalingMode.off) {
      return const {
        'scale': 'bilinear',
        'cscale': 'bilinear',
        'dscale': 'bilinear',
        'correct-downscaling': 'no',
        'linear-upscaling': 'yes',
        'scale-antiring': '0.0',
        'cscale-antiring': '0.0',
        'sigmoid-upscaling': 'no',
        'sharpen': '0.0',
      };
    }

    final clampedIntensity = intensity.clamp(0.0, 1.0);
    final antiring = (0.5 + clampedIntensity * 0.4).clamp(0.0, 1.0).toStringAsFixed(2);
    final sharpenVal = (clampedIntensity * 1.5).clamp(0.0, 2.0).toStringAsFixed(2);

    return {
      'scale': mode.scaleFilter,
      'cscale': mode.cscaleFilter,
      'dscale': 'mitchell',
      'sigmoid-upscaling': 'yes',
      'scale-antiring': antiring,
      'cscale-antiring': antiring,
      'correct-downscaling': 'yes',
      'linear-upscaling': 'no',
      'sharpen': sharpenVal,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiUpscalingConfig &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          mode == other.mode &&
          (intensity - other.intensity).abs() < 0.001;

  @override
  int get hashCode => enabled.hashCode ^ mode.hashCode ^ intensity.hashCode;
}
