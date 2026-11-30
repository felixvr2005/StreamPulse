/// Modos de prioridad para el regulador de ancho de banda P2P.
enum ThrottlePriorityMode {
  /// Prioridad absoluta al streaming continuo del vídeo activo
  streamingFirst,

  /// Equilibrio óptimo entre descarga de streaming y siembra comunitaria
  balanced,

  /// Minimiza el uso de CPU/Red cuando el usuario no está viendo contenido activo
  backgroundSeeding,

  /// Reserva estricta del 25% del ancho de banda de la conexión doméstica para navegación y VoIP
  homeReserve,
}

/// Configuración inmutable del limitador de ancho de banda y priorización de tráfico.
class BandwidthThrottleConfig {
  /// Límite máximo de descarga en bytes/segundo (0 = sin límite).
  final int maxDownloadSpeedBps;

  /// Límite máximo de subida en bytes/segundo (0 = sin límite).
  final int maxUploadSpeedBps;

  /// Si el limitador está activo.
  final bool enableThrottling;

  /// Modo de prioridad operativa.
  final ThrottlePriorityMode priorityMode;

  /// Reserva automática de ancho de banda para no saturar la red del hogar (VoIP, teletrabajo, etc.).
  final bool reserveHomeBandwidth;

  /// Porcentaje de reserva hogareña (por defecto 0.25 = 25%).
  final double homeReservePercent;

  const BandwidthThrottleConfig({
    this.maxDownloadSpeedBps = 0, // 0 = sin límite
    this.maxUploadSpeedBps = 5 * 1024 * 1024, // 5 MB/s de subida por defecto
    this.enableThrottling = true,
    this.priorityMode = ThrottlePriorityMode.streamingFirst,
    this.reserveHomeBandwidth = true,
    this.homeReservePercent = 0.25,
  });

  /// Retorna la tasa efectiva de descarga aplicando la reserva hogareña si está activa.
  int get effectiveDownloadLimitBps {
    if (!enableThrottling || maxDownloadSpeedBps <= 0) return 0;
    if (!reserveHomeBandwidth) return maxDownloadSpeedBps;
    return (maxDownloadSpeedBps * (1.0 - homeReservePercent)).round();
  }

  /// Retorna la tasa efectiva de subida aplicando la reserva hogareña si está activa.
  int get effectiveUploadLimitBps {
    if (!enableThrottling || maxUploadSpeedBps <= 0) return 0;
    if (!reserveHomeBandwidth) return maxUploadSpeedBps;
    return (maxUploadSpeedBps * (1.0 - homeReservePercent)).round();
  }

  String get downloadLimitFormatted => _formatLimit(maxDownloadSpeedBps);
  String get uploadLimitFormatted => _formatLimit(maxUploadSpeedBps);

  static String _formatLimit(int bytesPerSec) {
    if (bytesPerSec <= 0) return 'Ilimitado';
    final mb = bytesPerSec / (1024 * 1024);
    if (mb < 1.0) {
      final kb = bytesPerSec / 1024;
      return '${kb.toStringAsFixed(0)} KB/s';
    }
    return '${mb.toStringAsFixed(1)} MB/s';
  }

  BandwidthThrottleConfig copyWith({
    int? maxDownloadSpeedBps,
    int? maxUploadSpeedBps,
    bool? enableThrottling,
    ThrottlePriorityMode? priorityMode,
    bool? reserveHomeBandwidth,
    double? homeReservePercent,
  }) {
    return BandwidthThrottleConfig(
      maxDownloadSpeedBps: maxDownloadSpeedBps ?? this.maxDownloadSpeedBps,
      maxUploadSpeedBps: maxUploadSpeedBps ?? this.maxUploadSpeedBps,
      enableThrottling: enableThrottling ?? this.enableThrottling,
      priorityMode: priorityMode ?? this.priorityMode,
      reserveHomeBandwidth: reserveHomeBandwidth ?? this.reserveHomeBandwidth,
      homeReservePercent: homeReservePercent ?? this.homeReservePercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'maxDownloadSpeedBps': maxDownloadSpeedBps,
        'maxUploadSpeedBps': maxUploadSpeedBps,
        'enableThrottling': enableThrottling,
        'priorityMode': priorityMode.name,
        'reserveHomeBandwidth': reserveHomeBandwidth,
        'homeReservePercent': homeReservePercent,
      };

  factory BandwidthThrottleConfig.fromJson(Map<String, dynamic> json) {
    ThrottlePriorityMode mode = ThrottlePriorityMode.streamingFirst;
    final modeName = json['priorityMode'] as String?;
    if (modeName != null) {
      for (final m in ThrottlePriorityMode.values) {
        if (m.name == modeName) {
          mode = m;
          break;
        }
      }
    }

    return BandwidthThrottleConfig(
      maxDownloadSpeedBps: (json['maxDownloadSpeedBps'] as num?)?.toInt() ?? 0,
      maxUploadSpeedBps: (json['maxUploadSpeedBps'] as num?)?.toInt() ?? 5 * 1024 * 1024,
      enableThrottling: json['enableThrottling'] as bool? ?? true,
      priorityMode: mode,
      reserveHomeBandwidth: json['reserveHomeBandwidth'] as bool? ?? true,
      homeReservePercent: (json['homeReservePercent'] as num?)?.toDouble() ?? 0.25,
    );
  }
}
