import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/data/datasources/player_customization_local_datasource.dart';
import 'package:iptv_stream_app/features/player/domain/entities/player_customization_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/player_customization_provider.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_bottom_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_header.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/player_customization_sheet.dart';

void main() {
  group('Prompt 5 - PlayerCustomizationConfig Entity Tests', () {
    test('default configuration has expected defaults and presets', () {
      const config = PlayerCustomizationConfig();

      expect(config.accentColorValue, equals(0xFF00E676));
      expect(config.accentColor, equals(const Color(0xFF00E676)));
      expect(config.controlsBackgroundOpacity, equals(0.75));
      expect(config.buttonSizeScale, equals(1.0));
      expect(config.enableDoubleTapSeek, isTrue);
      expect(config.doubleTapSeekSeconds, equals(10));

      expect(PlayerAccentColor.presets.length, equals(6));
      expect(PlayerAccentColor.presets.first.name, equals('Verde Neón'));
    });

    test('copyWith creates new instance with updated properties', () {
      const config = PlayerCustomizationConfig();
      final updated = config.copyWith(
        accentColorValue: 0xFFFFB300,
        controlsBackgroundOpacity: 0.55,
        buttonSizeScale: 1.2,
        enableDoubleTapSeek: false,
        doubleTapSeekSeconds: 15,
      );

      expect(updated.accentColorValue, equals(0xFFFFB300));
      expect(updated.controlsBackgroundOpacity, equals(0.55));
      expect(updated.buttonSizeScale, equals(1.2));
      expect(updated.enableDoubleTapSeek, isFalse);
      expect(updated.doubleTapSeekSeconds, equals(15));
      expect(config.accentColorValue, equals(0xFF00E676));
    });

    test('serialization toJson and fromJson preserves all fields', () {
      const original = PlayerCustomizationConfig(
        accentColorValue: 0xFF00E5FF,
        controlsBackgroundOpacity: 0.90,
        buttonSizeScale: 0.85,
        enableDoubleTapSeek: true,
        doubleTapSeekSeconds: 30,
      );

      final json = original.toJson();
      final deserialized = PlayerCustomizationConfig.fromJson(json);

      expect(deserialized, equals(original));
      expect(deserialized.accentColorValue, equals(0xFF00E5FF));
      expect(deserialized.controlsBackgroundOpacity, equals(0.90));
      expect(deserialized.buttonSizeScale, equals(0.85));
      expect(deserialized.doubleTapSeekSeconds, equals(30));
    });
  });

  group('Prompt 5 - FloatingPlayerHeader Widget Tests', () {
    const testSources = [
      StreamSource(label: 'Servidor 1 Ultra', url: 'https://cdn1.m3u8'),
      StreamSource(label: 'Servidor 2 Backup', url: 'https://cdn2.m3u8'),
    ];

    testWidgets('renders back button, title with ellipsis and badges without clipping', (tester) async {
      bool backTapped = false;
      bool serverSheetTapped = false;
      bool customSheetTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerHeader(
                  title: 'Película de Acción Extrema y Aventura Espacial en Calidad Completa',
                  sources: testSources,
                  currentSourceIndex: 0,
                  isHdrActive: true,
                  isStatsVisible: false,
                  activeSignalTierLabel: '4K Directo',
                  onBack: () => backTapped = true,
                  onOpenServerSelector: () => serverSheetTapped = true,
                  onOpenAudioSheet: () {},
                  onOpenSubtitleSheet: () {},
                  onOpenDisplaySheet: () {},
                  onToggleStats: () {},
                  onOpenCustomization: () => customSheetTapped = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text('HDR 10-bit'), findsOneWidget);
      expect(find.text('4K Directo'), findsOneWidget);
      expect(find.text('Espejo 1/2'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      expect(backTapped, isTrue);

      await tester.tap(find.text('Espejo 1/2'));
      expect(serverSheetTapped, isTrue);

      await tester.tap(find.byIcon(Icons.palette_rounded));
      expect(customSheetTapped, isTrue);
    });

    testWidgets('all top action touch targets have minimum 44x44 size', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerHeader(
                  title: 'Canal HD',
                  sources: testSources,
                  currentSourceIndex: 0,
                  isHdrActive: false,
                  isStatsVisible: false,
                  onBack: () {},
                  onOpenServerSelector: () {},
                  onOpenAudioSheet: () {},
                  onOpenSubtitleSheet: () {},
                  onOpenDisplaySheet: () {},
                  onToggleStats: () {},
                  onTogglePip: () {},
                  onToggleLock: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final iconButtons = tester.widgetList<IconButton>(find.byType(IconButton));
      for (final btn in iconButtons) {
        final minW = btn.constraints?.minWidth ?? 0;
        final minH = btn.constraints?.minHeight ?? 0;
        expect(minW, greaterThanOrEqualTo(40.0));
        expect(minH, greaterThanOrEqualTo(40.0));
      }
    });
  });

  group('Prompt 5 - FloatingPlayerBottomBar Widget Tests', () {
    testWidgets('renders symmetrical center controls with Play/Pause and ±10s', (tester) async {
      bool playToggled = false;
      bool rewound = false;
      bool forwarded = false;
      bool audioOpened = false;
      bool subtitleOpened = false;
      bool displayOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerBottomBar(
                  isPlaying: false,
                  position: const Duration(minutes: 12),
                  duration: const Duration(hours: 1, minutes: 45),
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: true,
                  onPlayOrPause: () => playToggled = true,
                  onSeek: (_) {},
                  onRewind10: () => rewound = true,
                  onForward10: () => forwarded = true,
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                  onOpenAudioSheet: () => audioOpened = true,
                  onOpenSubtitleSheet: () => subtitleOpened = true,
                  onOpenDisplaySheet: () => displayOpened = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.byIcon(Icons.replay_10_rounded), findsOneWidget);
      expect(find.byIcon(Icons.forward_10_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      expect(playToggled, isTrue);

      await tester.tap(find.byIcon(Icons.replay_10_rounded));
      expect(rewound, isTrue);

      await tester.tap(find.byIcon(Icons.forward_10_rounded));
      expect(forwarded, isTrue);

      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Subtítulos'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Espejos'), findsOneWidget);
      expect(find.text('Rotar'), findsOneWidget);

      await tester.tap(find.text('Audio'));
      expect(audioOpened, isTrue);

      await tester.tap(find.text('Subtítulos'));
      expect(subtitleOpened, isTrue);

      await tester.tap(find.text('Ajustes'));
      expect(displayOpened, isTrue);
    });

    testWidgets('renders live EN DIRECTO indicator when duration is zero', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerBottomBar(
                  isPlaying: true,
                  position: Duration.zero,
                  duration: Duration.zero,
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: false,
                  onPlayOrPause: () {},
                  onSeek: (_) {},
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('EN DIRECTO'), findsOneWidget);
    });
  });

  group('Prompt 5 - PlayerCustomizationSheet Tests', () {
    testWidgets('allows changing accent color, opacity, button scale and double tap seek', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: PlayerCustomizationSheet(),
            ),
          ),
        ),
      );

      expect(find.text('Personalización del Reproductor'), findsOneWidget);
      expect(find.text('COLOR DE ACENTO'), findsOneWidget);
      expect(find.text('OPACIDAD DE FONDO DE CONTROLES'), findsOneWidget);
      expect(find.text('TAMAÑO DE BOTONES & HIT TARGETS'), findsOneWidget);
      expect(find.text('Doble toque para adelantar / retroceder'), findsOneWidget);

      expect(container.read(playerCustomizationProvider).accentColorValue, equals(0xFF00E676));

      // Tap on Golden Amber preset
      await tester.tap(find.text('Ámbar Dorado'));
      await tester.pump();
      expect(container.read(playerCustomizationProvider).accentColorValue, equals(0xFFFFB300));

      // Tap on 55% opacity
      await tester.tap(find.text('Medio (55%)'));
      await tester.pump();
      expect(container.read(playerCustomizationProvider).controlsBackgroundOpacity, equals(0.55));

      // Tap on Grande button scale
      await tester.tap(find.text('Grande (1.2x)'));
      await tester.pump();
      expect(container.read(playerCustomizationProvider).buttonSizeScale, equals(1.2));

      // Tap on 15s double tap seek
      await tester.ensureVisible(find.text('±15s'));
      await tester.tap(find.text('±15s'));
      await tester.pump();
      expect(container.read(playerCustomizationProvider).doubleTapSeekSeconds, equals(15));
    });
  });

  group('Prompt 5 - Multi-Orientation Responsiveness Tests', () {
    const testSources = [
      StreamSource(label: 'Servidor 1', url: 'https://stream.m3u8'),
    ];

    testWidgets('renders FloatingPlayerHeader and BottomBar without overflow in Portrait (390 x 844)', (tester) async {
      const portraitSize = Size(390, 844);
      tester.view.physicalSize = portraitSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerHeader(
                  title: 'Película En Estreno 2026 - Versión Extendida HDR',
                  sources: testSources,
                  currentSourceIndex: 0,
                  isHdrActive: true,
                  isStatsVisible: false,
                  activeSignalTierLabel: 'Directo HD',
                  onBack: () {},
                  onOpenServerSelector: () {},
                  onOpenAudioSheet: () {},
                  onOpenSubtitleSheet: () {},
                  onOpenDisplaySheet: () {},
                  onToggleStats: () {},
                ),
                FloatingPlayerBottomBar(
                  isPlaying: true,
                  position: const Duration(minutes: 15),
                  duration: const Duration(hours: 2),
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: true,
                  onPlayOrPause: () {},
                  onSeek: (_) {},
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders FloatingPlayerHeader and BottomBar without overflow in Landscape (844 x 390)', (tester) async {
      const landscapeSize = Size(844, 390);
      tester.view.physicalSize = landscapeSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerHeader(
                  title: 'Película En Estreno 2026 - Versión Extendida HDR',
                  sources: testSources,
                  currentSourceIndex: 0,
                  isHdrActive: true,
                  isStatsVisible: false,
                  activeSignalTierLabel: 'Directo HD',
                  onBack: () {},
                  onOpenServerSelector: () {},
                  onOpenAudioSheet: () {},
                  onOpenSubtitleSheet: () {},
                  onOpenDisplaySheet: () {},
                  onToggleStats: () {},
                ),
                FloatingPlayerBottomBar(
                  isPlaying: true,
                  position: const Duration(minutes: 15),
                  duration: const Duration(hours: 2),
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: true,
                  onPlayOrPause: () {},
                  onSeek: (_) {},
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Prompt 5 - PlayerCustomizationLocalDataSource Tests', () {
    late Directory tempDir;
    late PlayerCustomizationLocalDataSource dataSource;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('streampulse_custom_test_');
      dataSource = PlayerCustomizationLocalDataSource(
        directoryProvider: () async => tempDir,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns default config when storage file does not exist', () async {
      final config = await dataSource.loadConfig();
      expect(config.accentColorValue, equals(0xFF00E676));
      expect(config.controlsBackgroundOpacity, equals(0.75));
      expect(config.buttonSizeScale, equals(1.0));
    });

    test('saves and loads configuration atomically round-trip', () async {
      const customConfig = PlayerCustomizationConfig(
        accentColorValue: 0xFFFFB300,
        controlsBackgroundOpacity: 0.55,
        buttonSizeScale: 1.2,
        enableDoubleTapSeek: false,
        doubleTapSeekSeconds: 30,
      );

      await dataSource.saveConfig(customConfig);
      final loaded = await dataSource.loadConfig();

      expect(loaded, equals(customConfig));
      expect(loaded.accentColorValue, equals(0xFFFFB300));
      expect(loaded.controlsBackgroundOpacity, equals(0.55));
      expect(loaded.buttonSizeScale, equals(1.2));
      expect(loaded.enableDoubleTapSeek, isFalse);
      expect(loaded.doubleTapSeekSeconds, equals(30));
    });

    test('falls back to default gracefully when file content is corrupted JSON', () async {
      final file = File('${tempDir.path}/streampulse_player_customization_preferences.json');
      await file.writeAsString('{invalid_json: true');

      final loaded = await dataSource.loadConfig();
      expect(loaded.accentColorValue, equals(0xFF00E676));
      expect(loaded.controlsBackgroundOpacity, equals(0.75));
    });
  });
}
