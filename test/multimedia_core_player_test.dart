import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/ai_upscaling_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/ai_upscaling_mode.dart';
import 'package:iptv_stream_app/features/player/domain/entities/gpu_decoder_profile.dart';
import 'package:iptv_stream_app/features/player/domain/entities/hardware_acceleration_mode.dart';
import 'package:iptv_stream_app/features/player/domain/entities/hdr_format.dart';
import 'package:iptv_stream_app/features/player/domain/entities/player_buffer_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_style_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_playback_stats.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/audio_track_sheet.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/display_settings_sheet.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_bottom_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/video_engine_stats_overlay.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/video_gesture_detector_overlay.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  group('Prompt 70 & 71: Multimedia Core & Hardware GPU Acceleration Tests', () {
    test('HardwareAccelerationMode maps modes to libmpv properties and direct rendering flags', () {
      expect(HardwareAccelerationMode.auto.mpvValue, 'auto-safe');
      expect(HardwareAccelerationMode.forcedGpu.mpvValue, 'auto');
      expect(HardwareAccelerationMode.safe.mpvValue, 'auto-copy');
      expect(HardwareAccelerationMode.software.mpvValue, 'no');
    });

    test('HdrFormat identifies static and dynamic HDR profiles including Dolby Vision P7/P8 and HDR10+', () {
      expect(HdrFormat.sdr.isHdr, isFalse);
      expect(HdrFormat.hdr10.isHdr, isTrue);
      expect(HdrFormat.hdr10Plus.isHdr, isTrue);
      expect(HdrFormat.dolbyVisionProfile7.isHdr, isTrue);
      expect(HdrFormat.dolbyVisionProfile8.isHdr, isTrue);
      expect(HdrFormat.hlg.isHdr, isTrue);
    });

    test('GpuDecoderProfile parses native hardware decoders and software fallbacks', () {
      expect(
        GpuDecoderProfile.parse('videotoolbox', 'hevc'),
        GpuDecoderProfile.videoToolbox,
      );
      expect(
        GpuDecoderProfile.parse('mediacodec', 'hevc'),
        GpuDecoderProfile.mediaCodec,
      );
      expect(
        GpuDecoderProfile.parse('d3d11va', 'av1'),
        GpuDecoderProfile.d3d11va,
      );
      expect(
        GpuDecoderProfile.parse('nvdec', 'hevc'),
        GpuDecoderProfile.nvdec,
      );
      expect(
        GpuDecoderProfile.parse('vaapi', 'h264'),
        GpuDecoderProfile.vaapi,
      );
      expect(
        GpuDecoderProfile.parse('no', 'av01'),
        GpuDecoderProfile.softwareDav1d,
      );
      expect(
        GpuDecoderProfile.parse('no', 'h264'),
        GpuDecoderProfile.softwareFfmpeg,
      );
    });

    test('PlayerBufferConfig maps standard, 4k, and low-bandwidth profiles to libmpv properties', () {
      const standard = PlayerBufferConfig.standard();
      final standardProps = standard.toMpvProperties();
      expect(standardProps['demuxer-max-bytes'], (64 * 1024 * 1024).toString());
      expect(standardProps['demuxer-max-back-bytes'], (32 * 1024 * 1024).toString());
      expect(standardProps['cache'], 'yes');

      const ultra4k = PlayerBufferConfig.ultraHd4k();
      final ultraProps = ultra4k.toMpvProperties();
      expect(ultraProps['demuxer-max-bytes'], (128 * 1024 * 1024).toString());
      expect(ultraProps['demuxer-readahead-secs'], '45');

      const lowBw = PlayerBufferConfig.lowBandwidth();
      final lowProps = lowBw.toMpvProperties();
      expect(lowProps['demuxer-max-bytes'], (32 * 1024 * 1024).toString());
      expect(lowProps['demuxer-readahead-secs'], '15');
    });

    test('SubtitleStyleConfig converts delay to seconds and Flutter colors to MPV hex', () {
      const config = SubtitleStyleConfig(
        fontSize: 48,
        textColor: Color(0xFFFFFFFF),
        borderColor: Color(0xFF000000),
        borderSize: 4.0,
        delayMs: 250.0,
        hasBackgroundBox: true,
      );

      expect(config.delayInSeconds, 0.25);
      expect(config.textColorHex, '#FFFFFF');
      expect(config.borderColorHex, '#000000');

      final props = config.toMpvProperties();
      expect(props['sub-ass'], 'yes');
      expect(props['sub-font-size'], '48');
      expect(props['sub-color'], '#FFFFFF');
      expect(props['sub-border-color'], '#000000');
      expect(props['sub-border-size'], '4.0');
      expect(props['sub-delay'], '0.250');
      expect(props['sub-back-color'], isNot('#00000000'));
    });

    test('VideoAspectRatio maps display modes correctly to UI and BoxFit', () {
      expect(VideoAspectRatio.contain.fit, BoxFit.contain);
      expect(VideoAspectRatio.cover.fit, BoxFit.cover);
      expect(VideoAspectRatio.fill16x9.fit, BoxFit.fill);
      expect(VideoAspectRatio.zoom21x9.fit, BoxFit.cover);
      expect(VideoAspectRatio.standard4x3.fit, BoxFit.contain);

      expect(VideoAspectRatio.contain.label, 'Ajustar (Original)');
      expect(VideoAspectRatio.cover.label, 'Llenar Pantalla');
      expect(VideoAspectRatio.fill16x9.label, 'Estirar 16:9');
    });

    test('VideoPlaybackStats holds accurate GPU and engine telemetry information', () {
      const stats = VideoPlaybackStats(
        fps: 60.0,
        droppedFrames: 0,
        videoCodec: 'HEVC',
        audioCodec: 'AAC',
        hwDecoder: 'videotoolbox',
        bufferDurationSecs: 24.5,
        bufferSizeMb: 45.2,
        resolution: '3840x2160',
        toneMappingAlgorithm: 'bt.2446a',
        isHdrActive: true,
        hwAccelerationMode: HardwareAccelerationMode.forcedGpu,
        activeDecoderProfile: GpuDecoderProfile.videoToolbox,
        detectedHdrFormat: HdrFormat.dolbyVisionProfile8,
        isGpuDecoding: true,
        isDirectRenderingActive: true,
        colorGamut: 'BT.2020',
        bitDepth: 10,
        thermalEfficiencyStatus: 'Óptimo (GPU dedicada)',
      );

      expect(stats.fps, 60.0);
      expect(stats.videoCodec, 'HEVC');
      expect(stats.hwAccelerationMode, HardwareAccelerationMode.forcedGpu);
      expect(stats.activeDecoderProfile, GpuDecoderProfile.videoToolbox);
      expect(stats.detectedHdrFormat, HdrFormat.dolbyVisionProfile8);
      expect(stats.isGpuDecoding, isTrue);
      expect(stats.isDirectRenderingActive, isTrue);
      expect(stats.bitDepth, 10);

      final updated = stats.copyWith(
        droppedFrames: 2,
        hwAccelerationMode: HardwareAccelerationMode.auto,
      );
      expect(updated.droppedFrames, 2);
      expect(updated.hwAccelerationMode, HardwareAccelerationMode.auto);
    });

    testWidgets('VideoEngineStatsOverlay renders real-time GPU telemetry HUD and closes on button tap',
        (WidgetTester tester) async {
      bool closed = false;
      const stats = VideoPlaybackStats(
        fps: 59.9,
        droppedFrames: 1,
        videoCodec: 'HEVC',
        audioCodec: 'AAC',
        hwDecoder: 'videotoolbox',
        bufferDurationSecs: 18.2,
        bufferSizeMb: 32.5,
        resolution: '3840x2160',
        toneMappingAlgorithm: 'Spline / BT.2446a',
        isHdrActive: true,
        hwAccelerationMode: HardwareAccelerationMode.forcedGpu,
        activeDecoderProfile: GpuDecoderProfile.videoToolbox,
        detectedHdrFormat: HdrFormat.dolbyVisionProfile8,
        isGpuDecoding: true,
        isDirectRenderingActive: true,
        colorGamut: 'BT.2020',
        bitDepth: 10,
        thermalEfficiencyStatus: 'Óptimo (GPU dedicada)',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoEngineStatsOverlay(
                    stats: stats,
                    onClose: () => closed = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Telemetría libmpv'), findsOneWidget);
      expect(find.text('GPU HW'), findsOneWidget);
      expect(find.text('59.9 fps'), findsOneWidget);
      expect(find.text('Apple VideoToolbox'), findsOneWidget);
      expect(find.text('HEVC (10-bit)'), findsOneWidget);
      expect(find.text('Activo (VRAM Zero-Copy)'), findsOneWidget);
      expect(find.text('Dolby Vision Perfil 8 (Single Track/RPU)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(closed, isTrue);
    });

    testWidgets('AudioTrackSheet allows switching tracks and adjusting audio sync delay',
        (WidgetTester tester) async {
      final tracks = [
        const AudioTrack('1', 'Español (Castellano)', 'spa'),
        const AudioTrack('2', 'Inglés (Original)', 'eng'),
      ];
      AudioTrack? selectedTrack = tracks.first;
      double currentDelay = 0.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AudioTrackSheet(
              tracks: tracks,
              selectedTrack: selectedTrack,
              currentDelayMs: currentDelay,
              onSelectTrack: (t) => selectedTrack = t,
              onDelayChanged: (d) => currentDelay = d,
            ),
          ),
        ),
      );

      expect(find.text('Pistas de Audio & Sincronización'), findsOneWidget);
      expect(find.text('Español (Castellano)'), findsOneWidget);
      expect(find.text('Inglés (Original)'), findsOneWidget);
      expect(find.text('Sincronizado (0 ms)'), findsOneWidget);

      await tester.tap(find.text('+50 ms'));
      await tester.pump();
      expect(currentDelay, 50.0);
    });

    testWidgets('SubtitleSettingsSheet displays ASS/SRT live preview, sliders and style controls',
        (WidgetTester tester) async {
      final tracks = [
        const SubtitleTrack('1', 'Español', 'spa'),
      ];
      SubtitleTrack? selectedTrack = tracks.first;
      double currentDelay = 0.0;
      SubtitleStyleConfig currentStyle = const SubtitleStyleConfig();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtitleSettingsSheet(
              tracks: tracks,
              selectedTrack: selectedTrack,
              currentDelayMs: currentDelay,
              subtitleStyle: currentStyle,
              onSelectTrack: (t) => selectedTrack = t,
              onDelayChanged: (d) => currentDelay = d,
              onStyleChanged: (s) => currentStyle = s,
            ),
          ),
        ),
      );

      expect(find.byType(SubtitleSettingsSheet), findsOneWidget);
      expect(find.text('VISTA PREVIA EN VIVO'), findsOneWidget);
      expect(find.text('Ejemplo de Subtítulo en Pantalla'), findsOneWidget);
      expect(find.text('Desactivar Subtítulos'), findsOneWidget);

      await tester.tap(find.text('Amarillo'));
      await tester.pump();
      expect(currentStyle.textColor, const Color(0xFFFFEB3B));
    });

    testWidgets('DisplaySettingsSheet renders GPU hardware acceleration, aspect ratio, speeds, and buffer profiles',
        (WidgetTester tester) async {
      VideoAspectRatio selectedRatio = VideoAspectRatio.contain;
      double selectedSpeed = 1.0;
      PlayerBufferConfig selectedBuffer = const PlayerBufferConfig.standard();
      bool isHdrEnabled = true;
      HardwareAccelerationMode selectedHwMode = HardwareAccelerationMode.auto;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DisplaySettingsSheet(
              currentAspectRatio: selectedRatio,
              currentSpeed: selectedSpeed,
              currentBufferConfig: selectedBuffer,
              isHdrToneMappingEnabled: isHdrEnabled,
              currentHwMode: selectedHwMode,
              activeDecoderProfile: GpuDecoderProfile.videoToolbox,
              currentAiUpscalingConfig: const AiUpscalingConfig.off(),
              onAspectRatioChanged: (r) => selectedRatio = r,
              onSpeedChanged: (s) => selectedSpeed = s,
              onBufferConfigChanged: (b) => selectedBuffer = b,
              onHdrToggle: (h) => isHdrEnabled = h,
              onHwModeChanged: (m) => selectedHwMode = m,
              onAiUpscalingChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Ajustes de Visualización & Motor GPU'), findsOneWidget);
      expect(find.text('ACELERACIÓN GPU & CÓDECS PESADOS'), findsOneWidget);
      expect(find.text('Automático (Recomendado)'), findsOneWidget);
      expect(find.text('GPU Forzado (Cero Copias)'), findsOneWidget);
      expect(find.text('Software (Solo CPU)'), findsOneWidget);

      // Select forced GPU mode
      await tester.tap(find.text('GPU Forzado (Cero Copias)'));
      await tester.pump();
      expect(selectedHwMode, HardwareAccelerationMode.forcedGpu);

      // Select aspect ratio
      expect(find.text('Ajustar (Original)'), findsOneWidget);
      expect(find.text('Llenar Pantalla'), findsOneWidget);
      expect(find.text('Estirar 16:9'), findsOneWidget);

      // Scroll to speed 1.5x and tap
      await tester.scrollUntilVisible(find.text('1.5x'), 100);
      await tester.tap(find.text('1.5x'));
      await tester.pump();
      expect(selectedSpeed, 1.5);
    });

    testWidgets('VideoGestureDetectorOverlay detects swipe for brightness and volume boost',
        (WidgetTester tester) async {
      double brightness = 0.5;
      double volume = 1.0;
      Duration seeked = Duration.zero;
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: VideoGestureDetectorOverlay(
                initialBrightness: brightness,
                initialVolume: volume,
                currentPosition: const Duration(seconds: 30),
                totalDuration: const Duration(seconds: 120),
                onBrightnessChanged: (b) => brightness = b,
                onVolumeChanged: (v) => volume = v,
                onSeek: (s) => seeked = s,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(VideoGestureDetectorOverlay));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tapped, isTrue);

      await tester.dragFrom(const Offset(600, 300), const Offset(0, -150));
      await tester.pump();
      expect(volume, greaterThan(1.0));

      await tester.tapAt(const Offset(600, 200));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(const Offset(600, 200));
      await tester.pump();
      expect(seeked, const Duration(seconds: 40));

      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('FloatingPlayerBottomBar adapts to compact portrait screens without RenderFlex overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 200,
              child: Stack(
                children: [
                  FloatingPlayerBottomBar(
                    isPlaying: true,
                    position: const Duration(minutes: 5, seconds: 20),
                    duration: const Duration(minutes: 45),
                    aspectRatio: VideoAspectRatio.contain,
                    hasAlternativeSources: true,
                    onPlayOrPause: () {},
                    onSeek: (_) {},
                    onToggleAspectRatio: () {},
                    onNextServer: () {},
                    onToggleOrientation: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      expect(find.byIcon(Icons.replay_10_rounded), findsOneWidget);
      expect(find.byIcon(Icons.forward_10_rounded), findsOneWidget);
      expect(find.text('05:20 / 45:00'), findsOneWidget);
    });

    test('AiUpscalingConfig maps presets and intensity to exact GPU libmpv properties', () {
      const offConfig = AiUpscalingConfig.off();
      expect(offConfig.enabled, isFalse);
      expect(offConfig.mode, AiUpscalingMode.off);
      expect(offConfig.intensity, 0.0);
      final offProps = offConfig.toMpvProperties();
      expect(offProps['scale'], 'bilinear');
      expect(offProps['cscale'], 'bilinear');
      expect(offProps['dscale'], 'bilinear');
      expect(offProps['correct-downscaling'], 'no');
      expect(offProps['linear-upscaling'], 'yes');
      expect(offProps['sigmoid-upscaling'], 'no');
      expect(offProps['sharpen'], '0.0');

      const balancedConfig = AiUpscalingConfig.balanced(0.65);
      expect(balancedConfig.enabled, isTrue);
      expect(balancedConfig.mode, AiUpscalingMode.balanced);
      expect(balancedConfig.intensity, 0.65);
      final balancedProps = balancedConfig.toMpvProperties();
      expect(balancedProps['scale'], 'spline36');
      expect(balancedProps['cscale'], 'spline36');
      expect(balancedProps['dscale'], 'mitchell');
      expect(balancedProps['sigmoid-upscaling'], 'yes');
      expect(balancedProps['correct-downscaling'], 'yes');

      const sharpConfig = AiUpscalingConfig.sharp(0.80);
      expect(sharpConfig.enabled, isTrue);
      expect(sharpConfig.mode, AiUpscalingMode.sharp);
      final sharpProps = sharpConfig.toMpvProperties();
      expect(sharpProps['scale'], 'ewa_lanczossharp');
      expect(sharpProps['cscale'], 'ewa_lanczos');

      const ultraConfig = AiUpscalingConfig.ultra(0.95);
      expect(ultraConfig.enabled, isTrue);
      expect(ultraConfig.mode, AiUpscalingMode.ultraAi);
      final ultraProps = ultraConfig.toMpvProperties();
      expect(ultraProps['scale'], 'ewa_lanczossharp');
      expect(ultraProps['sigmoid-upscaling'], 'yes');
      expect(double.parse(ultraProps['sharpen']!), greaterThan(1.0));
    });

    test('VideoPlaybackStats tracks real-time AI super-resolution state and metrics', () {
      const stats = VideoPlaybackStats(
        isAiUpscalingActive: true,
        aiUpscalingModeName: 'FSR Equilibrado',
        aiUpscalingIntensity: 0.65,
      );

      expect(stats.isAiUpscalingActive, isTrue);
      expect(stats.aiUpscalingModeName, 'FSR Equilibrado');
      expect(stats.aiUpscalingIntensity, 0.65);

      final updated = stats.copyWith(
        isAiUpscalingActive: false,
        aiUpscalingModeName: 'Desactivado',
        aiUpscalingIntensity: 0.0,
      );

      expect(updated.isAiUpscalingActive, isFalse);
      expect(updated.aiUpscalingModeName, 'Desactivado');
      expect(updated.aiUpscalingIntensity, 0.0);
    });

    testWidgets('DisplaySettingsSheet renders AI super-resolution toggle, mode chips, and intensity slider',
        (WidgetTester tester) async {
      AiUpscalingConfig upscalingConfig = const AiUpscalingConfig.off();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 1200,
              child: StatefulBuilder(
                builder: (context, setState) {
                  return DisplaySettingsSheet(
                    currentAspectRatio: VideoAspectRatio.contain,
                    currentSpeed: 1.0,
                    currentBufferConfig: const PlayerBufferConfig.standard(),
                    isHdrToneMappingEnabled: true,
                    currentHwMode: HardwareAccelerationMode.auto,
                    currentAiUpscalingConfig: upscalingConfig,
                    onAspectRatioChanged: (_) {},
                    onSpeedChanged: (_) {},
                    onBufferConfigChanged: (_) {},
                    onHdrToggle: (_) {},
                    onHwModeChanged: (_) {},
                    onAiUpscalingChanged: (cfg) {
                      setState(() {
                        upscalingConfig = cfg;
                      });
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('SUPER-RESOLUCIÓN & NITIDEZ IA'), findsOneWidget);
      expect(find.text('Reconstrucción FSR / EWA LanczosSharp con Sigmoid curve sin desincronizar audio.'), findsOneWidget);

      // Initially off, chips not visible
      expect(find.text('FSR CAS'), findsNothing);

      // Toggle switch to enable
      await tester.tap(find.byType(Switch).first);
      await tester.pump();
      expect(upscalingConfig.enabled, isTrue);

      // Now chips and slider are rendered
      expect(find.text('FSR CAS'), findsOneWidget);
      expect(find.text('EWA Lanczos'), findsOneWidget);
      expect(find.text('Ultra IA'), findsOneWidget);
      expect(find.text('Intensidad de Realce:'), findsOneWidget);

      // Tap on EWA Lanczos chip
      await tester.tap(find.text('EWA Lanczos'));
      await tester.pump();
      expect(upscalingConfig.mode, AiUpscalingMode.sharp);
    });

    testWidgets('VideoEngineStatsOverlay displays AI FSR badge and super-resolution metrics',
        (WidgetTester tester) async {
      const stats = VideoPlaybackStats(
        fps: 60.0,
        resolution: '1280x720',
        activeDecoderProfile: GpuDecoderProfile.videoToolbox,
        isAiUpscalingActive: true,
        aiUpscalingModeName: 'EWA Lanczos (Nitidez)',
        aiUpscalingIntensity: 0.80,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoEngineStatsOverlay(
                    stats: stats,
                    onClose: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('AI FSR'), findsOneWidget);
      expect(find.text('Reescalado IA'), findsOneWidget);
      expect(find.text('EWA Lanczos (Nitidez) (80%)'), findsOneWidget);
    });
  });
}
