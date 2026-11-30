import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_encoding.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_style_config.dart';
import 'package:iptv_stream_app/features/player/domain/services/track_selector_service.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/subtitle_quick_sync_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  group('Prompt 73: SubtitleEncoding Domain Tests', () {
    test('verifies all supported libmpv sub-codepage mappings', () {
      expect(SubtitleEncoding.auto.mpvValue, equals('auto'));
      expect(SubtitleEncoding.utf8.mpvValue, equals('utf-8'));
      expect(SubtitleEncoding.latin1.mpvValue, equals('latin1'));
      expect(SubtitleEncoding.windows1252.mpvValue, equals('cp1252'));

      expect(SubtitleEncoding.auto.displayName, equals('Automática'));
      expect(SubtitleEncoding.latin1.displayName, contains('Latin-1'));
      expect(SubtitleEncoding.windows1252.displayName, equals('Windows-1252'));
    });
  });

  group('Prompt 73: MediaLanguagePreferences Domain Tests', () {
    test('defaults to Spanish audio/subtitles with whenAudioMismatch policy', () {
      const prefs = MediaLanguagePreferences();
      expect(prefs.preferredAudioLanguages, contains('es'));
      expect(prefs.preferredSubtitleLanguages, contains('es'));
      expect(
        prefs.subtitlePolicy,
        equals(SubtitleActivationPolicy.whenAudioMismatch),
      );
      expect(prefs.preferHearingImpaired, isFalse);
      expect(prefs.preferForcedSubtitles, isTrue);
    });

    test('serializes to and from JSON map for cloud synchronization', () {
      const original = MediaLanguagePreferences(
        preferredAudioLanguages: ['ja', 'en', 'es'],
        preferredSubtitleLanguages: ['es', 'es-419', 'en'],
        subtitlePolicy: SubtitleActivationPolicy.always,
        preferHearingImpaired: true,
        preferForcedSubtitles: false,
      );

      final json = original.toJson();
      final restored = MediaLanguagePreferences.fromJson(json);

      expect(restored, equals(original));
      expect(restored.subtitlePolicy, equals(SubtitleActivationPolicy.always));
      expect(restored.preferHearingImpaired, isTrue);
      expect(restored.preferredAudioLanguages, equals(['ja', 'en', 'es']));
    });

    test('matches language codes flexibly (dialect, iso 639-1, iso 639-2)', () {
      expect(
        MediaLanguagePreferences.matchesLanguage(
          'spa',
          'Español',
          ['es', 'spa'],
        ),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage(
          'es-ES',
          'Castellano (España)',
          ['es'],
        ),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage(
          'es-419',
          'Spanish Latin',
          ['es'],
        ),
        isFalse,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage(
          'jpn',
          'Japanese Original',
          ['ja', 'jpn'],
        ),
        isTrue,
      );
      expect(
        MediaLanguagePreferences.matchesLanguage(
          'eng',
          'English 5.1',
          ['es', 'spa'],
        ),
        isFalse,
      );
    });
  });

  group('Prompt 73: TrackSelectorService Domain Tests', () {
    final service = const TrackSelectorService();

    const audioSpanish = AudioTrack(
      'audio_1',
      'Español (Castellano)',
      'spa',
    );
    const audioJapanese = AudioTrack(
      'audio_2',
      'Japanese Original',
      'jpn',
    );
    const audioEnglish = AudioTrack(
      'audio_3',
      'English 5.1',
      'eng',
    );

    const subSpanishRegular = SubtitleTrack(
      'sub_1',
      'Español Completo',
      'spa',
    );
    const subSpanishForced = SubtitleTrack(
      'sub_2',
      'Español [Forzados]',
      'spa',
    );
    const subSpanishSdh = SubtitleTrack(
      'sub_3',
      'Español SDH / CC',
      'spa',
    );
    const subEnglish = SubtitleTrack(
      'sub_4',
      'English Full',
      'eng',
    );

    test('selects preferred audio track matching language priority', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es', 'en'],
      );

      final selectedAudio = service.selectBestAudioTrack(
        [audioJapanese, audioEnglish, audioSpanish],
        prefs,
      );

      expect(selectedAudio, equals(audioSpanish));
    });

    test(
        'auto-selects Spanish subtitles when audio does not match (Japanese anime) with whenAudioMismatch',
        () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es'],
        preferredSubtitleLanguages: ['es'],
        subtitlePolicy: SubtitleActivationPolicy.whenAudioMismatch,
      );

      final decision = service.resolveTracks(
        audioTracks: [audioJapanese, audioEnglish],
        subtitleTracks: [subEnglish, subSpanishRegular],
        preferences: prefs,
      );

      expect(decision.audioTrack, equals(audioJapanese));
      expect(decision.subtitleTrack, equals(subSpanishRegular));
    });

    test(
        'disables subtitles when audio matches preference and policy is whenAudioMismatch',
        () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es'],
        preferredSubtitleLanguages: ['es'],
        subtitlePolicy: SubtitleActivationPolicy.whenAudioMismatch,
      );

      final decision = service.resolveTracks(
        audioTracks: [audioSpanish, audioEnglish],
        subtitleTracks: [subSpanishRegular, subEnglish],
        preferences: prefs,
      );

      expect(decision.audioTrack, equals(audioSpanish));
      expect(decision.subtitleTrack?.id, equals('no'));
    });

    test('always selects subtitles when policy is always', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es'],
        preferredSubtitleLanguages: ['es'],
        subtitlePolicy: SubtitleActivationPolicy.always,
      );

      final decision = service.resolveTracks(
        audioTracks: [audioSpanish, audioEnglish],
        subtitleTracks: [subSpanishRegular, subEnglish],
        preferences: prefs,
      );

      expect(decision.audioTrack, equals(audioSpanish));
      expect(decision.subtitleTrack, equals(subSpanishRegular));
    });

    test('prefers SDH track when preferHearingImpaired is true', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['ja'],
        preferredSubtitleLanguages: ['es'],
        subtitlePolicy: SubtitleActivationPolicy.always,
        preferHearingImpaired: true,
      );

      final selectedSub = service.selectBestSubtitleTrack(
        [subSpanishRegular, subSpanishSdh],
        audioJapanese,
        prefs,
      );

      expect(selectedSub, equals(subSpanishSdh));
    });

    test('prefers forced track when policy is forcedOnly', () {
      const prefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['es'],
        preferredSubtitleLanguages: ['es'],
        subtitlePolicy: SubtitleActivationPolicy.forcedOnly,
      );

      final selectedSub = service.selectBestSubtitleTrack(
        [subSpanishRegular, subSpanishForced],
        audioSpanish,
        prefs,
      );

      expect(selectedSub, equals(subSpanishForced));
    });
  });

  group('Prompt 73: SubtitleStyleConfig Advanced Styling Tests', () {
    test('generates correct libmpv properties for shadow, box, and encoding', () {
      const config = SubtitleStyleConfig(
        fontSize: 38.0,
        textColor: Color(0xFFFFEB3B), // Amarillo
        borderColor: Color(0xFF000000),
        borderSize: 2.5,
        shadowColor: Color(0xCC000000),
        shadowOffset: 2.0,
        hasBackgroundBox: true,
        isBackgroundOpaque: false,
        backgroundOpacity: 0.80,
        backgroundColor: Color(0xFF000000),
        characterEncoding: SubtitleEncoding.windows1252,
        delayMs: 250.0,
      );

      final props = config.toMpvProperties();

      expect(props['sub-ass'], equals('yes'));
      expect(props['sub-font-size'], equals('38'));
      expect(props['sub-color'], equals('#FFEB3B'));
      expect(props['sub-border-color'], equals('#000000'));
      expect(props['sub-border-size'], equals('2.5'));
      expect(props['sub-shadow-offset'], equals('2.0'));
      expect(props['sub-shadow-color'], equals('#CC000000'));
      expect(props['sub-codepage'], equals('cp1252'));
      expect(props['sub-delay'], equals('0.250'));
      expect(props['sub-back-color'], startsWith('#CC')); // 80% alpha = CC hex
    });

    test('generates 100% opaque background box when isBackgroundOpaque is true', () {
      const config = SubtitleStyleConfig(
        hasBackgroundBox: true,
        isBackgroundOpaque: true,
        backgroundColor: Color(0xFF112233),
      );

      final props = config.toMpvProperties();
      expect(props['sub-back-color'], equals('#FF112233'));
    });
  });

  group('Prompt 73: SubtitleQuickSyncBar Widget Tests', () {
    testWidgets('renders current delay and triggers nudge and reset adjustments',
        (tester) async {
      double lastAdjusted = 0.0;
      bool closed = false;
      bool openedAdvanced = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtitleQuickSyncBar(
              currentDelayMs: 150.0,
              onDelayAdjusted: (val) => lastAdjusted = val,
              onClose: () => closed = true,
              onOpenAdvancedSettings: () => openedAdvanced = true,
            ),
          ),
        ),
      );

      expect(find.text('Sincronización'), findsOneWidget);
      expect(find.text('+150 ms'), findsOneWidget);

      // Tap +50 ms
      await tester.ensureVisible(find.text('+50 ms'));
      await tester.tap(find.text('+50 ms'));
      await tester.pump();
      expect(lastAdjusted, equals(200.0));

      // Tap -250 ms
      await tester.ensureVisible(find.text('-250 ms'));
      await tester.tap(find.text('-250 ms'));
      await tester.pump();
      expect(lastAdjusted, equals(-100.0));

      // Tap Reset
      await tester.ensureVisible(find.text('Reset (0)'));
      await tester.tap(find.text('Reset (0)'));
      await tester.pump();
      expect(lastAdjusted, equals(0.0));

      // Tap Advanced Settings Icon
      await tester.ensureVisible(find.byIcon(Icons.tune_rounded));
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      expect(openedAdvanced, isTrue);

      // Tap Close Icon
      await tester.ensureVisible(find.byIcon(Icons.close_rounded));
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(closed, isTrue);
    });
  });

  group('Prompt 73: SubtitleSettingsSheet Advanced Controls Tests', () {
    testWidgets('renders encoding chips, shadow sliders, and background controls',
        (tester) async {
      SubtitleStyleConfig currentStyle = const SubtitleStyleConfig();
      double currentDelay = 0.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 1200,
              child: SubtitleSettingsSheet(
                tracks: const [
                  SubtitleTrack('s1', 'Castellano', 'spa'),
                  SubtitleTrack('s2', 'English', 'eng'),
                ],
                selectedTrack: const SubtitleTrack('s1', 'Castellano', 'spa'),
                currentDelayMs: currentDelay,
                subtitleStyle: currentStyle,
                onSelectTrack: (_) {},
                onDelayChanged: (val) => currentDelay = val,
                onStyleChanged: (val) => currentStyle = val,
              ),
            ),
          ),
        ),
      );

      expect(find.text('VISTA PREVIA EN VIVO'), findsOneWidget);
      expect(find.text('ESTILO VISUAL (ASS & SRT)'), findsOneWidget);
      expect(
        find.text('CODIFICACIÓN DE CARACTERES (SRT / SUB)'),
        findsOneWidget,
      );

      // Verify all SubtitleEncoding chips are rendered
      for (final enc in SubtitleEncoding.values) {
        expect(find.text(enc.displayName), findsOneWidget);
      }

      // Tap Windows-1252 chip
      await tester.ensureVisible(find.text('Windows-1252'));
      await tester.tap(find.text('Windows-1252'));
      await tester.pump();
      expect(
        currentStyle.characterEncoding,
        equals(SubtitleEncoding.windows1252),
      );

      // Tap +250 ms delay button
      await tester.ensureVisible(find.text('+250 ms'));
      await tester.tap(find.text('+250 ms'));
      await tester.pump();
      expect(currentDelay, equals(250.0));

      // Tap Shadow Color chip (Negro suave)
      await tester.ensureVisible(find.text('Negro suave'));
      await tester.tap(find.text('Negro suave'));
      await tester.pump();
      expect(currentStyle.shadowColor, equals(const Color(0xCC000000)));
    });

    testWidgets('has zero RenderFlex overflows on Mobile, Tablet and TV viewports',
        (tester) async {
      final viewports = [
        const Size(390, 844), // Mobile iPhone
        const Size(820, 1180), // Tablet iPad
        const Size(1920, 1080), // TV Full HD
      ];

      for (final size in viewports) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: size.width,
                height: size.height,
                child: SubtitleSettingsSheet(
                  tracks: const [
                    SubtitleTrack('1', 'Español', 'spa'),
                    SubtitleTrack('2', 'English', 'eng'),
                  ],
                  selectedTrack: const SubtitleTrack('1', 'Español', 'spa'),
                  currentDelayMs: 50.0,
                  subtitleStyle: const SubtitleStyleConfig(
                    hasBackgroundBox: true,
                    isBackgroundOpaque: false,
                    backgroundOpacity: 0.85,
                    shadowOffset: 2.0,
                    characterEncoding: SubtitleEncoding.latin1,
                  ),
                  onSelectTrack: (_) {},
                  onDelayChanged: (_) {},
                  onStyleChanged: (_) {},
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.binding.setSurfaceSize(null);
    });
  });
}
