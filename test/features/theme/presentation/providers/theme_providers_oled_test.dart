import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:iptv_stream_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/app_theme_config.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/neon_accent.dart';
import 'package:iptv_stream_app/features/theme/domain/repositories/theme_repository.dart';
import 'package:iptv_stream_app/features/theme/presentation/providers/theme_providers.dart';

class FakeThemeRepository implements ThemeRepository {
  AppThemeConfig currentConfig;
  int saveCount = 0;
  final List<AppThemeConfig> savedConfigs = [];

  FakeThemeRepository({this.currentConfig = const AppThemeConfig()});

  @override
  Future<AppThemeConfig> loadThemeConfig() async {
    return currentConfig;
  }

  @override
  Future<void> saveThemeConfig(AppThemeConfig config) async {
    saveCount++;
    currentConfig = config;
    savedConfigs.add(config);
  }
}

void main() {
  group('ThemeConfigNotifier OLED Pure Black Management', () {
    test('Initial provider state has oledPureBlack defaulted to true', () {
      // Arrange
      final fakeRepo = FakeThemeRepository();
      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      // Act & Assert
      final state = container.read(themeConfigProvider);
      expect(state.oledPureBlack, isTrue);
    });

    test('setOledPureBlack(false) updates state and persists to repository', () async {
      // Arrange
      final fakeRepo = FakeThemeRepository();
      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);
      expect(container.read(themeConfigProvider).oledPureBlack, isTrue);

      // Act
      await notifier.setOledPureBlack(false);

      // Assert
      expect(container.read(themeConfigProvider).oledPureBlack, isFalse);
      expect(fakeRepo.saveCount, equals(1));
      expect(fakeRepo.currentConfig.oledPureBlack, isFalse);
    });

    test('setOledPureBlack(true) updates state and persists when transitioning from false', () async {
      // Arrange
      final fakeRepo = FakeThemeRepository(
        currentConfig: const AppThemeConfig(oledPureBlack: false),
      );
      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);
      // Wait for async initial load
      await Future<void>.delayed(const Duration(milliseconds: 5));

      // Act
      await notifier.setOledPureBlack(true);

      // Assert
      expect(container.read(themeConfigProvider).oledPureBlack, isTrue);
      expect(fakeRepo.currentConfig.oledPureBlack, isTrue);
    });

    test('setOledPureBlack with identical value is a no-op (no duplicate persistence)', () async {
      // Arrange
      final fakeRepo = FakeThemeRepository();
      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);
      final initialSaveCount = fakeRepo.saveCount;

      // Act: already true by default, calling with true
      await notifier.setOledPureBlack(true);

      // Assert: no unnecessary disk save
      expect(container.read(themeConfigProvider).oledPureBlack, isTrue);
      expect(fakeRepo.saveCount, equals(initialSaveCount));
    });

    test('toggleOledPureBlack() alternates state and persists on each toggle', () async {
      // Arrange
      final fakeRepo = FakeThemeRepository();
      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);
      expect(container.read(themeConfigProvider).oledPureBlack, isTrue);

      // Act 1: Toggle from true -> false
      await notifier.toggleOledPureBlack();

      // Assert 1
      expect(container.read(themeConfigProvider).oledPureBlack, isFalse);
      expect(fakeRepo.currentConfig.oledPureBlack, isFalse);

      // Act 2: Toggle from false -> true
      await notifier.toggleOledPureBlack();

      // Assert 2
      expect(container.read(themeConfigProvider).oledPureBlack, isTrue);
      expect(fakeRepo.currentConfig.oledPureBlack, isTrue);
    });

    test('State persistence roundtrip with ThemeRepositoryImpl and file system', () async {
      // Arrange
      final tempDir = await Directory.systemTemp.createTemp('stream_oled_provider_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dataSource = ThemeLocalDataSource(directoryProvider: () async => tempDir);
      final repo = ThemeRepositoryImpl(localDataSource: dataSource);

      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);

      // Act
      await notifier.setNeonAccent(NeonAccent.racingYellow);
      await notifier.setOledPureBlack(false);

      // Verify loaded afresh from repo/disk
      final loaded = await repo.loadThemeConfig();
      expect(loaded.neonAccent, equals(NeonAccent.racingYellow));
      expect(loaded.oledPureBlack, isFalse);
    });
  });
}
