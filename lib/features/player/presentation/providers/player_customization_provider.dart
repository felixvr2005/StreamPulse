import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/player_customization_local_datasource.dart';
import '../../domain/entities/player_customization_config.dart';

final playerCustomizationProvider =
    NotifierProvider<PlayerCustomizationNotifier, PlayerCustomizationConfig>(
  PlayerCustomizationNotifier.new,
);

class PlayerCustomizationNotifier extends Notifier<PlayerCustomizationConfig> {
  PlayerCustomizationLocalDataSource get _storage =>
      ref.read(playerCustomizationLocalDataSourceProvider);
  bool _hasUserModified = false;

  @override
  PlayerCustomizationConfig build() {
    unawaited(_loadPersistedConfig());
    return const PlayerCustomizationConfig();
  }

  Future<void> _loadPersistedConfig() async {
    try {
      final loaded = await _storage.loadConfig();
      if (!_hasUserModified) {
        state = loaded;
      }
    } catch (_) {}
  }

  Future<void> updateConfig(PlayerCustomizationConfig config) async {
    _hasUserModified = true;
    state = config;
    try {
      await _storage.saveConfig(config);
    } catch (_) {}
  }

  Future<void> setAccentColor(int colorValue) async {
    await updateConfig(state.copyWith(accentColorValue: colorValue));
  }

  Future<void> setControlsBackgroundOpacity(double opacity) async {
    await updateConfig(state.copyWith(controlsBackgroundOpacity: opacity));
  }

  Future<void> setButtonSizeScale(double scale) async {
    await updateConfig(state.copyWith(buttonSizeScale: scale));
  }

  Future<void> setEnableDoubleTapSeek(bool enable) async {
    await updateConfig(state.copyWith(enableDoubleTapSeek: enable));
  }

  Future<void> setDoubleTapSeekSeconds(int seconds) async {
    await updateConfig(state.copyWith(doubleTapSeekSeconds: seconds));
  }
}
