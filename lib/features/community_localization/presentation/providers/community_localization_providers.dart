import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/performance/app_image_cache_manager.dart';
import '../../data/datasources/builtin_translations.dart';
import '../../data/datasources/community_localization_local_datasource.dart';
import '../../data/datasources/community_localization_remote_datasource.dart';
import '../../data/repositories/community_localization_repository_impl.dart';
import '../../domain/entities/community_language_pack.dart';
import '../../domain/entities/dynamic_translations.dart';
import '../../domain/repositories/community_localization_repository.dart';

class CommunityLocalizationState {
  final String activeLanguageCode;
  final DynamicTranslations translations;
  final List<CommunityLanguagePack> availablePacks;
  final bool isLoading;
  final String? downloadingPackId;
  final double downloadProgress;
  final String? error;

  const CommunityLocalizationState({
    required this.activeLanguageCode,
    required this.translations,
    this.availablePacks = const [],
    this.isLoading = false,
    this.downloadingPackId,
    this.downloadProgress = 0.0,
    this.error,
  });

  CommunityLocalizationState copyWith({
    String? activeLanguageCode,
    DynamicTranslations? translations,
    List<CommunityLanguagePack>? availablePacks,
    bool? isLoading,
    String? downloadingPackId,
    double? downloadProgress,
    String? error,
  }) {
    return CommunityLocalizationState(
      activeLanguageCode: activeLanguageCode ?? this.activeLanguageCode,
      translations: translations ?? this.translations,
      availablePacks: availablePacks ?? this.availablePacks,
      isLoading: isLoading ?? this.isLoading,
      downloadingPackId: downloadingPackId,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      error: error,
    );
  }
}

class CommunityLocalizationNotifier extends Notifier<CommunityLocalizationState> {
  late CommunityLocalizationRepository _repository;
  bool _isInitializing = false;

  @override
  CommunityLocalizationState build() {
    _repository = ref.watch(communityLocalizationRepositoryProvider);
    return const CommunityLocalizationState(
      activeLanguageCode: 'es',
      translations: DynamicTranslations(
        translations: BuiltInTranslations.spanish,
        fallbackTranslations: BuiltInTranslations.spanish,
      ),
      isLoading: false,
    );
  }

  Future<void> init() async {
    if (_isInitializing) return;
    _isInitializing = true;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final activeCode = await _repository.getActiveLanguageCode() ?? 'es';
      final packs = await _repository.getAvailablePacks();
      final loadedTranslations = await _repository.loadTranslationsForLanguage(activeCode);

      state = state.copyWith(
        activeLanguageCode: activeCode,
        translations: loadedTranslations,
        availablePacks: packs,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> selectLanguage(String languageCode) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.setActiveLanguageCode(languageCode);
      final newTranslations = await _repository.loadTranslationsForLanguage(languageCode);

      state = state.copyWith(
        activeLanguageCode: languageCode,
        translations: newTranslations,
        isLoading: false,
      );
      AppImageCacheManager.onLowMemory();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> downloadPack(CommunityLanguagePack pack) async {
    state = state.copyWith(
      downloadingPackId: pack.id,
      downloadProgress: 0.0,
      error: null,
    );

    try {
      await _repository.downloadAndInstallPack(
        pack,
        onProgress: (progress) {
          state = state.copyWith(downloadProgress: progress);
        },
      );

      final updatedPacks = await _repository.getAvailablePacks();
      state = state.copyWith(
        availablePacks: updatedPacks,
        downloadingPackId: null,
        downloadProgress: 1.0,
      );
    } catch (e) {
      state = state.copyWith(
        downloadingPackId: null,
        downloadProgress: 0.0,
        error: e.toString(),
      );
    }
  }

  Future<void> uninstallPack(String packId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.uninstallPack(packId);
      final updatedPacks = await _repository.getAvailablePacks();

      var newActiveCode = state.activeLanguageCode;
      var newTranslations = state.translations;

      final wasActive = state.activeLanguageCode == packId ||
          packId.startsWith('${state.activeLanguageCode}-') ||
          state.activeLanguageCode.startsWith('$packId-');

      if (wasActive) {
        newActiveCode = 'es';
        await _repository.setActiveLanguageCode('es');
        newTranslations = await _repository.loadTranslationsForLanguage('es');
      }

      state = state.copyWith(
        availablePacks: updatedPacks,
        activeLanguageCode: newActiveCode,
        translations: newTranslations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<List<String>> checkForUpdates() async {
    try {
      return await _repository.checkForUpdates();
    } catch (_) {
      return [];
    }
  }
}

final communityLocalizationLocalDataSourceProvider =
    Provider<CommunityLocalizationLocalDataSource>((ref) {
  return CommunityLocalizationLocalDataSource();
});

final communityLocalizationRemoteDataSourceProvider =
    Provider<CommunityLocalizationRemoteDataSource>((ref) {
  return CommunityLocalizationRemoteDataSource();
});

final communityLocalizationRepositoryProvider =
    Provider<CommunityLocalizationRepository>((ref) {
  final local = ref.watch(communityLocalizationLocalDataSourceProvider);
  final remote = ref.watch(communityLocalizationRemoteDataSourceProvider);
  return CommunityLocalizationRepositoryImpl(
    localDataSource: local,
    remoteDataSource: remote,
  );
});

final communityLocalizationNotifierProvider =
    NotifierProvider<CommunityLocalizationNotifier, CommunityLocalizationState>(
  CommunityLocalizationNotifier.new,
);
