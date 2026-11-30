import '../../domain/entities/bandwidth_throttle_config.dart';
import '../../domain/repositories/i_p2p_config_repository.dart';
import '../datasources/p2p_config_local_data_source.dart';

/// Implementación del repositorio de configuración de ancho de banda P2P.
class P2PConfigRepositoryImpl implements IP2PConfigRepository {
  final P2PConfigLocalDataSource localDataSource;

  const P2PConfigRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<BandwidthThrottleConfig> getThrottleConfig() {
    return localDataSource.getConfig();
  }

  @override
  Future<void> saveThrottleConfig(BandwidthThrottleConfig config) {
    return localDataSource.saveConfig(config);
  }

  @override
  Stream<BandwidthThrottleConfig> watchThrottleConfig() {
    return localDataSource.watchConfig();
  }
}
