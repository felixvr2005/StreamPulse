import '../../domain/entities/app_theme_config.dart';
import '../../domain/repositories/theme_repository.dart';
import '../datasources/theme_local_datasource.dart';

/// Implementación del repositorio de configuración de temas.
class ThemeRepositoryImpl implements ThemeRepository {
  final ThemeLocalDataSource _localDataSource;

  ThemeRepositoryImpl({ThemeLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? ThemeLocalDataSource();

  @override
  Future<AppThemeConfig> loadThemeConfig() => _localDataSource.loadConfig();

  @override
  Future<void> saveThemeConfig(AppThemeConfig config) =>
      _localDataSource.saveConfig(config);
}
