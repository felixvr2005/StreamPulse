import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/media_language_preferences_provider.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/media_language_preferences_sheet.dart';

void main() {
  Widget buildTestableWidget({
    required Widget child,
    required ProviderContainer container,
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Center(child: child),
        ),
      ),
    );
  }

  group('MediaLanguagePreferencesSheet Widget Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('renders all preference sections and initial defaults', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          container: container,
          child: const MediaLanguagePreferencesSheet(),
        ),
      );
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Audio y Subtítulos Automáticos'), findsOneWidget);

      // Check sections
      expect(find.text('Idioma de Audio Preferido'), findsOneWidget);
      expect(find.text('Idioma de Subtítulos Preferido'), findsOneWidget);
      expect(find.text('Política de Activación Inteligente'), findsOneWidget);

      // Check policy labels
      expect(find.textContaining('Si el audio es extranjero'), findsOneWidget);
      expect(find.textContaining('Siempre activos'), findsOneWidget);
      expect(find.textContaining('Solo forzados'), findsOneWidget);
      expect(find.textContaining('Desactivados'), findsOneWidget);

      // Check switches
      expect(find.textContaining('Subtítulos SDH / CC'), findsOneWidget);
      expect(find.textContaining('Preferir subtítulos forzados'), findsOneWidget);
    });

    testWidgets('changing subtitle policy updates provider state', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          container: container,
          child: const MediaLanguagePreferencesSheet(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on 'Siempre activos'
      final alwaysPolicyOption = find.textContaining('Siempre activos');
      expect(alwaysPolicyOption, findsOneWidget);
      await tester.ensureVisible(alwaysPolicyOption);
      await tester.tap(alwaysPolicyOption);
      await tester.pumpAndSettle();

      final state = container.read(mediaLanguagePreferencesProvider);
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.always));
    });

    testWidgets('toggling hearing impaired switch updates provider state', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          container: container,
          child: const MediaLanguagePreferencesSheet(),
        ),
      );
      await tester.pumpAndSettle();

      // Find hearing impaired switch
      final sdhSwitch = find.byKey(const Key('switch_hearing_impaired'));
      expect(sdhSwitch, findsOneWidget);

      await tester.ensureVisible(sdhSwitch);
      await tester.tap(sdhSwitch);
      await tester.pumpAndSettle();

      final state = container.read(mediaLanguagePreferencesProvider);
      expect(state.preferHearingImpaired, isTrue);
    });

    testWidgets('selecting Japanese audio changes preferred audio languages priority', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          container: container,
          child: const MediaLanguagePreferencesSheet(),
        ),
      );
      await tester.pumpAndSettle();

      // Find Japanese audio chip
      final jaChip = find.byKey(const Key('audio_lang_ja'));
      expect(jaChip, findsOneWidget);

      await tester.tap(jaChip);
      await tester.pumpAndSettle();

      final state = container.read(mediaLanguagePreferencesProvider);
      expect(state.preferredAudioLanguages.first, equals('ja'));
    });
  });
}
