import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/ai_upscaling_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/ai_upscaling_mode.dart';
import 'package:iptv_stream_app/features/player/domain/entities/hardware_acceleration_mode.dart';
import 'package:iptv_stream_app/features/player/domain/entities/player_buffer_config.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/display_settings_sheet.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/vod_display_filter_helper.dart';

void main() {
  group('Prompt 4 - VideoAspectRatio Enum & Entities Tests', () {
    test('contains all 5 expected aspect ratio modes with correct fits and targets', () {
      expect(VideoAspectRatio.values.length, equals(5));

      // 1. contain
      expect(VideoAspectRatio.contain.fit, equals(BoxFit.contain));
      expect(VideoAspectRatio.contain.targetRatio, isNull);
      expect(VideoAspectRatio.contain.label, equals('Ajustar (Original)'));
      expect(VideoAspectRatio.contain.compactLabel, equals('Ajustar'));

      // 2. cover
      expect(VideoAspectRatio.cover.fit, equals(BoxFit.cover));
      expect(VideoAspectRatio.cover.targetRatio, isNull);
      expect(VideoAspectRatio.cover.label, equals('Llenar Pantalla'));
      expect(VideoAspectRatio.cover.compactLabel, equals('Llenar'));

      // 3. fill16x9
      expect(VideoAspectRatio.fill16x9.fit, equals(BoxFit.fill));
      expect(VideoAspectRatio.fill16x9.targetRatio, closeTo(16 / 9, 0.001));
      expect(VideoAspectRatio.fill16x9.label, equals('Estirar 16:9'));
      expect(VideoAspectRatio.fill16x9.compactLabel, equals('16:9'));

      // 4. zoom21x9
      expect(VideoAspectRatio.zoom21x9.fit, equals(BoxFit.cover));
      expect(VideoAspectRatio.zoom21x9.targetRatio, closeTo(21 / 9, 0.001));
      expect(VideoAspectRatio.zoom21x9.label, equals('Cine 21:9 (Anamórfico)'));
      expect(VideoAspectRatio.zoom21x9.compactLabel, equals('21:9'));

      // 5. standard4x3
      expect(VideoAspectRatio.standard4x3.fit, equals(BoxFit.contain));
      expect(VideoAspectRatio.standard4x3.targetRatio, closeTo(4 / 3, 0.001));
      expect(VideoAspectRatio.standard4x3.label, equals('Clásico 4:3'));
      expect(VideoAspectRatio.standard4x3.compactLabel, equals('4:3'));
    });
  });

  group('Prompt 4 - VodDisplayFilterHelper JS Script Generator Tests', () {
    test('buildAspectRatioJs produces correct object-fit and aspect-ratio CSS for contain', () {
      final script = VodDisplayFilterHelper.buildAspectRatioJs(VideoAspectRatio.contain);
      expect(script, contains('"contain"'));
      expect(script, contains('"auto"'));
      expect(script, contains("v.style.width = '100%';"));
      expect(script, contains("v.style.height = '100%';"));
      expect(script, contains("v.style.transform = 'none';"));
      expect(script, contains("document.querySelectorAll('video')"));
      expect(script, contains("document.querySelectorAll('iframe')"));
    });

    test('buildAspectRatioJs properly handles cover and zoom21x9 without dimension locks', () {
      final coverScript = VodDisplayFilterHelper.buildAspectRatioJs(VideoAspectRatio.cover);
      expect(coverScript, contains('"cover"'));
      expect(coverScript, contains("v.style.width = '100%';"));
      expect(coverScript, contains("v.style.height = '100%';"));

      final zoomScript = VodDisplayFilterHelper.buildAspectRatioJs(VideoAspectRatio.zoom21x9);
      expect(zoomScript, contains('"cover"'));
      expect(zoomScript, contains('2.3333'));
      expect(zoomScript, contains("v.style.width = 'auto';"));
      expect(zoomScript, contains("v.style.maxWidth = '100%';"));
      expect(zoomScript, contains("v.style.maxHeight = '100%';"));
      expect(zoomScript, contains("v.style.margin = 'auto';"));
    });

    test('buildAspectRatioJs produces fill for fill16x9 with 16/9 ratio and dynamic bounds', () {
      final script = VodDisplayFilterHelper.buildAspectRatioJs(VideoAspectRatio.fill16x9);
      expect(script, contains('"fill"'));
      expect(script, contains('1.7778'));
      expect(script, contains("v.style.maxWidth = '100%';"));
      expect(script, contains("v.style.maxHeight = '100%';"));
      expect(script, contains("v.style.margin = 'auto';"));
    });

    test('buildSharpnessFilterJs generates contrast and saturate when enabled', () {
      final script = VodDisplayFilterHelper.buildSharpnessFilterJs(enabled: true, intensity: 0.8);
      expect(script, contains('contrast(116%)'));
      expect(script, contains('saturate(112%)'));
      expect(script, contains("v.style.filter ="));
    });

    test('buildSharpnessFilterJs resets filter to none when disabled', () {
      final script = VodDisplayFilterHelper.buildSharpnessFilterJs(enabled: false);
      expect(script, contains('"none"'));
    });
  });

  group('Prompt 4 - AiUpscalingConfig & Native MPV Properties Tests', () {
    test('toMpvProperties sets bilinear fallback and 0 sharpen when disabled', () {
      const config = AiUpscalingConfig.off();
      final props = config.toMpvProperties();
      expect(props['scale'], equals('bilinear'));
      expect(props['sharpen'], equals('0.0'));
      expect(props['sigmoid-upscaling'], equals('no'));
    });

    test('toMpvProperties configures high-quality shader upscaling when enabled', () {
      const balanced = AiUpscalingConfig.balanced(0.7);
      final props = balanced.toMpvProperties();
      expect(props['scale'], equals(AiUpscalingMode.balanced.scaleFilter));
      expect(props['sigmoid-upscaling'], equals('yes'));
      expect(double.parse(props['sharpen']!), greaterThan(0.0));
      expect(props['correct-downscaling'], equals('yes'));
    });

    test('HardwareAccelerationMode maps correctly to mpv hwdec values', () {
      expect(HardwareAccelerationMode.auto.mpvValue, equals('auto-safe'));
      expect(HardwareAccelerationMode.forcedGpu.mpvValue, equals('auto'));
      expect(HardwareAccelerationMode.safe.mpvValue, equals('auto-copy'));
      expect(HardwareAccelerationMode.software.mpvValue, equals('no'));
    });
  });

  group('Prompt 4 - DisplaySettingsSheet Widget Tests', () {
    testWidgets('renders all 5 aspect ratio chips and triggers callback on tap', (tester) async {
      VideoAspectRatio? selectedRatio;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DisplaySettingsSheet(
              currentAspectRatio: VideoAspectRatio.contain,
              currentSpeed: 1.0,
              currentBufferConfig: const PlayerBufferConfig.standard(),
              isHdrToneMappingEnabled: true,
              onAspectRatioChanged: (r) => selectedRatio = r,
              onSpeedChanged: (_) {},
              onBufferConfigChanged: (_) {},
              onHdrToggle: (_) {},
              onHwModeChanged: (_) {},
              onAiUpscalingChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Ajustes de Visualización & Motor GPU'), findsOneWidget);
      expect(find.text('RELACIÓN DE ASPECTO Y ESCALA'), findsOneWidget);

      // Verify all 5 ratio labels appear
      for (final ratio in VideoAspectRatio.values) {
        expect(find.text(ratio.label), findsOneWidget);
      }

      // Tap on 'Llenar Pantalla'
      final llenarChip = find.text('Llenar Pantalla');
      await tester.ensureVisible(llenarChip);
      await tester.tap(llenarChip);
      await tester.pump();
      expect(selectedRatio, equals(VideoAspectRatio.cover));

      // Tap on 'Estirar 16:9'
      final fill16x9Chip = find.text('Estirar 16:9');
      await tester.ensureVisible(fill16x9Chip);
      await tester.tap(fill16x9Chip);
      await tester.pump();
      expect(selectedRatio, equals(VideoAspectRatio.fill16x9));

      // Tap on 'Cine 21:9 (Anamórfico)'
      final zoom21x9Chip = find.text('Cine 21:9 (Anamórfico)');
      await tester.ensureVisible(zoom21x9Chip);
      await tester.tap(zoom21x9Chip);
      await tester.pump();
      expect(selectedRatio, equals(VideoAspectRatio.zoom21x9));

      // Tap on 'Clásico 4:3'
      final standard4x3Chip = find.text('Clásico 4:3');
      await tester.ensureVisible(standard4x3Chip);
      await tester.tap(standard4x3Chip);
      await tester.pump();
      expect(selectedRatio, equals(VideoAspectRatio.standard4x3));
    });

    testWidgets('triggers speed and buffer profile callbacks when interacted with', (tester) async {
      double? changedSpeed;
      PlayerBufferConfig? changedBuffer;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DisplaySettingsSheet(
              currentAspectRatio: VideoAspectRatio.contain,
              currentSpeed: 1.0,
              currentBufferConfig: const PlayerBufferConfig.standard(),
              isHdrToneMappingEnabled: true,
              onAspectRatioChanged: (_) {},
              onSpeedChanged: (s) => changedSpeed = s,
              onBufferConfigChanged: (b) => changedBuffer = b,
              onHdrToggle: (_) {},
              onHwModeChanged: (_) {},
              onAiUpscalingChanged: (_) {},
            ),
          ),
        ),
      );

      // Tap 1.5x speed chip
      final speed15Chip = find.text('1.5x');
      await tester.ensureVisible(speed15Chip);
      await tester.tap(speed15Chip);
      await tester.pump();
      expect(changedSpeed, equals(1.5));

      // Tap 4K Ultra HD buffer profile
      final bufferTile = find.text('4K Ultra HD (128MB)');
      await tester.ensureVisible(bufferTile);
      await tester.tap(bufferTile);
      await tester.pump();
      expect(changedBuffer?.demuxerMaxBytes, equals(128 * 1024 * 1024));
    });

    testWidgets('toggles AI upscaling switch and adjusts intensity slider', (tester) async {
      AiUpscalingConfig? updatedAi;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DisplaySettingsSheet(
              currentAspectRatio: VideoAspectRatio.contain,
              currentSpeed: 1.0,
              currentBufferConfig: const PlayerBufferConfig.standard(),
              isHdrToneMappingEnabled: true,
              currentAiUpscalingConfig: const AiUpscalingConfig.off(),
              onAspectRatioChanged: (_) {},
              onSpeedChanged: (_) {},
              onBufferConfigChanged: (_) {},
              onHdrToggle: (_) {},
              onHwModeChanged: (_) {},
              onAiUpscalingChanged: (ai) => updatedAi = ai,
            ),
          ),
        ),
      );

      expect(find.text('SUPER-RESOLUCIÓN & NITIDEZ IA'), findsOneWidget);

      // Toggle switch on
      final aiSwitch = find.byType(Switch).first;
      await tester.ensureVisible(aiSwitch);
      await tester.tap(aiSwitch);
      await tester.pump();

      expect(updatedAi?.enabled, isTrue);
      expect(updatedAi?.intensity, greaterThan(0.0));
    });
  });
}
