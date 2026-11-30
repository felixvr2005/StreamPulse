import '../../domain/entities/metadata_language_config.dart';
import '../../domain/repositories/metadata_language_repository.dart';
import '../datasources/metadata_language_local_datasource.dart';

/// Implementación concreta del repositorio de idioma de metadatos.
class MetadataLanguageRepositoryImpl implements MetadataLanguageRepository {
  final MetadataLanguageLocalDataSource localDataSource;

  MetadataLanguageRepositoryImpl({required this.localDataSource});

  @override
  Future<MetadataLanguageConfig> loadConfig() {
    return localDataSource.loadConfig();
  }

  @override
  Future<void> saveConfig(MetadataLanguageConfig config) {
    return localDataSource.saveConfig(config);
  }
}
