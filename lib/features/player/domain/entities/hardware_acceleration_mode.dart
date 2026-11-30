/// Modos de aceleración gráfica por hardware para la decodificación de vídeo nativa.
enum HardwareAccelerationMode {
  /// Negociación inteligente con el driver de la GPU: 'auto-safe'. Evita códecs corruptos.
  auto('Automático (Recomendado)', 'auto-safe'),

  /// Forzado de GPU nativa directa ('auto' sin copia intermedia: VideoToolbox, MediaCodec, D3D11VA).
  forcedGpu('GPU Forzado (Cero Copias)', 'auto'),

  /// Modo seguro con copia intermedia a RAM ('auto-copy') para chipsets o drivers inestables.
  safe('Modo Seguro (Compatibilidad)', 'auto-copy'),

  /// Decodificación 100% por CPU mediante motor multihilo optimizado (dav1d para AV1, libavcodec).
  software('Software (Solo CPU)', 'no');

  final String label;
  final String mpvValue;

  const HardwareAccelerationMode(this.label, this.mpvValue);
}
