import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/theme_repository_impl.dart';
import '../../domain/entities/app_theme_config.dart';
import '../../domain/entities/neon_accent.dart';
import '../../domain/repositories/theme_repository.dart';

final themeRepositoryProvider = Provider<ThemeRepository>((ref) {
  return ThemeRepositoryImpl();
});

class ThemeConfigNotifier extends Notifier<AppThemeConfig> {
  final ThemeRepository? repositoryOverride;
  bool _userChanged = false;

  ThemeConfigNotifier({this.repositoryOverride});

  ThemeRepository get _repo =>
      repositoryOverride ?? ref.read(themeRepositoryProvider);

  @override
  AppThemeConfig build() {
    _userChanged = false;
    _loadInitialConfig(_repo);
    return const AppThemeConfig();
  }

  Future<void> _loadInitialConfig(ThemeRepository repo) async {
    try {
      final saved = await repo.loadThemeConfig();
      if (!_userChanged) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setNeonAccent(NeonAccent accent) async {
    _userChanged = true;
    if (state.neonAccent == accent) return;
    state = state.copyWith(neonAccent: accent);
    await _repo.saveThemeConfig(state);
  }

  Future<void> setContrastMultiplier(double multiplier) async {
    _userChanged = true;
    state = state.copyWith(contrastMultiplier: multiplier.clamp(0.8, 1.5));
    await _repo.saveThemeConfig(state);
  }

  Future<void> toggleReduceMotion() async {
    _userChanged = true;
    state = state.copyWith(reduceMotion: !state.reduceMotion);
    await _repo.saveThemeConfig(state);
  }

  Future<void> setOledPureBlack(bool enabled) async {
    _userChanged = true;
    if (state.oledPureBlack == enabled) return;
    state = state.copyWith(oledPureBlack: enabled);
    await _repo.saveThemeConfig(state);
  }

  Future<void> toggleOledPureBlack() async {
    await setOledPureBlack(!state.oledPureBlack);
  }
}

final themeConfigProvider =
    NotifierProvider<ThemeConfigNotifier, AppThemeConfig>(
  ThemeConfigNotifier.new,
);
