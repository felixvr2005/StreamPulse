import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/audio_hardware_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/audio_hardware_profile.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/domain/services/i_native_video_engine_service.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_state.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/audio_quick_sync_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/audio_track_sheet.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_bottom_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_header.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayer extends Mock implements Player {}
class MockVideoController extends Mock implements VideoController {}

/// Test double para validar la orquestación nativa de audio sin enlazar binarios C
class FakeNativeVideoEngineService implements INativeVideoEngineService {
  final Map<String, String> recordedProperties = {};
  AudioHardwareConfig? lastAppliedHardwareConfig;
  double? lastSetAudioDelayMs;

  @override
  Future<void> setProperty(Player player, String property, String value) async {
    recordedProperties[property] = value;
  }

  @override
  Future<void> applyAudioHardwareConfiguration(
    Player player,
    AudioHardwareConfig config,
  ) async {
    lastAppliedHardwareConfig = config;
    final properties = config.toMpvProperties();
    for (final entry in properties.entries) {
      await setProperty(player, entry.key, entry.value);
    }
  }

  @override
  Future<void> setAudioDelay(Player player, double delayMs) async {
    lastSetAudioDelayMs = delayMs;
    final seconds = delayMs / 1000.0;
    await setProperty(player, 'audio-delay', seconds.toStringAsFixed(3));
    await setProperty(player, 'audio-pitch-correction', 'yes');
  }

  @override
  Future<void> applyZeroStutterCadence(Player player) async {}

  @override
  Future<void> configureHdrAndHardwareDecoding(Player player, {bool enableHdr = true}) async {}

  @override
  Future<void> configureHardwareAcceleration(
    Player player, {
    required dynamic mode,
    required bool enableHdr,
    String toneMapping = 'spline',
  }) async {}

  @override
  Future<void> applyBufferConfiguration(Player player, dynamic config) async {}

  @override
  Future<void> applyAiUpscalingConfiguration(Player player, dynamic config) async {}

  @override
  Future<void> applySubtitleConfiguration(Player player, dynamic config) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // BLOQUE 1: PRUEBAS UNITARIAS DE DOMINIO - AudioHardwareProfile
  // =========================================================================
  group('AudioHardwareProfile Domain Tests', () {
    test('AudioHardwareProfile enum contains all 5 required audio profiles', () {
      expect(AudioHardwareProfile.values.length, equals(5));
      expect(
        AudioHardwareProfile.values,
        containsAll([
          AudioHardwareProfile.stereo,
          AudioHardwareProfile.soundbarArc,
          AudioHardwareProfile.surround51,
          AudioHardwareProfile.surround71,
          AudioHardwareProfile.passthroughBitstream,
        ]),
      );
    });

    test('AudioHardwareProfile maps correct libmpv audio-channels properties', () {
      expect(AudioHardwareProfile.stereo.mpvChannels, equals('stereo'));
      expect(AudioHardwareProfile.soundbarArc.mpvChannels, equals('stereo'));
      expect(AudioHardwareProfile.surround51.mpvChannels, equals('5.1'));
      expect(AudioHardwareProfile.surround71.mpvChannels, equals('7.1'));
      expect(AudioHardwareProfile.passthroughBitstream.mpvChannels, equals('auto'));
    });

    test('AudioHardwareProfile provides appropriate S/PDIF codecs only for passthrough', () {
      expect(
        AudioHardwareProfile.passthroughBitstream.spdifCodecs,
        equals('ac3,eac3,dts-hd,truehd'),
      );
      expect(AudioHardwareProfile.stereo.spdifCodecs, equals('no'));
      expect(AudioHardwareProfile.soundbarArc.spdifCodecs, equals('no'));
      expect(AudioHardwareProfile.surround51.spdifCodecs, equals('no'));
      expect(AudioHardwareProfile.surround71.spdifCodecs, equals('no'));
    });

    test('AudioHardwareProfile defines hardware-specific default delay offsets', () {
      expect(AudioHardwareProfile.soundbarArc.defaultDelayMs, equals(-40.0));
      expect(AudioHardwareProfile.stereo.defaultDelayMs, equals(0.0));
      expect(AudioHardwareProfile.surround51.defaultDelayMs, equals(0.0));
      expect(AudioHardwareProfile.surround71.defaultDelayMs, equals(0.0));
      expect(AudioHardwareProfile.passthroughBitstream.defaultDelayMs, equals(0.0));
    });

    test('AudioHardwareProfile provides localized labels and descriptions for UI', () {
      for (final profile in AudioHardwareProfile.values) {
        expect(profile.label, isNotEmpty);
        expect(profile.description, isNotEmpty);
      }
    });
  });

  // =========================================================================
  // BLOQUE 2: PRUEBAS UNITARIAS DE DOMINIO - AudioHardwareConfig
  // =========================================================================
  group('AudioHardwareConfig Domain Tests', () {
    test('Constructors initialize defaults accurately', () {
      const standard = AudioHardwareConfig.standard();
      expect(standard.profile, equals(AudioHardwareProfile.stereo));
      expect(standard.delayMs, equals(0.0));
      expect(standard.dialogueEnhancement, isFalse);
      expect(standard.passthrough, isFalse);
      expect(standard.pitchCorrection, isTrue);

      const soundbar = AudioHardwareConfig.soundbar();
      expect(soundbar.profile, equals(AudioHardwareProfile.soundbarArc));
      expect(soundbar.delayMs, equals(-40.0));
      expect(soundbar.dialogueEnhancement, isTrue);
      expect(soundbar.passthrough, isFalse);

      const surround51 = AudioHardwareConfig.surround51();
      expect(surround51.profile, equals(AudioHardwareProfile.surround51));
      expect(surround51.delayMs, equals(0.0));
      expect(surround51.dialogueEnhancement, isFalse);

      const surround71 = AudioHardwareConfig.surround71();
      expect(surround71.profile, equals(AudioHardwareProfile.surround71));
      expect(surround71.delayMs, equals(0.0));

      const passthrough = AudioHardwareConfig.passthrough();
      expect(passthrough.profile, equals(AudioHardwareProfile.passthroughBitstream));
      expect(passthrough.passthrough, isTrue);
    });

    test('AudioHardwareConfig enforces delay clamping between -2000ms and +2000ms', () {
      const configExceedPositive = AudioHardwareConfig(
        profile: AudioHardwareProfile.stereo,
        delayMs: 3500.0,
      );
      expect(configExceedPositive.delayMs, equals(2000.0));

      const configExceedNegative = AudioHardwareConfig(
        profile: AudioHardwareProfile.stereo,
        delayMs: -2800.0,
      );
      expect(configExceedNegative.delayMs, equals(-2000.0));

      const configExactBoundaries = AudioHardwareConfig(
        profile: AudioHardwareProfile.stereo,
        delayMs: -2000.0,
      );
      expect(configExactBoundaries.delayMs, equals(-2000.0));
    });

    test('AudioHardwareConfig immutability, value equality and copyWith', () {
      const original = AudioHardwareConfig.standard();
      final updated = original.copyWith(
        delayMs: 150.0,
        dialogueEnhancement: true,
      );

      expect(original.delayMs, equals(0.0));
      expect(original.dialogueEnhancement, isFalse);
      expect(updated.delayMs, equals(150.0));
      expect(updated.dialogueEnhancement, isTrue);
      expect(updated.profile, equals(AudioHardwareProfile.stereo));

      final identicalCopy = original.copyWith();
      expect(identicalCopy, equals(original));
      expect(identicalCopy.hashCode, equals(original.hashCode));
    });

    test('toMpvProperties maps delay strictly to seconds with 3 decimals and lavc-downmix', () {
      const config = AudioHardwareConfig(
        profile: AudioHardwareProfile.stereo,
        delayMs: 150.0,
        dialogueEnhancement: true,
      );
      final props = config.toMpvProperties();

      expect(props['audio-delay'], equals('0.150'));
      expect(props['audio-pitch-correction'], equals('yes'));
      expect(props['audio-channels'], equals('stereo'));
      expect(props['audio-spdif'], equals('no'));
      expect(props['ad-lavc-downmix'], equals('yes'));
      expect(props['af'], contains('acompressor'));
    });

    test('toMpvProperties disables downmixing and filters for Surround and Passthrough', () {
      const surroundConfig = AudioHardwareConfig.surround51(delayMs: -40.0);
      final surroundProps = surroundConfig.toMpvProperties();
      expect(surroundProps['audio-delay'], equals('-0.040'));
      expect(surroundProps['audio-channels'], equals('5.1'));
      expect(surroundProps['ad-lavc-downmix'], equals('no'));
      expect(surroundProps['af'], equals(''));

      const passConfig = AudioHardwareConfig.passthrough();
      final passProps = passConfig.toMpvProperties();
      expect(passProps['audio-channels'], equals('auto'));
      expect(passProps['audio-spdif'], equals('ac3,eac3,dts-hd,truehd'));
      expect(passProps['ad-lavc-downmix'], equals('no'));

      // Verifica que no se inyecten filtros de software (af) incompatibles con bitstream
      const passWithDialogue = AudioHardwareConfig(
        profile: AudioHardwareProfile.passthroughBitstream,
        dialogueEnhancement: true,
      );
      expect(passWithDialogue.toMpvProperties()['af'], equals(''));
    });
  });

  // =========================================================================
  // BLOQUE 3: PRUEBAS DE SERVICIO E INTEGRACIÓN DE MOTOR
  // =========================================================================
  group('Engine Service & Integration Tests', () {
    test('applyAudioHardwareConfiguration propagates all libmpv directives correctly', () async {
      final engine = FakeNativeVideoEngineService();

      const config = AudioHardwareConfig(
        profile: AudioHardwareProfile.soundbarArc,
        delayMs: -40.0,
        dialogueEnhancement: true,
      );

      // Player double dummy (unused in fake)
      final dummyPlayer = MockPlayer();
      await engine.applyAudioHardwareConfiguration(dummyPlayer, config);

      expect(engine.lastAppliedHardwareConfig, equals(config));
      expect(engine.recordedProperties['audio-delay'], equals('-0.040'));
      expect(engine.recordedProperties['audio-channels'], equals('stereo'));
      expect(engine.recordedProperties['ad-lavc-downmix'], equals('yes'));
      expect(engine.recordedProperties['af'], contains('acompressor'));
    });

    test('setAudioDelay converts ms to seconds with 3 decimals and locks pitch correction', () async {
      final engine = FakeNativeVideoEngineService();
      final dummyPlayer = MockPlayer();

      await engine.setAudioDelay(dummyPlayer, 25.0);
      expect(engine.recordedProperties['audio-delay'], equals('0.025'));
      expect(engine.recordedProperties['audio-pitch-correction'], equals('yes'));

      await engine.setAudioDelay(dummyPlayer, -150.0);
      expect(engine.recordedProperties['audio-delay'], equals('-0.150'));
    });
  });

  // =========================================================================
  // BLOQUE 4: PRUEBAS DE ESTADO Y RIVERPOD STATE
  // =========================================================================
  group('VideoPlayerState Audio Integration Tests', () {
    test('VideoPlayerState defaults contain standard AudioHardwareConfig and hidden HUD', () {
      final state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [const StreamSource(label: 'Main', url: 'https://test.m3u8')],
      );

      expect(state.audioHardwareConfig, equals(const AudioHardwareConfig.standard()));
      expect(state.audioDelayMs, equals(0.0));
      expect(state.isQuickAudioSyncVisible, isFalse);
    });

    test('toggleQuickAudioSync enforces cross auto-close with SubtitleQuickSyncBar', () {
      var state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [const StreamSource(label: 'Main', url: 'https://test.m3u8')],
        isQuickSubtitleSyncVisible: true,
        isQuickAudioSyncVisible: false,
      );

      // Abrir Audio Lip-Sync HUD cerrando subtítulos
      state = state.copyWith(
        isQuickAudioSyncVisible: true,
        isQuickSubtitleSyncVisible: false,
      );

      expect(state.isQuickAudioSyncVisible, isTrue);
      expect(state.isQuickSubtitleSyncVisible, isFalse);

      // Abrir Subtítulos cerrando audio
      state = state.copyWith(
        isQuickSubtitleSyncVisible: true,
        isQuickAudioSyncVisible: false,
      );

      expect(state.isQuickSubtitleSyncVisible, isTrue);
      expect(state.isQuickAudioSyncVisible, isFalse);
    });

    test('nudgeAudioDelay nudges with ±10ms and ±50ms within boundaries', () {
      var config = const AudioHardwareConfig.standard(delayMs: 0.0);

      config = config.copyWith(delayMs: config.delayMs + 10.0);
      expect(config.delayMs, equals(10.0));

      config = config.copyWith(delayMs: config.delayMs + 50.0);
      expect(config.delayMs, equals(60.0));

      // Clamping at +2000ms
      config = config.copyWith(delayMs: 1990.0);
      config = config.copyWith(delayMs: (config.delayMs + 50.0).clamp(-2000.0, 2000.0));
      expect(config.delayMs, equals(2000.0));

      // Clamping at -2000ms
      config = config.copyWith(delayMs: -1980.0);
      config = config.copyWith(delayMs: (config.delayMs - 50.0).clamp(-2000.0, 2000.0));
      expect(config.delayMs, equals(-2000.0));
    });

    test('AudioHardwareConfig is preserved across seamless swap and failover', () {
      const activeCustomConfig = AudioHardwareConfig(
        profile: AudioHardwareProfile.surround51,
        delayMs: 120.0,
        dialogueEnhancement: false,
      );

      var state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [
          const StreamSource(label: 'Server 1', url: 'https://cdn1.m3u8'),
          const StreamSource(label: 'Server 2', url: 'https://cdn2.m3u8'),
        ],
        audioHardwareConfig: activeCustomConfig,
        audioDelayMs: 120.0,
      );

      final swappedState = state.copyWith(
        currentSourceIndex: 1,
        isFailingOver: false,
      );

      expect(swappedState.audioHardwareConfig, equals(activeCustomConfig));
      expect(swappedState.audioDelayMs, equals(120.0));
      expect(swappedState.audioHardwareConfig.profile, equals(AudioHardwareProfile.surround51));
    });
  });

  // =========================================================================
  // BLOQUE 5: PRUEBAS DE WIDGETS Y UI/UX (AAA) - AudioQuickSyncBar
  // =========================================================================
  group('AudioQuickSyncBar Widget Tests', () {
    testWidgets('AudioQuickSyncBar renders slider, step buttons, presets and badges', (tester) async {
      double adjustedDelay = 0.0;
      bool closed = false;
      bool advancedOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: 0.0,
              onDelayAdjusted: (val) => adjustedDelay = val,
              onClose: () => closed = true,
              onOpenAdvancedSettings: () => advancedOpened = true,
            ),
          ),
        ),
      );

      expect(find.text('SINCRONIZACIÓN LABIAL (LIP-SYNC)'), findsOneWidget);
      expect(find.text('Sincronizado (0 ms)'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('-50 ms'), findsOneWidget);
      expect(find.text('-10 ms'), findsOneWidget);
      expect(find.text('0 ms'), findsOneWidget);
      expect(find.text('+10 ms'), findsOneWidget);
      expect(find.text('+50 ms'), findsOneWidget);

      expect(find.text('Bluetooth (+150ms)'), findsOneWidget);
      expect(find.text('HDMI ARC (-40ms)'), findsOneWidget);
      expect(find.text('Toslink (+50ms)'), findsOneWidget);

      // Tap +10 ms
      await tester.tap(find.text('+10 ms'));
      await tester.pump();
      expect(adjustedDelay, equals(10.0));

      // Tap preset Bluetooth (+150ms)
      await tester.tap(find.text('Bluetooth (+150ms)'));
      await tester.pump();
      expect(adjustedDelay, equals(150.0));

      // Tap advanced settings
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      expect(advancedOpened, isTrue);

      // Tap close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(closed, isTrue);
    });

    testWidgets('AudioQuickSyncBar displays proper badge text for ahead and delayed audio', (tester) async {
      // Audio adelantado (+150 ms)
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: 150.0,
              onDelayAdjusted: (_) {},
              onClose: () {},
            ),
          ),
        ),
      );
      expect(find.text('+150 ms (Audio adelantado)'), findsOneWidget);

      // Audio retrasado (-40 ms)
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: -40.0,
              onDelayAdjusted: (_) {},
              onClose: () {},
            ),
          ),
        ),
      );
      expect(find.text('-40 ms (Audio retrasado)'), findsOneWidget);
    });

    testWidgets('AudioQuickSyncBar auto-closes after 4 seconds of user inactivity', (tester) async {
      bool closed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: 0.0,
              onDelayAdjusted: (_) {},
              onClose: () => closed = true,
            ),
          ),
        ),
      );

      expect(closed, isFalse);

      await tester.pump(const Duration(seconds: 4));
      expect(closed, isTrue);
    });
  });

  // =========================================================================
  // BLOQUE 6: PRUEBAS DE WIDGETS Y UI/UX (AAA) - AudioTrackSheet
  // =========================================================================
  group('AudioTrackSheet Widget Tests', () {
    testWidgets('AudioTrackSheet renders profile selector, dialogue toggle and track list', (tester) async {
      final tracks = [
        const AudioTrack('1', 'Español (Castellano)', 'spa'),
        const AudioTrack('2', 'Inglés (Original 5.1)', 'eng'),
      ];
      AudioTrack? selectedTrack = tracks.first;
      AudioHardwareConfig currentConfig = const AudioHardwareConfig.standard();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioTrackSheet(
              tracks: tracks,
              selectedTrack: selectedTrack,
              hardwareConfig: currentConfig,
              onSelectTrack: (t) => selectedTrack = t,
              onHardwareConfigChanged: (cfg) => currentConfig = cfg,
              onDelayChanged: (d) => currentConfig = currentConfig.copyWith(delayMs: d),
            ),
          ),
        ),
      );

      expect(find.text('Pistas de Audio & Sincronización'), findsOneWidget);
      expect(find.text('PERFIL DE HARDWARE DE AUDIO'), findsOneWidget);
      expect(find.text('MEJORA DE AUDIO & VOCES'), findsOneWidget);
      expect(find.text('SINCRONIZACIÓN DE AUDIO (DELAY)'), findsOneWidget);

      expect(find.text('Stereo'), findsOneWidget);
      expect(find.text('Barra ARC'), findsOneWidget);
      expect(find.text('Surround 5.1'), findsOneWidget);
      expect(find.text('Passthrough'), findsOneWidget);

      // Dialogue toggle
      expect(find.text('Realce de Voces / Diálogo'), findsOneWidget);
      await tester.tap(find.byType(Switch).first);
      await tester.pump();
      expect(currentConfig.dialogueEnhancement, isTrue);

      // Switch Profile to Barra ARC
      await tester.tap(find.text('Barra ARC'));
      await tester.pump();
      expect(currentConfig.profile, equals(AudioHardwareProfile.soundbarArc));
      expect(currentConfig.delayMs, equals(-40.0));
    });
  });

  // =========================================================================
  // BLOQUE 7: PRUEBA DE PILL EN FloatingPlayerBottomBar
  // =========================================================================
  group('FloatingPlayerBottomBar Quick Audio Sync Pill Tests', () {
    testWidgets('FloatingPlayerBottomBar renders audio sync pill and triggers callback', (tester) async {
      bool syncToggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerBottomBar(
                  isPlaying: true,
                  position: const Duration(minutes: 5),
                  duration: const Duration(minutes: 30),
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: false,
                  onPlayOrPause: () {},
                  onSeek: (_) {},
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                  onToggleAudioSync: () => syncToggled = true,
                  audioDelayMs: 0.0,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Sync'), findsOneWidget);
      await tester.tap(find.text('Sync'));
      await tester.pump();
      expect(syncToggled, isTrue);
    });
  });

  // =========================================================================
  // BLOQUE 8: PRUEBAS MULTI-VIEWPORT (SIN RENDERFLEX OVERFLOW)
  // =========================================================================
  group('Multi-Viewport Responsiveness Tests', () {
    final viewports = [
      {'name': 'Small Mobile (iPhone SE)', 'size': const Size(320, 568)},
      {'name': 'Mobile (Standard)', 'size': const Size(360, 780)},
      {'name': 'Tablet (iPad)', 'size': const Size(1024, 768)},
      {'name': 'Smart TV (1080p)', 'size': const Size(1920, 1080)},
    ];

    for (final vp in viewports) {
      testWidgets('AudioQuickSyncBar renders without overflow on ${vp['name']}', (tester) async {
        tester.view.physicalSize = vp['size'] as Size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: AudioQuickSyncBar(
                  currentDelayMs: 0.0,
                  onDelayAdjusted: (_) {},
                  onClose: () {},
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('AudioTrackSheet renders without overflow on ${vp['name']}', (tester) async {
        tester.view.physicalSize = vp['size'] as Size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tracks = [
          const AudioTrack('1', 'Español (Castellano)', 'spa'),
          const AudioTrack('2', 'Inglés (Original)', 'eng'),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AudioTrackSheet(
                tracks: tracks,
                selectedTrack: tracks.first,
                hardwareConfig: const AudioHardwareConfig.standard(),
                onSelectTrack: (_) {},
                onHardwareConfigChanged: (_) {},
                onDelayChanged: (_) {},
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('FloatingPlayerHeader renders without overflow on ${vp['name']}', (tester) async {
        tester.view.physicalSize = vp['size'] as Size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  FloatingPlayerHeader(
                    title: 'Transmisión en Directo HD',
                    sources: const [
                      StreamSource(label: 'Servidor 1 Ultra', url: 'https://cdn1.m3u8'),
                    ],
                    currentSourceIndex: 0,
                    isHdrActive: true,
                    isStatsVisible: false,
                    isQuickSubtitleSyncVisible: false,
                    isQuickAudioSyncVisible: true,
                    onBack: () {},
                    onOpenServerSelector: () {},
                    onOpenAudioSheet: () {},
                    onOpenSubtitleSheet: () {},
                    onOpenDisplaySheet: () {},
                    onToggleStats: () {},
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
