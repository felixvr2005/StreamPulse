import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/personalization/data/datasources/personalization_local_datasource.dart';
import 'package:iptv_stream_app/features/personalization/domain/entities/app_personalization_config.dart';
import 'package:iptv_stream_app/features/personalization/presentation/providers/personalization_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  late PersonalizationLocalDataSource dataSource;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('personalization_test_');
    dataSource = PersonalizationLocalDataSource(
      directoryProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('PersonalizationLocalDataSource', () {
    test('returns default config when file does not exist', () async {
      final config = await dataSource.loadConfig();
      expect(config.density, equals(UiDensity.comfortable));
      expect(config.enableGradients, isTrue);
      expect(config.cardBorderRadius, equals(12.0));
    });

    test('saves and reloads config accurately', () async {
      const customConfig = AppPersonalizationConfig(
        density: UiDensity.compact,
        cardBorderRadius: 16.0,
        enableGradients: false,
        showLiveBadges: false,
        enablePosterGlow: false,
        enableHapticFeedback: false,
        maxSearchResults: 100,
        compactDrawer: true,
      );

      await dataSource.saveConfig(customConfig);
      final loaded = await dataSource.loadConfig();

      expect(loaded, equals(customConfig));
      expect(loaded.density, equals(UiDensity.compact));
      expect(loaded.compactDrawer, isTrue);
    });
  });

  group('PersonalizationConfigNotifier', () {
    test('updates density and notifies listeners', () async {
      final container = ProviderContainer(
        overrides: [
          personalizationDataSourceProvider.overrideWithValue(dataSource),
        ],
      );
      addTearDown(container.dispose);

      final initial = container.read(personalizationConfigProvider);
      expect(initial.density, equals(UiDensity.comfortable));

      await container
          .read(personalizationConfigProvider.notifier)
          .setDensity(UiDensity.spacious);

      final updated = container.read(personalizationConfigProvider);
      expect(updated.density, equals(UiDensity.spacious));
    });

    test('toggles options correctly', () async {
      final container = ProviderContainer(
        overrides: [
          personalizationDataSourceProvider.overrideWithValue(dataSource),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(personalizationConfigProvider.notifier);
      await notifier.togglePosterGlow();
      expect(container.read(personalizationConfigProvider).enablePosterGlow, isFalse);

      await notifier.togglePosterGlow();
      expect(container.read(personalizationConfigProvider).enablePosterGlow, isTrue);
    });
  });
}
