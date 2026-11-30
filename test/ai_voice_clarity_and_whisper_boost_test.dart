import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/ai_voice_clarity_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/audio_hardware_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/audio_hardware_profile.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/domain/entities/voice_enhancement_mode.dart';
import 'package:iptv_stream_app/features/player/presentation/extensions/voice_enhancement_mode_ui_extensions.dart';
import 'package:iptv_stream_app/features/player/domain/services/audio_engine_service.dart';
import 'package:iptv_stream_app/features/player/domain/services/audio_filter_graph_builder.dart';
import 'package:iptv_stream_app/features/player/domain/services/i_native_video_engine_service.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_state.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/audio_quick_sync_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/audio_track_sheet.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_bottom_bar.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayer extends Mock implements Player {}
class MockVideoController extends Mock implements VideoController {}

/// Test double para validar la orquestación nativa libmpv de Voice Clarity y Whisper Boost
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
  // BLOQUE 1: PRUEBAS UNITARIAS DE DOMINIO - VoiceEnhancementMode
  // =========================================================================
  group('VoiceEnhancementMode Domain Tests', () {
    test('VoiceEnhancementMode enum contains all 4 enhancement modes', () {
      expect(VoiceEnhancementMode.values.length, equals(4));
      expect(
        VoiceEnhancementMode.values,
        containsAll([
          VoiceEnhancementMode.off,
          VoiceEnhancementMode.naturalVocal,
          VoiceEnhancementMode.whisperBoost,
          VoiceEnhancementMode.aggressiveIsolation,
        ]),
      );
    });

    test('VoiceEnhancementMode provides localized labels, descriptions and icons', () {
      for (final mode in VoiceEnhancementMode.values) {
        expect(mode.label, isNotEmpty);
        expect(mode.description, isNotEmpty);
        expect(mode.icon, isNotNull);
      }

      expect(VoiceEnhancementMode.off.label, contains('Desactivado'));
      expect(VoiceEnhancementMode.naturalVocal.label, contains('Vocal Natural'));
      expect(VoiceEnhancementMode.whisperBoost.label, contains('Whisper Boost'));
      expect(VoiceEnhancementMode.aggressiveIsolation.label, contains('Aislamiento Agresivo'));
    });
  });

  // =========================================================================
  // BLOQUE 2: PRUEBAS UNITARIAS DE DOMINIO - AiVoiceClarityConfig
  // =========================================================================
  group('AiVoiceClarityConfig Domain Tests', () {
    test('Default constructor and presets initialize properties accurately', () {
      const defaultConfig = AiVoiceClarityConfig();
      expect(defaultConfig.enabled, isFalse);
      expect(defaultConfig.mode, equals(VoiceEnhancementMode.off));
      expect(defaultConfig.intensity, equals(0.0));
      expect(defaultConfig.whisperGainDb, equals(0.0));
      expect(defaultConfig.voiceBandBoost, isFalse);
      expect(defaultConfig.noiseSuppressionLevel, equals(0.0));
      expect(defaultConfig.dialogueNormalized, isFalse);

      const offPreset = AiVoiceClarityConfig.off();
      expect(offPreset.enabled, isFalse);
      expect(offPreset.mode, equals(VoiceEnhancementMode.off));

      const naturalPreset = AiVoiceClarityConfig.natural();
      expect(naturalPreset.enabled, isTrue);
      expect(naturalPreset.mode, equals(VoiceEnhancementMode.naturalVocal));
      expect(naturalPreset.intensity, equals(0.5));
      expect(naturalPreset.whisperGainDb, equals(3.0));
      expect(naturalPreset.voiceBandBoost, isTrue);
      expect(naturalPreset.noiseSuppressionLevel, equals(0.3));
      expect(naturalPreset.dialogueNormalized, isTrue);

      const whisperPreset = AiVoiceClarityConfig.whisperBoost();
      expect(whisperPreset.enabled, isTrue);
      expect(whisperPreset.mode, equals(VoiceEnhancementMode.whisperBoost));
      expect(whisperPreset.intensity, equals(0.85));
      expect(whisperPreset.whisperGainDb, equals(9.0));
      expect(whisperPreset.voiceBandBoost, isTrue);
      expect(whisperPreset.noiseSuppressionLevel, equals(0.5));
      expect(whisperPreset.dialogueNormalized, isTrue);

      const aggressivePreset = AiVoiceClarityConfig.aggressive();
      expect(aggressivePreset.enabled, isTrue);
      expect(aggressivePreset.mode, equals(VoiceEnhancementMode.aggressiveIsolation));
      expect(aggressivePreset.intensity, equals(1.0));
      expect(aggressivePreset.whisperGainDb, equals(12.0));
      expect(aggressivePreset.voiceBandBoost, isTrue);
      expect(aggressivePreset.noiseSuppressionLevel, equals(0.8));
      expect(aggressivePreset.dialogueNormalized, isTrue);
    });

    test('AiVoiceClarityConfig clamps intensity, whisper gain, and noise suppression', () {
      const clampedHigh = AiVoiceClarityConfig(
        enabled: true,
        mode: VoiceEnhancementMode.whisperBoost,
        intensity: 2.5,
        whisperGainDb: 35.0,
        noiseSuppressionLevel: 1.5,
      );
      expect(clampedHigh.intensity, equals(1.0));
      expect(clampedHigh.whisperGainDb, equals(24.0));
      expect(clampedHigh.noiseSuppressionLevel, equals(1.0));

      const clampedLow = AiVoiceClarityConfig(
        enabled: true,
        mode: VoiceEnhancementMode.naturalVocal,
        intensity: -0.4,
        whisperGainDb: -10.0,
        noiseSuppressionLevel: -0.8,
      );
      expect(clampedLow.intensity, equals(0.0));
      expect(clampedLow.whisperGainDb, equals(0.0));
      expect(clampedLow.noiseSuppressionLevel, equals(0.0));
    });

    test('AiVoiceClarityConfig immutability, equality, and copyWith', () {
      const original = AiVoiceClarityConfig.natural();
      final updated = original.copyWith(
        mode: VoiceEnhancementMode.whisperBoost,
        whisperGainDb: 10.0,
      );

      expect(original.mode, equals(VoiceEnhancementMode.naturalVocal));
      expect(original.whisperGainDb, equals(3.0));
      expect(updated.mode, equals(VoiceEnhancementMode.whisperBoost));
      expect(updated.whisperGainDb, equals(10.0));
      expect(updated.enabled, equals(original.enabled));

      final identicalCopy = original.copyWith();
      expect(identicalCopy, equals(original));
      expect(identicalCopy.hashCode, equals(original.hashCode));
      expect(original.toString(), contains('AiVoiceClarityConfig'));
    });
  });

  // =========================================================================
  // BLOQUE 3: PRUEBAS DE SERVICIO - AudioFilterGraphBuilder
  // =========================================================================
  group('AudioFilterGraphBuilder Service Tests', () {
    const builder = AudioFilterGraphBuilder();

    test('buildLavfiFilterString returns empty string when disabled or off', () {
      expect(builder.buildLavfiFilterString(const AiVoiceClarityConfig.off()), equals(''));
      expect(
        builder.buildLavfiFilterString(
          const AiVoiceClarityConfig(enabled: false, mode: VoiceEnhancementMode.whisperBoost),
        ),
        equals(''),
      );
    });

    test('Natural Vocal filter graph includes speechnorm, equalizer, and alimiter', () {
      const config = AiVoiceClarityConfig.natural();
      final filterString = builder.buildLavfiFilterString(config);

      expect(filterString, startsWith('lavfi=['));
      expect(filterString, endsWith(']'));
      expect(filterString, contains('speechnorm'));
      expect(filterString, contains('equalizer'));
      expect(filterString, contains('highpass'));
      expect(filterString, contains('alimiter'));
      expect(filterString, contains('afftdn'));
    });

    test('Whisper Boost filter graph applies elevated whisper gain and speech expansion', () {
      const config = AiVoiceClarityConfig.whisperBoost();
      final filterString = builder.buildLavfiFilterString(config);

      expect(filterString, contains('speechnorm'));
      expect(filterString, contains('equalizer'));
      expect(filterString, contains('volume='));
      expect(filterString, contains('alimiter=limit=0.95'));
      expect(filterString, contains('afftdn'));
    });

    test('Aggressive Isolation filter graph applies highpass, lowpass and deep FFT denoiser', () {
      const config = AiVoiceClarityConfig.aggressive();
      final filterString = builder.buildLavfiFilterString(config);

      expect(filterString, contains('highpass=f=90'));
      expect(filterString, contains('lowpass=f=11000'));
      expect(filterString, contains('afftdn=nf=-25'));
      expect(filterString, contains('speechnorm'));
      expect(filterString, contains('alimiter'));
    });

    test('Intensity scaling adjusts filter parameters proportionately', () {
      const lowIntensity = AiVoiceClarityConfig(
        enabled: true,
        mode: VoiceEnhancementMode.naturalVocal,
        intensity: 0.2,
        whisperGainDb: 2.0,
        voiceBandBoost: true,
        noiseSuppressionLevel: 0.2,
        dialogueNormalized: true,
      );
      const highIntensity = AiVoiceClarityConfig(
        enabled: true,
        mode: VoiceEnhancementMode.naturalVocal,
        intensity: 0.9,
        whisperGainDb: 8.0,
        voiceBandBoost: true,
        noiseSuppressionLevel: 0.8,
        dialogueNormalized: true,
      );

      final lowFilter = builder.buildLavfiFilterString(lowIntensity);
      final highFilter = builder.buildLavfiFilterString(highIntensity);

      expect(lowFilter, isNot(equals(highFilter)));
      expect(lowFilter, contains('equalizer'));
      expect(highFilter, contains('equalizer'));
    });
  });

  // =========================================================================
  // BLOQUE 4: INTEGRACIÓN EN AudioHardwareConfig
  // =========================================================================
  group('AudioHardwareConfig Voice Clarity Integration Tests', () {
    test('AudioHardwareConfig holds voiceClarity defaulting to off', () {
      const config = AudioHardwareConfig.standard();
      expect(config.voiceClarity, equals(const AiVoiceClarityConfig.off()));
    });

    test('AudioHardwareConfig copyWith and equality include voiceClarity', () {
      const original = AudioHardwareConfig.standard();
      final withVoiceClarity = original.copyWith(
        voiceClarity: const AiVoiceClarityConfig.whisperBoost(),
      );

      expect(withVoiceClarity.voiceClarity.enabled, isTrue);
      expect(withVoiceClarity.voiceClarity.mode, equals(VoiceEnhancementMode.whisperBoost));
      expect(original.voiceClarity.enabled, isFalse);
      expect(withVoiceClarity, isNot(equals(original)));

      final identicalCopy = withVoiceClarity.copyWith();
      expect(identicalCopy, equals(withVoiceClarity));
      expect(identicalCopy.hashCode, equals(withVoiceClarity.hashCode));
    });

    test('toMpvProperties injects voice clarity lavfi graph into af for stereo and soundbar', () {
      const config = AudioHardwareConfig(
        profile: AudioHardwareProfile.stereo,
        voiceClarity: AiVoiceClarityConfig.whisperBoost(),
      );
      final props = config.toMpvProperties();

      expect(props['af'], contains('lavfi=['));
      expect(props['af'], contains('speechnorm'));
      expect(props['af'], contains('alimiter'));
    });

    test('toMpvProperties chains dialogue DRC and voice clarity filters cleanly when both active', () {
      const config = AudioHardwareConfig(
        profile: AudioHardwareProfile.soundbarArc,
        dialogueEnhancement: true,
        voiceClarity: AiVoiceClarityConfig.natural(),
      );
      final props = config.toMpvProperties();

      expect(props['af'], contains('acompressor'));
      expect(props['af'], contains('speechnorm'));
      expect(props['af'], contains('alimiter'));
    });

    test('toMpvProperties maintains af as empty string for Bitstream Passthrough', () {
      const config = AudioHardwareConfig(
        profile: AudioHardwareProfile.passthroughBitstream,
        dialogueEnhancement: true,
        voiceClarity: AiVoiceClarityConfig.whisperBoost(),
      );
      final props = config.toMpvProperties();

      expect(props['af'], equals(''));
      expect(props['audio-spdif'], equals('ac3,eac3,dts-hd,truehd'));
    });
  });

  // =========================================================================
  // BLOQUE 5: PRUEBAS DE SERVICIO - AudioEngineService
  // =========================================================================
  group('AudioEngineService Tests', () {
    test('AudioEngineService applies voice clarity filter graph to native engine', () async {
      final fakeEngine = FakeNativeVideoEngineService();
      final audioEngine = AudioEngineService(
        engineService: fakeEngine,
        filterGraphBuilder: const AudioFilterGraphBuilder(),
      );
      final mockPlayer = MockPlayer();

      await audioEngine.applyVoiceClarity(
        mockPlayer,
        const AiVoiceClarityConfig.whisperBoost(),
      );

      expect(fakeEngine.recordedProperties['af'], contains('lavfi=['));
      expect(fakeEngine.recordedProperties['af'], contains('speechnorm'));
      expect(fakeEngine.recordedProperties['af'], contains('alimiter'));
    });

    test('AudioEngineService clears af when voice clarity is disabled', () async {
      final fakeEngine = FakeNativeVideoEngineService();
      final audioEngine = AudioEngineService(
        engineService: fakeEngine,
        filterGraphBuilder: const AudioFilterGraphBuilder(),
      );
      final mockPlayer = MockPlayer();

      await audioEngine.applyVoiceClarity(
        mockPlayer,
        const AiVoiceClarityConfig.off(),
      );

      expect(fakeEngine.recordedProperties['af'], equals(''));
    });

    test('AudioEngineService clears af when Bitstream Passthrough is active', () async {
      final fakeEngine = FakeNativeVideoEngineService();
      final audioEngine = AudioEngineService(engineService: fakeEngine);
      final mockPlayer = MockPlayer();

      await audioEngine.applyVoiceClarity(
        mockPlayer,
        const AiVoiceClarityConfig.whisperBoost(),
        hardwareConfig: const AudioHardwareConfig(
          profile: AudioHardwareProfile.passthroughBitstream,
          passthrough: true,
        ),
      );

      expect(fakeEngine.recordedProperties['af'], equals(''));
    });
  });

  // =========================================================================
  // BLOQUE 6: PRUEBAS DE ESTADO Y RIVERPOD STATE
  // =========================================================================
  group('VideoPlayerState Voice Clarity Integration Tests', () {
    test('VideoPlayerState defaults contain off voiceClarityConfig', () {
      final state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [const StreamSource(label: 'Main', url: 'https://test.m3u8')],
      );

      expect(state.voiceClarityConfig, equals(const AiVoiceClarityConfig.off()));
      expect(state.voiceClarityConfig.enabled, isFalse);
    });

    test('VideoPlayerState copyWith preserves or updates voiceClarityConfig', () {
      final state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [const StreamSource(label: 'Main', url: 'https://test.m3u8')],
      );

      final updated = state.copyWith(
        voiceClarityConfig: const AiVoiceClarityConfig.whisperBoost(),
      );

      expect(updated.voiceClarityConfig.enabled, isTrue);
      expect(updated.voiceClarityConfig.mode, equals(VoiceEnhancementMode.whisperBoost));
      expect(state.voiceClarityConfig.enabled, isFalse);
    });

    test('VoiceClarityConfig is preserved across seamless stream swap and failover', () {
      const activeVoiceConfig = AiVoiceClarityConfig.whisperBoost();
      var state = VideoPlayerState(
        player: MockPlayer(),
        controller: MockVideoController(),
        sources: [
          const StreamSource(label: 'Server 1', url: 'https://cdn1.m3u8'),
          const StreamSource(label: 'Server 2', url: 'https://cdn2.m3u8'),
        ],
        voiceClarityConfig: activeVoiceConfig,
      );

      final swappedState = state.copyWith(
        currentSourceIndex: 1,
        isFailingOver: false,
      );

      expect(swappedState.voiceClarityConfig, equals(activeVoiceConfig));
      expect(swappedState.voiceClarityConfig.mode, equals(VoiceEnhancementMode.whisperBoost));
    });
  });

  // =========================================================================
  // BLOQUE 7: PRUEBAS DE WIDGETS (AAA) - AudioTrackSheet Voice Clarity
  // =========================================================================
  group('AudioTrackSheet Voice Clarity Widget Tests', () {
    testWidgets('AudioTrackSheet renders voice clarity section, mode chips, and intensity slider', (tester) async {
      final tracks = [
        const AudioTrack('1', 'Español (Castellano)', 'spa'),
        const AudioTrack('2', 'Inglés (Original 5.1)', 'eng'),
      ];
      AiVoiceClarityConfig currentVoiceConfig = const AiVoiceClarityConfig.natural();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioTrackSheet(
              tracks: tracks,
              selectedTrack: tracks.first,
              hardwareConfig: const AudioHardwareConfig.standard(),
              voiceClarityConfig: currentVoiceConfig,
              onSelectTrack: (_) {},
              onDelayChanged: (_) {},
              onVoiceClarityChanged: (cfg) => currentVoiceConfig = cfg,
            ),
          ),
        ),
      );

      expect(find.text('CLARIDAD DE VOZ & WHISPER BOOST (IA)'), findsOneWidget);
      expect(find.text('Desactivado'), findsOneWidget);
      expect(find.text('Vocal Natural'), findsOneWidget);
      expect(find.text('Whisper Boost'), findsOneWidget);
      expect(find.text('Aislamiento Agresivo'), findsOneWidget);
      expect(find.text('Intensidad de Realce'), findsOneWidget);
      expect(find.byType(Slider), findsWidgets);

      // Tap on Whisper Boost mode chip
      await tester.tap(find.text('Whisper Boost'));
      await tester.pump();
      expect(currentVoiceConfig.mode, equals(VoiceEnhancementMode.whisperBoost));
      expect(currentVoiceConfig.enabled, isTrue);

      // Tap on Desactivado
      await tester.tap(find.text('Desactivado'));
      await tester.pump();
      expect(currentVoiceConfig.enabled, isFalse);
    });
  });

  // =========================================================================
  // BLOQUE 8: PRUEBAS DE WIDGETS (AAA) - AudioQuickSyncBar 1-Tap Whisper Boost
  // =========================================================================
  group('AudioQuickSyncBar 1-Tap Whisper Boost HUD Tests', () {
    testWidgets('AudioQuickSyncBar renders 1-tap Whisper Boost toggle button and triggers callback', (tester) async {
      bool whisperToggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: 0.0,
              onDelayAdjusted: (_) {},
              onClose: () {},
              isWhisperBoostEnabled: false,
              onToggleWhisperBoost: () => whisperToggled = true,
            ),
          ),
        ),
      );

      expect(find.text('Whisper Boost'), findsOneWidget);
      expect(find.byIcon(Icons.record_voice_over_rounded), findsOneWidget);

      await tester.tap(find.text('Whisper Boost'));
      await tester.pump();
      expect(whisperToggled, isTrue);
    });

    testWidgets('AudioQuickSyncBar shows active visual indicator when Whisper Boost is enabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioQuickSyncBar(
              currentDelayMs: 0.0,
              onDelayAdjusted: (_) {},
              onClose: () {},
              isWhisperBoostEnabled: true,
              onToggleWhisperBoost: () {},
            ),
          ),
        ),
      );

      expect(find.text('Whisper Boost (ON)'), findsOneWidget);
    });
  });

  // =========================================================================
  // BLOQUE 9: PRUEBAS DE WIDGETS (AAA) - FloatingPlayerBottomBar Voice Action Pill
  // =========================================================================
  group('FloatingPlayerBottomBar Voice Clarity Action Pill Tests', () {
    testWidgets('FloatingPlayerBottomBar renders Voice Clarity pill and triggers callback', (tester) async {
      bool clarityToggled = false;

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
                  onToggleAudioSync: () {},
                  audioDelayMs: 0.0,
                  isVoiceClarityActive: false,
                  onToggleVoiceClarity: () => clarityToggled = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Voz'), findsOneWidget);
      await tester.tap(find.text('Voz'));
      await tester.pump();
      expect(clarityToggled, isTrue);
    });

    testWidgets('FloatingPlayerBottomBar displays active highlight when Voice Clarity is active', (tester) async {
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
                  onToggleAudioSync: () {},
                  audioDelayMs: 0.0,
                  isVoiceClarityActive: true,
                  onToggleVoiceClarity: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Voz IA'), findsOneWidget);
    });
  });

  // =========================================================================
  // BLOQUE 10: PRUEBAS MULTI-VIEWPORT (SIN RENDERFLEX OVERFLOW)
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
        final size = vp['size'] as Size;
        await tester.binding.setSurfaceSize(size);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.binding.setSurfaceSize(null));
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
                  isWhisperBoostEnabled: true,
                  onToggleWhisperBoost: () {},
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('AudioTrackSheet renders without overflow on ${vp['name']}', (tester) async {
        final size = vp['size'] as Size;
        await tester.binding.setSurfaceSize(size);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.binding.setSurfaceSize(null));
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tracks = [
          const AudioTrack('1', 'Español (Castellano)', 'spa'),
          const AudioTrack('2', 'Inglés (Original 5.1)', 'eng'),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AudioTrackSheet(
                tracks: tracks,
                selectedTrack: tracks.first,
                hardwareConfig: const AudioHardwareConfig.standard(),
                voiceClarityConfig: const AiVoiceClarityConfig.whisperBoost(),
                onSelectTrack: (_) {},
                onHardwareConfigChanged: (_) {},
                onDelayChanged: (_) {},
                onVoiceClarityChanged: (_) {},
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('FloatingPlayerBottomBar renders without overflow on ${vp['name']}', (tester) async {
        final size = vp['size'] as Size;
        await tester.binding.setSurfaceSize(size);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.binding.setSurfaceSize(null));
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  FloatingPlayerBottomBar(
                    isPlaying: true,
                    position: const Duration(minutes: 10),
                    duration: const Duration(hours: 1),
                    aspectRatio: VideoAspectRatio.contain,
                    hasAlternativeSources: true,
                    onPlayOrPause: () {},
                    onSeek: (_) {},
                    onToggleAspectRatio: () {},
                    onToggleOrientation: () {},
                    onToggleAudioSync: () {},
                    audioDelayMs: 0.0,
                    isVoiceClarityActive: true,
                    onToggleVoiceClarity: () {},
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
