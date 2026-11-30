/// Configuración de búfer dinámico para erradicar tirones (stuttering).
///
/// Gestiona la asignación de memoria del demuxer nativo de MPV,
/// la precarga hacia adelante (readahead) y la retención hacia atrás
/// para rebobinados instantáneos sin recarga de red.
class PlayerBufferConfig {
  final int demuxerMaxBytes;
  final int demuxerMaxBackBytes;
  final int readaheadSeconds;
  final int cacheSeconds;
  final int streamBufferSizeBytes;
  final int networkTimeoutSeconds;

  const PlayerBufferConfig({
    this.demuxerMaxBytes = 64 * 1024 * 1024, // 64 MB estándar
    this.demuxerMaxBackBytes = 32 * 1024 * 1024, // 32 MB para rebobinado instantáneo
    this.readaheadSeconds = 30, // 30 segundos precargados
    this.cacheSeconds = 25,
    this.streamBufferSizeBytes = 1048576, // 1 MB buffer de socket de red
    this.networkTimeoutSeconds = 8,
  });

  /// Perfil estándar equilibrado
  const PlayerBufferConfig.standard() : this();

  /// Perfil optimizado para transmisiones en directo IPTV en iOS (menor presión de VRAM)
  const PlayerBufferConfig.iosLiveStream({
    this.demuxerMaxBytes = 48 * 1024 * 1024, // 48 MB (evita Jetsam OOM en iOS)
    this.demuxerMaxBackBytes = 16 * 1024 * 1024,
    this.readaheadSeconds = 15,
    this.cacheSeconds = 12,
    this.streamBufferSizeBytes = 1048576,
    this.networkTimeoutSeconds = 6,
  });

  /// Perfil optimizado para archivos pesados en 4K Ultra HD y flujos HDR de alto bitrate (>30 Mbps)
  const PlayerBufferConfig.ultraHd4k({
    this.demuxerMaxBytes = 128 * 1024 * 1024, // 128 MB
    this.demuxerMaxBackBytes = 48 * 1024 * 1024, // 48 MB
    this.readaheadSeconds = 45,
    this.cacheSeconds = 40,
    this.streamBufferSizeBytes = 2 * 1024 * 1024, // 2 MB
    this.networkTimeoutSeconds = 10,
  });

  /// Perfil para conexiones móviles o de baja latencia (ahorro de datos y rápido inicio)
  const PlayerBufferConfig.lowBandwidth({
    this.demuxerMaxBytes = 32 * 1024 * 1024, // 32 MB
    this.demuxerMaxBackBytes = 16 * 1024 * 1024,
    this.readaheadSeconds = 15,
    this.cacheSeconds = 12,
    this.streamBufferSizeBytes = 524288,
    this.networkTimeoutSeconds = 6,
  });

  /// Propiedades nativas mapeadas a la API interna de MPV
  Map<String, String> toMpvProperties() {
    return {
      'demuxer-max-bytes': demuxerMaxBytes.toString(),
      'demuxer-max-back-bytes': demuxerMaxBackBytes.toString(),
      'demuxer-readahead-secs': readaheadSeconds.toString(),
      'cache': 'yes',
      'cache-secs': cacheSeconds.toString(),
      'stream-buffer-size': streamBufferSizeBytes.toString(),
      'network-timeout': networkTimeoutSeconds.toString(),
      'demuxer-lavf-buffersize': streamBufferSizeBytes.toString(),
      'stream-lavf-o': 'reconnect=1,reconnect_streamed=1,reconnect_delay_max=5',
    };
  }

  PlayerBufferConfig copyWith({
    int? demuxerMaxBytes,
    int? demuxerMaxBackBytes,
    int? readaheadSeconds,
    int? cacheSeconds,
    int? streamBufferSizeBytes,
    int? networkTimeoutSeconds,
  }) {
    return PlayerBufferConfig(
      demuxerMaxBytes: demuxerMaxBytes ?? this.demuxerMaxBytes,
      demuxerMaxBackBytes: demuxerMaxBackBytes ?? this.demuxerMaxBackBytes,
      readaheadSeconds: readaheadSeconds ?? this.readaheadSeconds,
      cacheSeconds: cacheSeconds ?? this.cacheSeconds,
      streamBufferSizeBytes:
          streamBufferSizeBytes ?? this.streamBufferSizeBytes,
      networkTimeoutSeconds:
          networkTimeoutSeconds ?? this.networkTimeoutSeconds,
    );
  }
}
