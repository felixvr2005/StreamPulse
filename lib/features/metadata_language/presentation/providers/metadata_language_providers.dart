import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/performance/app_image_cache_manager.dart';
import '../../data/datasources/metadata_language_local_datasource.dart';
import '../../data/repositories/metadata_language_repository_impl.dart';
import '../../domain/entities/metadata_language.dart';
import '../../domain/entities/metadata_language_config.dart';
import '../../domain/repositories/metadata_language_repository.dart';

final metadataLanguageRepositoryProvider = Provider<MetadataLanguageRepository>((ref) {
  return MetadataLanguageRepositoryImpl(
    localDataSource: MetadataLanguageLocalDataSource(),
  );
});

class MetadataLanguageNotifier extends Notifier<MetadataLanguageConfig> {
  final MetadataLanguageRepository? repositoryOverride;
  bool _userChanged = false;

  MetadataLanguageNotifier({this.repositoryOverride});

  MetadataLanguageRepository get _repo =>
      repositoryOverride ?? ref.read(metadataLanguageRepositoryProvider);

  @override
  MetadataLanguageConfig build() {
    _userChanged = false;
    _loadInitialConfig(_repo);
    return const MetadataLanguageConfig();
  }

  Future<void> _loadInitialConfig(MetadataLanguageRepository repo) async {
    try {
      final saved = await repo.loadConfig();
      if (!_userChanged) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setLanguage(MetadataLanguage language) async {
    _userChanged = true;
    if (state.activeLanguage == language) return;
    state = state.copyWith(activeLanguage: language);
    await _repo.saveConfig(state);
    AppImageCacheManager.onLowMemory();
  }

  Future<void> setFallbackLanguage(MetadataLanguage language) async {
    _userChanged = true;
    if (state.fallbackLanguage == language) return;
    state = state.copyWith(fallbackLanguage: language);
    await _repo.saveConfig(state);
  }

  Future<void> togglePreferOriginalTitle() async {
    _userChanged = true;
    state = state.copyWith(preferOriginalTitle: !state.preferOriginalTitle);
    await _repo.saveConfig(state);
  }
}

final metadataLanguageConfigProvider =
    NotifierProvider<MetadataLanguageNotifier, MetadataLanguageConfig>(
  MetadataLanguageNotifier.new,
);

final activeMetadataLanguageProvider = Provider<MetadataLanguage>((ref) {
  return ref.watch(metadataLanguageConfigProvider).activeLanguage;
});

final activeMetadataLanguageCodeProvider = Provider<String>((ref) {
  return ref.watch(activeMetadataLanguageProvider).code;
});
