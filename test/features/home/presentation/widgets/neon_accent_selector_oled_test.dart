import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/accent_selector/neon_accent_selector.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/app_theme_config.dart';
import 'package:iptv_stream_app/features/theme/domain/repositories/theme_repository.dart';
import 'package:iptv_stream_app/features/theme/presentation/providers/theme_providers.dart';

class InMemoryThemeRepository implements ThemeRepository {
  AppThemeConfig config;
  InMemoryThemeRepository([this.config = const AppThemeConfig()]);

  @override
  Future<AppThemeConfig> loadThemeConfig() async => config;

  @override
  Future<void> saveThemeConfig(AppThemeConfig newConfig) async {
    config = newConfig;
  }
}

Widget _buildTestApp({
  required WidgetRef Function(BuildContext)? onBuild,
  required InMemoryThemeRepository repository,
}) {
  return ProviderScope(
    overrides: [
      themeRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return Center(
              child: ElevatedButton(
                key: const Key('open_sheet_button'),
                onPressed: () => NeonAccentSelector.show(context),
                child: const Text('Configurar Tema'),
              ),
            );
          },
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NeonAccentSelector OLED Pure Black Modal Sheet Tests', () {
    testWidgets('NeonAccentSheet displays OLED switch with battery saving subtitle and accessibility badge', (tester) async {
      // Arrange
      final repository = InMemoryThemeRepository(const AppThemeConfig(oledPureBlack: true));

      await tester.pumpWidget(
        _buildTestApp(
          onBuild: null,
          repository: repository,
        ),
      );

      // Act: Open modal sheet
      await tester.tap(find.byKey(const Key('open_sheet_button')));
      await tester.pumpAndSettle();

      // Assert - Header & existing elements remain intact
      expect(find.text('Acentos Neón (Arc Browser)'), findsOneWidget);

      // Assert - OLED Pure Black toggle row components
      expect(find.text('Negro Puro OLED (#000000)'), findsOneWidget);
      expect(find.textContaining('batería'), findsWidgets); // Battery saving info
      expect(find.textContaining('WCAG'), findsWidgets); // Accessibility badge

      // Assert - Switch widget presence and initial state
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      final switchWidget = tester.widget<Switch>(switchFinder);
      expect(switchWidget.value, isTrue);
    });

    testWidgets('Tapping OLED switch updates oledPureBlack state in themeConfigProvider', (tester) async {
      // Arrange
      final repository = InMemoryThemeRepository(const AppThemeConfig(oledPureBlack: true));
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            themeRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: Consumer(
                  builder: (context, ref, child) {
                    capturedRef = ref;
                    return ElevatedButton(
                      key: const Key('open_sheet_button'),
                      onPressed: () => NeonAccentSelector.show(context),
                      child: const Text('Abrir'),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Open sheet
      await tester.tap(find.byKey(const Key('open_sheet_button')));
      await tester.pumpAndSettle();

      expect(capturedRef.read(themeConfigProvider).oledPureBlack, isTrue);

      // Act: Tap switch to disable OLED Pure Black
      final switchFinder = find.byType(Switch);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Assert: State flipped to false
      expect(capturedRef.read(themeConfigProvider).oledPureBlack, isFalse);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      // Act: Tap switch again to enable OLED Pure Black
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Assert: State flipped back to true
      expect(capturedRef.read(themeConfigProvider).oledPureBlack, isTrue);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });
  });

  group('NeonAccentSelector OLED Multi-Viewport Responsive Tests (0 RenderFlex Overflows)', () {
    testWidgets('Renders modal sheet cleanly on Small Mobile (320 x 568) with 0 overflows', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repository = InMemoryThemeRepository();

      await tester.pumpWidget(
        _buildTestApp(
          onBuild: null,
          repository: repository,
        ),
      );

      await tester.tap(find.byKey(const Key('open_sheet_button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Negro Puro OLED (#000000)'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('Renders modal sheet cleanly on Standard Mobile (390 x 844) with 0 overflows', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repository = InMemoryThemeRepository();

      await tester.pumpWidget(
        _buildTestApp(
          onBuild: null,
          repository: repository,
        ),
      );

      await tester.tap(find.byKey(const Key('open_sheet_button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Negro Puro OLED (#000000)'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('Renders modal sheet cleanly on Tablet (1024 x 768) with 0 overflows', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repository = InMemoryThemeRepository();

      await tester.pumpWidget(
        _buildTestApp(
          onBuild: null,
          repository: repository,
        ),
      );

      await tester.tap(find.byKey(const Key('open_sheet_button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Negro Puro OLED (#000000)'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}
