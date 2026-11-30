import '../entities/bandwidth_throttle_config.dart';

/// Contrato del repositorio para la persistencia de configuraciones de red P2P.
abstract class IP2PConfigRepository {
  /// Obtiene la configuración de limitación de ancho de banda guardada.
  Future<BandwidthThrottleConfig> getThrottleConfig();

  /// Guarda la configuración de limitación de ancho de banda.
  Future<void> saveThrottleConfig(BandwidthThrottleConfig config);

  /// Observa cambios reactivos en la configuración de ancho de banda.
  Stream<BandwidthThrottleConfig> watchThrottleConfig();
}
