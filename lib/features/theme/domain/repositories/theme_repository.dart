import '../entities/app_theme_config.dart';

/// Contrato abstracto para la persistencia y lectura de la configuración de tema.
abstract class ThemeRepository {
  Future<AppThemeConfig> loadThemeConfig();
  Future<void> saveThemeConfig(AppThemeConfig config);
}
