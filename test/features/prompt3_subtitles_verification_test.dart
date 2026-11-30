import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/data/datasources/subtitle_style_preferences_local_datasource.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_encoding.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_style_config.dart';
import 'package:iptv_stream_app/features/player/domain/services/subtitle_parser_service.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  group('Prompt 3 - SubtitleParserService & Character Decoding Tests', () {
    test('parses SRT content into structured cues with precise timestamps', () {
      const srt = '''
1
00:00:01,500 --> 00:00:04,200
Hola, ¿cómo estás?

2
00:00:05,000 --> 00:00:08,125
¡Bienvenidos a <i>StreamPulse</i>!
Segunda línea del diálogo.
''';

      final cues = SubtitleParserService.parseSrt(srt);
      expect(cues.length, equals(2));

      expect(cues[0].start, equals(const Duration(seconds: 1, milliseconds: 500)));
      expect(cues[0].end, equals(const Duration(seconds: 4, milliseconds: 200)));
      expect(cues[0].text, equals('Hola, ¿cómo estás?'));

      expect(cues[1].start, equals(const Duration(seconds: 5)));
      expect(cues[1].end, equals(const Duration(seconds: 8, milliseconds: 125)));
      expect(cues[1].text, equals('¡Bienvenidos a StreamPulse!\nSegunda línea del diálogo.'));
    });

    test('parses WebVTT content and ignores WEBVTT header and NOTE blocks', () {
      const vtt = '''
WEBVTT

NOTE Este es un comentario de cabecera

00:01:10.000 --> 00:01:14.500
Acción y emoción garantizadas.

00:01:15.200 --> 00:01:18.000
Fin de la escena.
''';

      final cues = SubtitleParserService.parseVtt(vtt);
      expect(cues.length, equals(2));
      expect(cues[0].start, equals(const Duration(minutes: 1, seconds: 10)));
      expect(cues[0].end, equals(const Duration(minutes: 1, seconds: 14, milliseconds: 500)));
      expect(cues[0].text, equals('Acción y emoción garantizadas.'));
    });

    test('srtToVtt converts SRT format to standard WebVTT format replacing comma with dot', () {
      const srt = '''
1
00:01:20,000 --> 00:01:23,500
Diálogo de prueba

2
1:02:10,250 --> 1:02:15,750
Segunda escena con hora de un solo dígito
''';

      final vtt = SubtitleParserService.srtToVtt(srt);
      expect(vtt.startsWith('WEBVTT\n\n'), isTrue);
      expect(vtt.contains('00:01:20.000 --> 00:01:23.500'), isTrue);
      expect(vtt.contains('1:02:10.250 --> 1:02:15.750'), isTrue);
      expect(vtt.contains('Diálogo de prueba'), isTrue);
      expect(vtt.contains('Segunda escena con hora de un solo dígito'), isTrue);
    });

    test('parseBytes decodes Latin-1 Spanish characters without Mojibake (á, é, í, ó, ú, ñ, ¿, ¡)', () {
      const rawText = '''
1
00:00:01,000 --> 00:00:03,000
¿Dónde está el niño español? ¡Golazo de película!
''';
      // Codificar explícitamente en Latin-1 (ISO-8859-1)
      final latin1Bytes = latin1.encode(rawText);

      final cues = SubtitleParserService.parseBytes(latin1Bytes);
      expect(cues.length, equals(1));
      expect(cues[0].text, equals('¿Dónde está el niño español? ¡Golazo de película!'));
    });

    test('createVttDataUri produces valid base64 data URI', () {
      const vtt = 'WEBVTT\n\n00:00:01.000 --> 00:00:02.000\nHola';
      final uri = SubtitleParserService.createVttDataUri(vtt);

      expect(uri.startsWith('data:text/vtt;charset=utf-8;base64,'), isTrue);
      final base64Part = uri.substring('data:text/vtt;charset=utf-8;base64,'.length);
      final decoded = utf8.decode(base64Decode(base64Part));
      expect(decoded, equals(vtt));
    });

    test('buildTrackInjectionScript safely escapes dynamic metadata with jsonEncode and buildDisableSubtitlesScript disables tracks', () {
      final injectScript = SubtitleParserService.buildTrackInjectionScript(
        label: 'Español "Castellano"\n[SDH]',
        langCode: 'es',
        dataUri: 'data:text/vtt;charset=utf-8;base64,XYZ',
      );
      expect(injectScript.contains('trackEl.label = "Español \\"Castellano\\"\\n[SDH]"'), isTrue);
      expect(injectScript.contains('trackEl.srclang = "es"'), isTrue);
      expect(injectScript.contains('trackEl.src = "data:text/vtt;charset=utf-8;base64,XYZ"'), isTrue);
      expect(injectScript.contains('data-streampulse'), isTrue);
      expect(injectScript.contains('::cue'), isTrue);

      final disableScript = SubtitleParserService.buildDisableSubtitlesScript();
      expect(disableScript.contains("video.textTracks[i].mode = 'disabled'"), isTrue);
    });
  });

  group('Prompt 3 - SubtitleStyleConfig & Persistence Tests', () {
    test('toSubtitleViewConfiguration generates media_kit configuration reactively', () {
      const config = SubtitleStyleConfig(
        fontSize: 36.0,
        textColor: Color(0xFFFFEB3B),
        borderColor: Colors.black,
        borderSize: 2.0,
        shadowColor: Color(0xCC000000),
        shadowOffset: 2.5,
        hasBackgroundBox: true,
        isBackgroundOpaque: false,
        backgroundOpacity: 0.8,
        backgroundColor: Color(0xFF000000),
        verticalPositionPercent: 90.0,
      );

      final viewConfig = config.toSubtitleViewConfiguration(visible: true);

      expect(viewConfig.visible, isTrue);
      expect(viewConfig.style.fontSize, equals(36.0));
      expect(viewConfig.style.color, equals(const Color(0xFFFFEB3B)));
      expect(viewConfig.style.backgroundColor, isNot(equals(Colors.transparent)));
      expect(viewConfig.style.shadows, isNotNull);
      expect(viewConfig.style.shadows!.isNotEmpty, isTrue);
      // bottom padding derived from verticalPositionPercent
      expect(viewConfig.padding.bottom, greaterThan(24.0));
    });

    test('toSubtitleViewConfiguration hides subtitles when visible: false', () {
      const config = SubtitleStyleConfig();
      final viewConfig = config.toSubtitleViewConfiguration(visible: false);
      expect(viewConfig.visible, isFalse);
    });

    test('toCssCue produces valid CSS ::cue rules', () {
      const config = SubtitleStyleConfig(
        fontSize: 28.0,
        textColor: Color(0xFFFFFFFF),
        hasBackgroundBox: true,
        backgroundOpacity: 0.75,
        backgroundColor: Color(0xFF000000),
        shadowOffset: 1.5,
      );

      final css = config.toCssCue();
      expect(css.contains('::cue {'), isTrue);
      expect(css.contains('font-size: 28px !important;'), isTrue);
      expect(css.contains('color: #FFFFFF !important;'), isTrue);
      expect(css.contains('background-color: rgba(0, 0, 0, 0.75) !important;'), isTrue);
    });

    test('toJson and fromJson serialize and deserialize faithfully', () {
      final original = SubtitleStyleConfig.oled(
        fontSize: 48.0,
        textColor: const Color(0xFFFFEB3B),
        shadowOffset: 3.0,
      );

      final json = original.toJson();
      final restored = SubtitleStyleConfig.fromJson(json);

      expect(restored.fontSize, equals(original.fontSize));
      expect(restored.textColor, equals(original.textColor));
      expect(restored.borderColor, equals(original.borderColor));
      expect(restored.hasBackgroundBox, equals(original.hasBackgroundBox));
      expect(restored.isBackgroundOpaque, equals(original.isBackgroundOpaque));
      expect(restored.characterEncoding, equals(original.characterEncoding));
    });

    test('SubtitleStylePreferencesLocalDataSource saves and loads configuration atomically', () async {
      final tempDir = await Directory.systemTemp.createTemp('streampulse_sub_style_test_');
      try {
        final datasource = SubtitleStylePreferencesLocalDataSource(
          directoryProvider: () async => tempDir,
        );

        // Initial should be default
        final initial = await datasource.loadStyle();
        expect(initial.fontSize, equals(42.0));

        // Save customized config
        const custom = SubtitleStyleConfig(
          fontSize: 52.0,
          textColor: Color(0xFF00E5FF),
          hasBackgroundBox: true,
          backgroundOpacity: 0.9,
          characterEncoding: SubtitleEncoding.utf8,
        );

        await datasource.saveStyle(custom);

        // Reload
        final loaded = await datasource.loadStyle();
        expect(loaded.fontSize, equals(52.0));
        expect(loaded.textColor, equals(const Color(0xFF00E5FF)));
        expect(loaded.hasBackgroundBox, isTrue);
        expect(loaded.backgroundOpacity, equals(0.9));

        // Clear
        await datasource.clearStyle();
        final afterClear = await datasource.loadStyle();
        expect(afterClear.fontSize, equals(42.0));
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });

  group('Prompt 3 - SubtitleSettingsSheet & Dummy Tracks Filtering Tests', () {
    test('isDummyTrack filters internal libmpv dummy tracks (no, auto, subtítulo no, etc.)', () {
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('no', 'no', null)), isTrue);
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('auto', 'auto', null)), isTrue);
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('1', 'Subtítulo no', null)), isTrue);
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('2', 'Subtítulo auto', null)), isTrue);

      // Real subtitle tracks
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('3', 'Español', 'spa')), isFalse);
      expect(SubtitleSettingsSheet.isDummyTrack(const SubtitleTrack('4', 'English', 'eng')), isFalse);
    });

    testWidgets('renders SubtitleSettingsSheet with title "Subtítulos & Estilo" and excludes dummy tracks', (tester) async {
      final tracks = [
        const SubtitleTrack('no', 'no', null),
        const SubtitleTrack('auto', 'auto', null),
        const SubtitleTrack('1', 'Español', 'spa'),
        const SubtitleTrack('2', 'English', 'eng'),
      ];

      SubtitleTrack? selectedTrack;
      bool openSubtitlesTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtitleSettingsSheet(
              tracks: tracks,
              selectedTrack: null,
              currentDelayMs: 0.0,
              subtitleStyle: const SubtitleStyleConfig(),
              onSelectTrack: (track) => selectedTrack = track,
              onDelayChanged: (_) {},
              onStyleChanged: (_) {},
              onSearchOpenSubtitles: () => openSubtitlesTapped = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Modal title must be "Subtítulos & Estilo" (not truncated "Subtítulos & Personalización AS...")
      expect(find.text('Subtítulos & Estilo'), findsOneWidget);

      // Dedicated "Desactivar Subtítulos" option exists
      expect(find.text('Desactivar Subtítulos'), findsOneWidget);

      // Dummy tracks 'no' and 'auto' are filtered out
      expect(find.text('Subtítulo no'), findsNothing);
      expect(find.text('Subtítulo auto'), findsNothing);

      // Real tracks are present
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      // Scroll to Español track and tap it
      final esTrack = find.text('Español');
      await tester.ensureVisible(esTrack);
      await tester.tap(esTrack);
      await tester.pumpAndSettle();
      expect(selectedTrack?.id, equals('1'));

      // OpenSubtitles button is present
      final openSubBtn = find.text('Buscar en OpenSubtitles v3');
      expect(openSubBtn, findsOneWidget);

      // Scroll to button and tap
      await tester.ensureVisible(openSubBtn);
      await tester.pumpAndSettle();
      await tester.tap(openSubBtn);
      await tester.pumpAndSettle();
      expect(openSubtitlesTapped, isTrue);
    });
  });
}
