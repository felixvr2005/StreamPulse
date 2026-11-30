import '../entities/metadata_language_config.dart';

/// Contrato abstracto para la persistencia y carga de la configuración de idioma de metadatos.
abstract class MetadataLanguageRepository {
  Future<MetadataLanguageConfig> loadConfig();
  Future<void> saveConfig(MetadataLanguageConfig config);
}
