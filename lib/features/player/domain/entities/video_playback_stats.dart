import 'gpu_decoder_profile.dart';
import 'hardware_acceleration_mode.dart';
import 'hdr_format.dart';

/// Telemetría y diagnóstico en tiempo real del motor multimedia nativo y decodificación por GPU.
class VideoPlaybackStats {
  final double fps;
  final int droppedFrames;
  final String videoCodec;
  final String audioCodec;
  final String hwDecoder;
  final double bufferDurationSecs;
  final double bufferSizeMb;
  final String resolution;
  final String toneMappingAlgorithm;
  final bool isHdrActive;

  // Nuevas métricas de hardware de bajo nivel (Prompt 71)
  final HardwareAccelerationMode hwAccelerationMode;
  final GpuDecoderProfile activeDecoderProfile;
  final HdrFormat detectedHdrFormat;
  final bool isGpuDecoding;
  final bool isDirectRenderingActive;
  final String colorGamut;
  final int bitDepth;
  final String thermalEfficiencyStatus;

  // Métricas de superresolución y reescalado IA local (Prompt 72)
  final bool isAiUpscalingActive;
  final String aiUpscalingModeName;
  final double aiUpscalingIntensity;

  const VideoPlaybackStats({
    this.fps = 0.0,
    this.droppedFrames = 0,
    this.videoCodec = 'Desconocido',
    this.audioCodec = 'Desconocido',
    this.hwDecoder = 'auto',
    this.bufferDurationSecs = 0.0,
    this.bufferSizeMb = 0.0,
    this.resolution = 'Desconocida',
    this.toneMappingAlgorithm = 'bt.2446a',
    this.isHdrActive = false,
    this.hwAccelerationMode = HardwareAccelerationMode.auto,
    this.activeDecoderProfile = GpuDecoderProfile.none,
    this.detectedHdrFormat = HdrFormat.unknown,
    this.isGpuDecoding = false,
    this.isDirectRenderingActive = true,
    this.colorGamut = 'BT.709',
    this.bitDepth = 8,
    this.thermalEfficiencyStatus = 'Óptimo (GPU dedicada)',
    this.isAiUpscalingActive = false,
    this.aiUpscalingModeName = 'Desactivado',
    this.aiUpscalingIntensity = 0.0,
  });

  VideoPlaybackStats copyWith({
    double? fps,
    int? droppedFrames,
    String? videoCodec,
    String? audioCodec,
    String? hwDecoder,
    double? bufferDurationSecs,
    double? bufferSizeMb,
    String? resolution,
    String? toneMappingAlgorithm,
    bool? isHdrActive,
    HardwareAccelerationMode? hwAccelerationMode,
    GpuDecoderProfile? activeDecoderProfile,
    HdrFormat? detectedHdrFormat,
    bool? isGpuDecoding,
    bool? isDirectRenderingActive,
    String? colorGamut,
    int? bitDepth,
    String? thermalEfficiencyStatus,
    bool? isAiUpscalingActive,
    String? aiUpscalingModeName,
    double? aiUpscalingIntensity,
  }) {
    return VideoPlaybackStats(
      fps: fps ?? this.fps,
      droppedFrames: droppedFrames ?? this.droppedFrames,
      videoCodec: videoCodec ?? this.videoCodec,
      audioCodec: audioCodec ?? this.audioCodec,
      hwDecoder: hwDecoder ?? this.hwDecoder,
      bufferDurationSecs: bufferDurationSecs ?? this.bufferDurationSecs,
      bufferSizeMb: bufferSizeMb ?? this.bufferSizeMb,
      resolution: resolution ?? this.resolution,
      toneMappingAlgorithm:
          toneMappingAlgorithm ?? this.toneMappingAlgorithm,
      isHdrActive: isHdrActive ?? this.isHdrActive,
      hwAccelerationMode: hwAccelerationMode ?? this.hwAccelerationMode,
      activeDecoderProfile:
          activeDecoderProfile ?? this.activeDecoderProfile,
      detectedHdrFormat: detectedHdrFormat ?? this.detectedHdrFormat,
      isGpuDecoding: isGpuDecoding ?? this.isGpuDecoding,
      isDirectRenderingActive:
          isDirectRenderingActive ?? this.isDirectRenderingActive,
      colorGamut: colorGamut ?? this.colorGamut,
      bitDepth: bitDepth ?? this.bitDepth,
      thermalEfficiencyStatus:
          thermalEfficiencyStatus ?? this.thermalEfficiencyStatus,
      isAiUpscalingActive: isAiUpscalingActive ?? this.isAiUpscalingActive,
      aiUpscalingModeName: aiUpscalingModeName ?? this.aiUpscalingModeName,
      aiUpscalingIntensity:
          aiUpscalingIntensity ?? this.aiUpscalingIntensity,
    );
  }
}
