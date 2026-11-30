import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/personalization_local_datasource.dart';
import '../../domain/entities/app_personalization_config.dart';

final personalizationDataSourceProvider =
    Provider<PersonalizationLocalDataSource>((ref) {
  return PersonalizationLocalDataSource();
});

class PersonalizationConfigNotifier extends Notifier<AppPersonalizationConfig> {
  final PersonalizationLocalDataSource? dataSourceOverride;
  bool _userChanged = false;

  PersonalizationConfigNotifier({this.dataSourceOverride});

  PersonalizationLocalDataSource get _dataSource =>
      dataSourceOverride ?? ref.read(personalizationDataSourceProvider);

  @override
  AppPersonalizationConfig build() {
    _userChanged = false;
    _loadInitialConfig();
    return const AppPersonalizationConfig();
  }

  Future<void> _loadInitialConfig() async {
    try {
      final saved = await _dataSource.loadConfig();
      if (!_userChanged) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setDensity(UiDensity density) async {
    _userChanged = true;
    if (state.density == density) return;
    state = state.copyWith(density: density);
    await _dataSource.saveConfig(state);
  }

  Future<void> setCardBorderRadius(double radius) async {
    _userChanged = true;
    state = state.copyWith(cardBorderRadius: radius);
    await _dataSource.saveConfig(state);
  }

  Future<void> toggleGradients() async {
    _userChanged = true;
    state = state.copyWith(enableGradients: !state.enableGradients);
    await _dataSource.saveConfig(state);
  }

  Future<void> toggleLiveBadges() async {
    _userChanged = true;
    state = state.copyWith(showLiveBadges: !state.showLiveBadges);
    await _dataSource.saveConfig(state);
  }

  Future<void> togglePosterGlow() async {
    _userChanged = true;
    state = state.copyWith(enablePosterGlow: !state.enablePosterGlow);
    await _dataSource.saveConfig(state);
  }

  Future<void> toggleHapticFeedback() async {
    _userChanged = true;
    state = state.copyWith(enableHapticFeedback: !state.enableHapticFeedback);
    await _dataSource.saveConfig(state);
  }

  Future<void> toggleCompactDrawer() async {
    _userChanged = true;
    state = state.copyWith(compactDrawer: !state.compactDrawer);
    await _dataSource.saveConfig(state);
  }

  Future<void> updateConfig(AppPersonalizationConfig config) async {
    _userChanged = true;
    state = config;
    await _dataSource.saveConfig(state);
  }
}

final personalizationConfigProvider =
    NotifierProvider<PersonalizationConfigNotifier, AppPersonalizationConfig>(
  PersonalizationConfigNotifier.new,
);
