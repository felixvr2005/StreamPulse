import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ai_upscaling_config.dart';
import '../../domain/entities/ai_upscaling_mode.dart';
import '../../domain/entities/gpu_decoder_profile.dart';
import '../../domain/entities/hardware_acceleration_mode.dart';
import '../../domain/entities/player_buffer_config.dart';
import '../../domain/entities/video_aspect_ratio.dart';

/// Modal flotante para ajustes de visualización, escala de pantalla,
/// velocidad, perfil de búfer dinámico, aceleración por hardware y HDR Tone Mapping (Prompt 70 & 71).
class DisplaySettingsSheet extends StatelessWidget {
  final VideoAspectRatio currentAspectRatio;
  final double currentSpeed;
  final PlayerBufferConfig currentBufferConfig;
  final bool isHdrToneMappingEnabled;
  final HardwareAccelerationMode currentHwMode;
  final GpuDecoderProfile activeDecoderProfile;
  final AiUpscalingConfig currentAiUpscalingConfig;
  final ValueChanged<VideoAspectRatio> onAspectRatioChanged;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<PlayerBufferConfig> onBufferConfigChanged;
  final ValueChanged<bool> onHdrToggle;
  final ValueChanged<HardwareAccelerationMode> onHwModeChanged;
  final ValueChanged<AiUpscalingConfig> onAiUpscalingChanged;

  const DisplaySettingsSheet({
    super.key,
    required this.currentAspectRatio,
    required this.currentSpeed,
    required this.currentBufferConfig,
    required this.isHdrToneMappingEnabled,
    this.currentHwMode = HardwareAccelerationMode.auto,
    this.activeDecoderProfile = GpuDecoderProfile.none,
    this.currentAiUpscalingConfig = const AiUpscalingConfig.off(),
    required this.onAspectRatioChanged,
    required this.onSpeedChanged,
    required this.onBufferConfigChanged,
    required this.onHdrToggle,
    required this.onHwModeChanged,
    required this.onAiUpscalingChanged,
  });

  static void show({
    required BuildContext context,
    required VideoAspectRatio currentAspectRatio,
    required double currentSpeed,
    required PlayerBufferConfig currentBufferConfig,
    required bool isHdrToneMappingEnabled,
    HardwareAccelerationMode currentHwMode = HardwareAccelerationMode.auto,
    GpuDecoderProfile activeDecoderProfile = GpuDecoderProfile.none,
    AiUpscalingConfig currentAiUpscalingConfig = const AiUpscalingConfig.off(),
    required ValueChanged<VideoAspectRatio> onAspectRatioChanged,
    required ValueChanged<double> onSpeedChanged,
    required ValueChanged<PlayerBufferConfig> onBufferConfigChanged,
    required ValueChanged<bool> onHdrToggle,
    required ValueChanged<HardwareAccelerationMode> onHwModeChanged,
    required ValueChanged<AiUpscalingConfig> onAiUpscalingChanged,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DisplaySettingsSheet(
        currentAspectRatio: currentAspectRatio,
        currentSpeed: currentSpeed,
        currentBufferConfig: currentBufferConfig,
        isHdrToneMappingEnabled: isHdrToneMappingEnabled,
        currentHwMode: currentHwMode,
        activeDecoderProfile: activeDecoderProfile,
        currentAiUpscalingConfig: currentAiUpscalingConfig,
        onAspectRatioChanged: onAspectRatioChanged,
        onSpeedChanged: onSpeedChanged,
        onBufferConfigChanged: onBufferConfigChanged,
        onHdrToggle: onHdrToggle,
        onHwModeChanged: onHwModeChanged,
        onAiUpscalingChanged: onAiUpscalingChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E26),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildTitleBar(),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHardwareAccelerationSection(),
                    const SizedBox(height: 16),
                    _buildAiUpscalingSection(),
                    const SizedBox(height: 16),
                    _buildAspectRatioSection(),
                    const SizedBox(height: 16),
                    _buildSpeedSection(),
                    const SizedBox(height: 16),
                    _buildBufferSection(),
                    const SizedBox(height: 16),
                    _buildHdrSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitleBar() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.tune_rounded, color: AppTheme.primary, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ajustes de Visualización & Motor GPU',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHardwareAccelerationSection() {
    if (kIsWeb) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: const Row(
          children: [
            Icon(Icons.language_rounded, color: AppTheme.primary, size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Motor Web HTML5 / WebGL Activo',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'La aceleración GPU está delegada al pipeline del navegador (HTML5 / WebCodecs). Los filtros de nitidez, aspecto y contraste operan en tiempo real.',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final modes = [
      (
        HardwareAccelerationMode.auto,
        'Automático (Recomendado)',
        'Negociación con driver GPU (auto-safe) con fallback transparente',
      ),
      (
        HardwareAccelerationMode.forcedGpu,
        'GPU Forzado (Cero Copias)',
        'Direct Rendering en VRAM (AV1, HEVC, DoVi P7/P8, HDR10+)',
      ),
      (
        HardwareAccelerationMode.safe,
        'Modo Seguro (Compatibilidad)',
        'Copia intermedia en RAM para GPUs o drivers con fallos gráficos',
      ),
      (
        HardwareAccelerationMode.software,
        'Software (Solo CPU)',
        'Motor multihilo dav1d / libavcodec optimizado',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'ACELERACIÓN GPU & CÓDECS PESADOS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (activeDecoderProfile != GpuDecoderProfile.none)
              _buildActiveDecoderPill(),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Soporte nativo: AV1 • HEVC (H.265) • Dolby Vision P7/P8 • HDR10+',
          style: TextStyle(color: Colors.white54, fontSize: 11),
        ),
        const SizedBox(height: 8),
        ...modes.map((item) => _buildHwOptionTile(item.$1, item.$2, item.$3)),
      ],
    );
  }

  Widget _buildHwOptionTile(HardwareAccelerationMode mode, String title, String desc) {
    final isSelected = currentHwMode == mode;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          dense: true,
          leading: Icon(
            isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: isSelected ? AppTheme.primary : Colors.white38,
            size: 20,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            desc,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          onTap: () => onHwModeChanged(mode),
        ),
      ),
    );
  }

  Widget _buildActiveDecoderPill() {
    final isGpu = activeDecoderProfile.isGpuAccelerated;
    final color = isGpu ? const Color(0xFF00E676) : Colors.amber;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isGpu ? Icons.memory_rounded : Icons.developer_board_rounded,
              color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            activeDecoderProfile.displayName,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectRatioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RELACIÓN DE ASPECTO Y ESCALA',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: VideoAspectRatio.values.map((ratio) {
            final isSelected = currentAspectRatio == ratio;
            return ChoiceChip(
              label: Text(ratio.label),
              selected: isSelected,
              selectedColor: AppTheme.primary,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => onAspectRatioChanged(ratio),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSpeedSection() {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VELOCIDAD DE REPRODUCCIÓN',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: speeds.map((speed) {
            final isSelected = (currentSpeed - speed).abs() < 0.05;
            return ChoiceChip(
              label: Text('${speed}x'),
              selected: isSelected,
              selectedColor: AppTheme.primary,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => onSpeedChanged(speed),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBufferSection() {
    final bufferProfiles = [
      (
        'Estándar (64MB)',
        const PlayerBufferConfig.standard(),
        'Equilibrado para Wi-Fi doméstico y transmisiones FHD',
      ),
      (
        '4K Ultra HD (128MB)',
        const PlayerBufferConfig.ultraHd4k(),
        'Caché extendido anti-tirones para archivos pesados y 4K HDR',
      ),
      (
        'Baja Latencia (32MB)',
        const PlayerBufferConfig.lowBandwidth(),
        'Arranque instantáneo optimizado para redes móviles o débiles',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PERFIL DE BÚFER DINÁMICO & ANTI-STUTTER',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        ...bufferProfiles.map((item) => _buildBufferOptionTile(item.$2, item.$1, item.$3)),
      ],
    );
  }

  Widget _buildBufferOptionTile(PlayerBufferConfig config, String title, String desc) {
    final isSelected = currentBufferConfig.demuxerMaxBytes == config.demuxerMaxBytes;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          dense: true,
          leading: Icon(
            isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: isSelected ? AppTheme.primary : Colors.white38,
            size: 20,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            desc,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          onTap: () => onBufferConfigChanged(config),
        ),
      ),
    );
  }

  Widget _buildHdrSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Material(
        color: Colors.transparent,
        child: SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Mapeo de Tonos HDR & Dolby Vision',
            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          subtitle: const Text(
            kIsWeb
                ? 'Gestión de color y rango dinámico administrado por el espacio de color del navegador.'
                : 'Procesamiento RPU de Dolby Vision y adaptación de luminancia HDR10+ con Spline/BT.2446a.',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          value: isHdrToneMappingEnabled,
          activeThumbColor: const Color(0xFF00E676),
          onChanged: onHdrToggle,
        ),
      ),
    );
  }

  Widget _buildAiUpscalingSection() {
    final isEnabled = currentAiUpscalingConfig.enabled;
    const accentPurple = Color(0xFF8C52FF);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isEnabled
            ? accentPurple.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnabled
              ? accentPurple.withValues(alpha: 0.35)
              : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: accentPurple, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'SUPER-RESOLUCIÓN & NITIDEZ IA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Switch(
                value: isEnabled,
                activeThumbColor: accentPurple,
                activeTrackColor: accentPurple.withValues(alpha: 0.35),
                onChanged: (val) {
                  onAiUpscalingChanged(
                    currentAiUpscalingConfig.copyWith(
                      enabled: val,
                      intensity: currentAiUpscalingConfig.intensity > 0
                          ? currentAiUpscalingConfig.intensity
                          : 0.65,
                      mode: val && currentAiUpscalingConfig.mode == AiUpscalingMode.off
                          ? AiUpscalingMode.balanced
                          : null,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            kIsWeb
                ? 'Filtro de nitidez y contraste en tiempo real vía renderizado. En nativo activa FSR / EWA LanczosSharp.'
                : 'Reconstrucción FSR / EWA LanczosSharp con Sigmoid curve sin desincronizar audio.',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          if (isEnabled) ...[
            const SizedBox(height: 12),
            _buildAiModeSelector(accentPurple),
            const SizedBox(height: 10),
            _buildIntensitySlider(accentPurple),
          ],
        ],
      ),
    );
  }

  Widget _buildAiModeSelector(Color accentPurple) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildAiModeChip(
            label: 'FSR CAS',
            mode: AiUpscalingMode.balanced,
            accentColor: accentPurple,
          ),
          const SizedBox(width: 8),
          _buildAiModeChip(
            label: 'EWA Lanczos',
            mode: AiUpscalingMode.sharp,
            accentColor: accentPurple,
          ),
          const SizedBox(width: 8),
          _buildAiModeChip(
            label: 'Ultra IA',
            mode: AiUpscalingMode.ultraAi,
            accentColor: accentPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildIntensitySlider(Color accentPurple) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Intensidad de Realce:',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              '${(currentAiUpscalingConfig.intensity * 100).toInt()}%',
              style: TextStyle(
                color: accentPurple,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: accentPurple,
            thumbColor: accentPurple,
            inactiveTrackColor: Colors.white12,
            trackHeight: 3.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
          child: Slider(
            value: currentAiUpscalingConfig.intensity.clamp(0.1, 1.0),
            min: 0.1,
            max: 1.0,
            divisions: 18,
            onChanged: (val) {
              onAiUpscalingChanged(
                currentAiUpscalingConfig.copyWith(intensity: val),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAiModeChip({
    required String label,
    required AiUpscalingMode mode,
    required Color accentColor,
  }) {
    final isSelected = currentAiUpscalingConfig.mode == mode;
    return GestureDetector(
      onTap: () {
        onAiUpscalingChanged(
          currentAiUpscalingConfig.copyWith(mode: mode, enabled: true),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white12,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
