import 'package:flutter/material.dart';

import '../../domain/entities/video_playback_stats.dart';

/// HUD de telemetría y diagnóstico en tiempo real del motor nativo libmpv y GPU.
///
/// Muestra FPS, fotogramas perdidos, códecs (AV1, HEVC), decodificador GPU nativo,
/// formato HDR (Dolby Vision P7/P8, HDR10+), Direct Rendering (Zero-Copy) y estado térmico.
class VideoEngineStatsOverlay extends StatelessWidget {
  final VideoPlaybackStats stats;
  final VoidCallback onClose;

  const VideoEngineStatsOverlay({
    super.key,
    required this.stats,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 290,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height - 80,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const Divider(color: Colors.white24, height: 14),
                  _buildMetricRow('Resolución', stats.resolution),
              _buildMetricRow(
                'FPS',
                '${stats.fps.toStringAsFixed(1)} fps',
                highlight: stats.fps >= 58,
              ),
              _buildMetricRow(
                'Frames Perdidos',
                '${stats.droppedFrames}',
                isWarning: stats.droppedFrames > 15,
              ),
              _buildMetricRow(
                'Códec Video',
                '${stats.videoCodec} (${stats.bitDepth}-bit)',
              ),
              _buildMetricRow(
                'Decodificador',
                stats.activeDecoderProfile.displayName,
                highlight: stats.activeDecoderProfile.isGpuAccelerated,
              ),
              _buildMetricRow('Modo HW', stats.hwAccelerationMode.label),
              _buildMetricRow(
                'Formato Color/HDR',
                stats.detectedHdrFormat.label,
                highlight: stats.detectedHdrFormat.isHdr,
              ),
              _buildMetricRow('Espacio de Color', stats.colorGamut),
              _buildMetricRow(
                'Direct Rendering',
                stats.isDirectRenderingActive ? 'Activo (VRAM Zero-Copy)' : 'Inactivo',
                highlight: stats.isDirectRenderingActive,
              ),
              _buildMetricRow('Eficiencia Térmica', stats.thermalEfficiencyStatus),
              _buildMetricRow(
                'Reescalado IA',
                stats.isAiUpscalingActive
                    ? '${stats.aiUpscalingModeName} (${(stats.aiUpscalingIntensity * 100).toInt()}%)'
                    : 'Desactivado',
                highlight: stats.isAiUpscalingActive,
              ),
              _buildMetricRow(
                'Búfer Dinámico',
                '${stats.bufferSizeMb.toStringAsFixed(1)} MB (${stats.bufferDurationSecs.toStringAsFixed(1)}s)',
              ),
              _buildMetricRow('Mapeo de Tonos', stats.toneMappingAlgorithm),
            ],
          ),
        ),
      ),
    ),
      ),
    );
  }

  Widget _buildHeader() {
    final isGpu = stats.activeDecoderProfile.isGpuAccelerated;
    final badgeColor = isGpu ? const Color(0xFF00E676) : Colors.amber;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              const Icon(Icons.speed_rounded, color: Color(0xFF6C5CE7), size: 18),
              const SizedBox(width: 6),
              const Flexible(
                child: Text(
                  'Telemetría libmpv',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.5), width: 0.8),
                ),
                child: Text(
                  isGpu ? 'GPU HW' : 'CPU SW',
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (stats.isAiUpscalingActive) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8C52FF).withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF8C52FF).withValues(alpha: 0.6),
                      width: 0.8,
                    ),
                  ),
                  child: const Text(
                    'AI FSR',
                    style: TextStyle(
                      color: Color(0xFF8C52FF),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        InkWell(
          onTap: onClose,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close_rounded, color: Colors.white70, size: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricRow(
    String label,
    String value, {
    bool highlight = false,
    bool isWarning = false,
  }) {
    Color valueColor = Colors.white70;
    if (isWarning) {
      valueColor = Colors.redAccent;
    } else if (highlight) {
      valueColor = const Color(0xFF00E676);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
