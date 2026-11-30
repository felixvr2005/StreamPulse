import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/media_language_preferences_local_datasource.dart';
import '../../domain/entities/media_language_preferences.dart';

final mediaLanguagePreferencesProvider =
    NotifierProvider<MediaLanguagePreferencesNotifier, MediaLanguagePreferences>(
  MediaLanguagePreferencesNotifier.new,
);

class MediaLanguagePreferencesNotifier extends Notifier<MediaLanguagePreferences> {
  final MediaLanguagePreferencesLocalDataSource? dataSourceOverride;
  bool _userChanged = false;

  MediaLanguagePreferencesNotifier({this.dataSourceOverride});

  MediaLanguagePreferencesLocalDataSource get _dataSource =>
      dataSourceOverride ?? ref.read(mediaLanguagePreferencesLocalDataSourceProvider);

  @override
  MediaLanguagePreferences build() {
    _userChanged = false;
    _loadInitialPreferences(_dataSource);
    return const MediaLanguagePreferences();
  }

  Future<void> _loadInitialPreferences(MediaLanguagePreferencesLocalDataSource dataSource) async {
    try {
      final saved = await dataSource.loadPreferences();
      if (!_userChanged) {
        state = saved;
      }
    } catch (_) {}
  }

  void setSubtitlePolicy(SubtitleActivationPolicy policy) {
    _userChanged = true;
    if (state.subtitlePolicy == policy) return;
    state = state.copyWith(subtitlePolicy: policy);
    _dataSource.savePreferences(state);
  }

  void toggleHearingImpaired([bool? enabled]) {
    _userChanged = true;
    final target = enabled ?? !state.preferHearingImpaired;
    if (state.preferHearingImpaired == target) return;
    state = state.copyWith(preferHearingImpaired: target);
    _dataSource.savePreferences(state);
  }

  void toggleForcedSubtitles([bool? enabled]) {
    _userChanged = true;
    final target = enabled ?? !state.preferForcedSubtitles;
    if (state.preferForcedSubtitles == target) return;
    state = state.copyWith(preferForcedSubtitles: target);
    _dataSource.savePreferences(state);
  }

  void setPreferredAudioLanguages(List<String> languages) {
    _userChanged = true;
    state = state.copyWith(preferredAudioLanguages: List.unmodifiable(languages));
    _dataSource.savePreferences(state);
  }

  void setPrimaryAudioLanguage(String languageCode) {
    _userChanged = true;
    final preset = MediaLanguagePreferences.forLanguage(languageCode);
    state = state.copyWith(
      preferredAudioLanguages: preset.preferredAudioLanguages,
      preferredSubtitleLanguages: preset.preferredSubtitleLanguages,
    );
    _dataSource.savePreferences(state);
  }

  void setAudioLanguageOnly(String languageCode) {
    _userChanged = true;
    final preset = MediaLanguagePreferences.forLanguage(languageCode);
    state = state.copyWith(
      preferredAudioLanguages: preset.preferredAudioLanguages,
    );
    _dataSource.savePreferences(state);
  }

  void setPreferredSubtitleLanguages(List<String> languages) {
    _userChanged = true;
    state = state.copyWith(preferredSubtitleLanguages: List.unmodifiable(languages));
    _dataSource.savePreferences(state);
  }

  Future<void> resetToDefaults() async {
    _userChanged = true;
    state = const MediaLanguagePreferences();
    await _dataSource.savePreferences(state);
  }
}
