import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/personalization/domain/entities/app_personalization_config.dart';
import 'package:iptv_stream_app/features/personalization/presentation/widgets/app_personalization_sheet.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/neon_accent.dart';

void main() {
  testWidgets('AppPersonalizationSheet renders title, neon accents and density segments', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: AppPersonalizationSheet(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title & Subtitle
    expect(find.text('Personalización de la App'), findsOneWidget);
    expect(find.text('Ajusta tu entorno visual, pistas y sincronización'), findsOneWidget);

    // Verify Neon Accent items are present
    expect(find.text(NeonAccent.cyan.displayName), findsOneWidget);
    expect(find.text(NeonAccent.mint.displayName), findsOneWidget);

    // Verify UI Density Segmented buttons
    for (final d in UiDensity.values) {
      expect(find.text(d.displayName), findsOneWidget);
    }

    // Scroll to reveal action cards
    final scrollFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Idioma de Audio y Subtítulos Automáticos'),
      200,
      scrollable: scrollFinder,
    );
    await tester.pumpAndSettle();

    // Verify Action cards
    expect(find.text('Idioma de Audio y Subtítulos Automáticos'), findsOneWidget);
    expect(find.text('Idioma de Metadatos & Sinopsis (TMDB)'), findsOneWidget);
    expect(find.text('Sincronizar Ecosistema Ahora'), findsOneWidget);
  });
}
