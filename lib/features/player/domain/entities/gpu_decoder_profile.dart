/// Perfiles de decodificador de vídeo soportados en las diversas plataformas de hardware.
enum GpuDecoderProfile {
  videoToolbox('Apple VideoToolbox', true),
  mediaCodec('Android MediaCodec', true),
  d3d11va('Direct3D 11 Video Acceleration', true),
  nvdec('NVIDIA NVDEC (CUDA)', true),
  vaapi('VAAPI (Linux/Intel/AMD)', true),
  softwareDav1d('dav1d CPU Engine (AV1 Multi-Core)', false),
  softwareFfmpeg('FFmpeg CPU Engine', false),
  none('Inactivo / Desconocido', false);

  final String displayName;
  final bool isGpuAccelerated;

  const GpuDecoderProfile(this.displayName, this.isGpuAccelerated);

  /// Resuelve el perfil según la cadena reportada por `hwdec-current` y el códec de vídeo.
  static GpuDecoderProfile parse(String hwdecCurrent, String videoCodec) {
    final lowerHw = hwdecCurrent.toLowerCase().trim();
    final lowerCodec = videoCodec.toLowerCase().trim();

    if (lowerHw.contains('videotoolbox')) {
      return GpuDecoderProfile.videoToolbox;
    }
    if (lowerHw.contains('mediacodec')) {
      return GpuDecoderProfile.mediaCodec;
    }
    if (lowerHw.contains('d3d11va')) {
      return GpuDecoderProfile.d3d11va;
    }
    if (lowerHw.contains('nvdec') || lowerHw.contains('cuda')) {
      return GpuDecoderProfile.nvdec;
    }
    if (lowerHw.contains('vaapi')) {
      return GpuDecoderProfile.vaapi;
    }

    // Si no hay HW activo o es 'no'/'auto'
    if (lowerCodec.contains('av1') || lowerCodec.contains('av01')) {
      return GpuDecoderProfile.softwareDav1d;
    }
    if (lowerHw == 'no' || lowerHw == '' || lowerHw == 'auto') {
      return GpuDecoderProfile.softwareFfmpeg;
    }

    return GpuDecoderProfile.none;
  }
}
