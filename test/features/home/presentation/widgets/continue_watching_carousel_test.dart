import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/domain/entities/continue_watching_item.dart';
import 'package:iptv_stream_app/features/favorites/presentation/providers/continue_watching_provider.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/continue_watching_carousel.dart';

class FakeContinueWatchingNotifier extends ContinueWatchingNotifier {
  final List<ContinueWatchingItem> _items;
  FakeContinueWatchingNotifier([this._items = const []]);

  @override
  Future<List<ContinueWatchingItem>> build() async => _items;
}

void main() {
  group('Prompt 86: ContinueWatchingCarousel Widget Tests', () {
    final sampleItems = [
      ContinueWatchingItem(
        streamUrl: 'https://cdn.example.com/movie1.m3u8',
        title: 'Interestelar',
        positionInSeconds: 3600,
        durationInSeconds: 7200, // 50%
        posterUrl: 'https://cdn.example.com/posters/interstellar.jpg',
        updatedAt: DateTime(2026, 11, 20, 12, 0),
      ),
      ContinueWatchingItem(
        streamUrl: 'https://cdn.example.com/episode2.m3u8',
        title: 'Stranger Things T4:E1',
        positionInSeconds: 840,
        durationInSeconds: 1000, // 160s remaining -> 2m 40s or completed
        posterUrl: 'https://cdn.example.com/posters/stranger_things.jpg',
        updatedAt: DateTime(2026, 11, 20, 13, 0),
      ),
      ContinueWatchingItem(
        streamUrl: 'https://cdn.example.com/movie_finished.m3u8',
        title: 'Dune: Parte 2',
        positionInSeconds: 990,
        durationInSeconds: 1000, // 99% -> completed
        posterUrl: 'https://cdn.example.com/posters/dune2.jpg',
        updatedAt: DateTime(2026, 11, 20, 11, 0),
      ),
    ];

    testWidgets('returns SizedBox.shrink() with 0 height when item list is empty', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            continueWatchingProvider.overrideWith(() => FakeContinueWatchingNotifier([])),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ContinueWatchingCarousel(items: []),
            ),
          ),
        ),
      );

      // Carousel section title should NOT appear
      expect(find.text('Continuar Viendo'), findsNothing);

      // Top widget should be SizedBox.shrink()
      final sizedBoxFinder = find.byType(SizedBox);
      expect(sizedBoxFinder, findsWidgets);

      final renderBox = tester.renderObject(find.byType(ContinueWatchingCarousel)) as RenderBox;
      expect(renderBox.size.height, 0.0);
    });

    testWidgets('renders title, 16:9 card, bottom progress bar, and badges ("Quedan X min" and "✓ Visto")', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ContinueWatchingCarousel(
                items: sampleItems,
              ),
            ),
          ),
        ),
      );

      // Section title is displayed
      expect(find.text('Continuar Viendo'), findsOneWidget);

      // Item titles displayed
      expect(find.text('Interestelar'), findsOneWidget);
      expect(find.text('Stranger Things T4:E1'), findsOneWidget);
      expect(find.text('Dune: Parte 2'), findsOneWidget);

      // 16:9 AspectRatio cards are used for the thumbnail preview
      final aspectRatios = tester.widgetList<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatios.any((ar) => (ar.aspectRatio - (16 / 9)).abs() < 0.01), isTrue);

      // Progress indicators / bars are rendered
      expect(find.byType(LinearProgressIndicator), findsWidgets);

      // Completed badge for Dune (99% completed): "✓ Visto"
      expect(find.text('✓ Visto'), findsOneWidget);

      // Remaining badge for active item
      expect(find.textContaining('Queda'), findsWidgets);
    });

    testWidgets('tapping card triggers resume callback with exact position and item', (tester) async {
      ContinueWatchingItem? resumedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ContinueWatchingCarousel(
                items: sampleItems,
                onResume: (item) {
                  resumedItem = item;
                },
              ),
            ),
          ),
        ),
      );

      // Tap on 'Interestelar'
      await tester.tap(find.text('Interestelar'));
      await tester.pumpAndSettle();

      expect(resumedItem, isNotNull);
      expect(resumedItem!.streamUrl, 'https://cdn.example.com/movie1.m3u8');
      expect(resumedItem!.positionInSeconds, 3600);
      expect(resumedItem!.title, 'Interestelar');
    });

    group('Multi-viewport responsive validation (Zero RenderFlex exceptions)', () {
      testWidgets('renders cleanly on Small Mobile (320x568 - iPhone SE 1st gen)', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ContinueWatchingCarousel(
                  items: sampleItems,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull, reason: 'Must not trigger RenderFlex overflow on 320px width');
        expect(find.text('Continuar Viendo'), findsOneWidget);
      });

      testWidgets('renders cleanly on Standard Mobile (390x844 - iPhone 14/15)', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ContinueWatchingCarousel(
                  items: sampleItems,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull, reason: 'Must not trigger RenderFlex overflow on standard mobile');
        expect(find.text('Continuar Viendo'), findsOneWidget);
      });

      testWidgets('renders cleanly on Tablet (1024x768 - iPad/Landscape)', (tester) async {
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ContinueWatchingCarousel(
                  items: sampleItems,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull, reason: 'Must not trigger RenderFlex overflow on tablet viewport');
        expect(find.text('Continuar Viendo'), findsOneWidget);
      });
    });
  });
}
