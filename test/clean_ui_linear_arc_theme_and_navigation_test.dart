import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/core/theme/app_theme.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_colors.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_radii.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_spacing.dart';
import 'package:iptv_stream_app/core/theme/tokens/app_typography.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/accent_selector/neon_accent_selector.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/command_bar/linear_command_bar.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/dock/quick_action_dock.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/hero_banner.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:iptv_stream_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/app_theme_config.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/neon_accent.dart';
import 'package:iptv_stream_app/features/theme/presentation/providers/theme_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prompt 77: NeonAccent & AppThemeConfig Domain Tests', () {
    test('NeonAccent enum properties match specifications', () {
      expect(NeonAccent.cyan.color, equals(const Color(0xFF00F0FF)));
      expect(NeonAccent.mint.color, equals(const Color(0xFF00FFA3)));
      expect(NeonAccent.purple.color, equals(const Color(0xFFB026FF)));
      expect(NeonAccent.racingYellow.color, equals(const Color(0xFFFFE600)));

      expect(NeonAccent.fromId('mint'), equals(NeonAccent.mint));
      expect(NeonAccent.fromId('purple'), equals(NeonAccent.purple));
      expect(NeonAccent.fromId('violet'), equals(NeonAccent.purple));
      expect(NeonAccent.fromId('racingyellow'), equals(NeonAccent.racingYellow));
      expect(NeonAccent.fromId('volt'), equals(NeonAccent.racingYellow));
      expect(NeonAccent.fromId('unknown'), equals(NeonAccent.cyan));
    });

    test('AppThemeConfig copyWith and serialization roundtrip', () {
      const config = AppThemeConfig(
        neonAccent: NeonAccent.mint,
        contrastMultiplier: 1.25,
        reduceMotion: true,
      );

      final json = config.toJson();
      final restored = AppThemeConfig.fromJson(json);

      expect(restored.neonAccent, equals(NeonAccent.mint));
      expect(restored.contrastMultiplier, equals(1.25));
      expect(restored.reduceMotion, isTrue);
      expect(restored, equals(config));
      expect(restored.hashCode, equals(config.hashCode));
      expect(restored.toString(), contains('Cyber Mint'));
    });
  });

  group('Prompt 77: Design Tokens & Concentric Radii Tests', () {
    test('ConcentricRadii.inner calculates exact optical radii and clamps to 0', () {
      expect(ConcentricRadii.inner(16.0, 8.0), equals(8.0));
      expect(ConcentricRadii.inner(24.0, 12.0), equals(12.0));
      expect(ConcentricRadii.inner(8.0, 12.0), equals(0.0));

      final borderRadius = ConcentricRadii.innerBorderRadius(
        outerRadius: 28.0,
        padding: 8.0,
      );
      expect(borderRadius.topLeft.x, equals(20.0));
    });

    test('AppColors ultra-dark palette and micro-borders are calibrated', () {
      expect(AppColors.background, equals(const Color(0xFF08090C)));
      expect(AppColors.surface1, equals(const Color(0xFF0F1116)));
      expect(AppColors.surface2, equals(const Color(0xFF161922)));
      expect(AppColors.surface3, equals(const Color(0xFF1D2230)));
      expect(AppColors.borderSubtle, equals(const Color(0x14FFFFFF)));
    });

    test('AppSpacing and AppTypography provide expected constants', () {
      expect(AppSpacing.md, equals(16.0));
      expect(AppSpacing.lg, equals(24.0));
      expect(AppTypography.displayLarge.fontSize, equals(28.0));
      expect(AppTypography.displayLarge.letterSpacing, equals(-0.6));
    });

    test('AppTheme.buildTheme applies active neon accent and dark palette', () {
      const config = AppThemeConfig(
        neonAccent: NeonAccent.purple,
        oledPureBlack: false,
      );
      final theme = AppTheme.buildTheme(config);

      expect(theme.scaffoldBackgroundColor, equals(AppColors.background));
      expect(theme.colorScheme.primary, equals(NeonAccent.purple.color));
      expect(theme.colorScheme.surface, equals(AppColors.surface2));
      expect(theme.cardTheme.color, equals(AppColors.surface2));
    });
  });

  group('Prompt 77: Data Layer & Riverpod Notifier Tests', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('stream_theme_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('ThemeLocalDataSource and ThemeRepositoryImpl save and load atomically', () async {
      final dataSource = ThemeLocalDataSource(directoryProvider: () async => tempDir);
      final repo = ThemeRepositoryImpl(localDataSource: dataSource);

      // Verify default when no file exists
      final initial = await repo.loadThemeConfig();
      expect(initial.neonAccent, equals(NeonAccent.cyan));

      // Save custom config
      const custom = AppThemeConfig(
        neonAccent: NeonAccent.racingYellow,
        contrastMultiplier: 1.1,
      );
      await repo.saveThemeConfig(custom);

      final loaded = await repo.loadThemeConfig();
      expect(loaded.neonAccent, equals(NeonAccent.racingYellow));
      expect(loaded.contrastMultiplier, equals(1.1));
    });

    test('ThemeConfigNotifier mutates state and updates accent in 0ms', () async {
      final dataSource = ThemeLocalDataSource(directoryProvider: () async => tempDir);
      final repo = ThemeRepositoryImpl(localDataSource: dataSource);

      final container = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(themeConfigProvider.notifier);
      expect(container.read(themeConfigProvider).neonAccent, equals(NeonAccent.cyan));

      await notifier.setNeonAccent(NeonAccent.mint);
      expect(container.read(themeConfigProvider).neonAccent, equals(NeonAccent.mint));

      await notifier.setContrastMultiplier(1.3);
      expect(container.read(themeConfigProvider).contrastMultiplier, equals(1.3));

      await notifier.toggleReduceMotion();
      expect(container.read(themeConfigProvider).reduceMotion, isTrue);
    });
  });

  group('Prompt 77: Presentation Widgets & 1-Tap Navigation Tests', () {
    testWidgets('NeonAccentSelector renders all 4 accents and toggles selection', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: NeonAccentSelector(),
            ),
          ),
        ),
      );

      // Verify all 4 accent tooltips are present
      expect(find.byType(Tooltip), findsNWidgets(4));
      expect(find.byTooltip('Electric Cyan'), findsOneWidget);
      expect(find.byTooltip('Cyber Mint'), findsOneWidget);
      expect(find.byTooltip('Neon Violet'), findsOneWidget);
      expect(find.byTooltip('Racing Volt'), findsOneWidget);

      // Tap Cyber Mint
      await tester.tap(find.byTooltip('Cyber Mint'));
      await tester.pumpAndSettle();

      expect(container.read(themeConfigProvider).neonAccent, equals(NeonAccent.mint));
    });

    testWidgets('QuickActionDock renders 8 1-tap action buttons', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: QuickActionDock(),
            ),
          ),
        ),
      );

      expect(find.byTooltip('TV'), findsOneWidget);
      expect(find.byTooltip('Deportes'), findsOneWidget);
      expect(find.byTooltip('VOD'), findsOneWidget);
      expect(find.byTooltip('Descargas'), findsOneWidget);
      expect(find.byTooltip('Red P2P'), findsOneWidget);
      expect(find.byTooltip('Cast TV'), findsOneWidget);
      expect(find.byTooltip('Búsqueda'), findsOneWidget);
      expect(find.byTooltip('Acento'), findsOneWidget);
    });

    testWidgets('LinearCommandBar renders search input and filters items', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: LinearCommandBar(),
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Ver Canales de Televisión'), findsOneWidget);
      expect(find.text('Match Center (Fútbol en Vivo)'), findsOneWidget);

      // Filter commands
      await tester.enterText(find.byType(TextField), 'P2P');
      await tester.pumpAndSettle();

      expect(find.text('Red P2P & Enjambre'), findsOneWidget);
      expect(find.text('Ver Canales de Televisión'), findsNothing);

      // Keyboard navigation with arrow down and escape
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    });

    testWidgets('HeroBanner renders with concentric buttons and active accent', (tester) async {
      const channel = ChannelEntity(
        id: 'tv_1',
        name: 'StreamPulse Deportes HD',
        urlStream: 'https://test.com/stream.m3u8',
        category: 'Deportes',
      );

      bool playTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(const AppThemeConfig(neonAccent: NeonAccent.mint)),
          home: Scaffold(
            body: HeroBanner(
              channel: channel,
              onPlay: () => playTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('StreamPulse Deportes HD'), findsOneWidget);
      expect(find.text('DESTACADO • EN VIVO'), findsOneWidget);
      expect(find.text('Reproducir'), findsOneWidget);

      await tester.tap(find.text('Reproducir'));
      await tester.pump();
      expect(playTapped, isTrue);
    });
  });

  group('Prompt 77: Multi-Viewport Responsive Tests (0 Overflows)', () {
    testWidgets('QuickActionDock renders cleanly on Mobile (390 x 844)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  SizedBox.expand(),
                  QuickActionDock(),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(QuickActionDock), findsOneWidget);
    });

    testWidgets('QuickActionDock renders cleanly on Tablet (820 x 1180)', (tester) async {
      tester.view.physicalSize = const Size(820, 1180);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  SizedBox.expand(),
                  QuickActionDock(),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(QuickActionDock), findsOneWidget);
    });

    testWidgets('LinearCommandBar renders cleanly on Smart TV (1920 x 1080)', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: LinearCommandBar(),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(LinearCommandBar), findsOneWidget);
    });

    testWidgets('NeonAccentSelector.show renders on Mobile (390 x 844) without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => NeonAccentSelector.show(context),
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Acentos Neón (Arc Browser)'), findsOneWidget);
      expect(find.text('Electric Cyan'), findsOneWidget);
      expect(find.text('Cyber Mint'), findsOneWidget);
    });

    testWidgets('NeonAccentSelector.show renders on narrow viewport (320 x 568) without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => NeonAccentSelector.show(context),
                  child: const Text('Open Sheet Narrow'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet Narrow'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Acentos Neón (Arc Browser)'), findsOneWidget);
    });
  });
}
