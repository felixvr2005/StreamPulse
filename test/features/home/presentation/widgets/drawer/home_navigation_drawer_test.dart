import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/drawer/home_navigation_drawer.dart';
import 'package:iptv_stream_app/features/profiles/data/models/user_profile.dart';
import 'package:iptv_stream_app/features/profiles/presentation/providers/profile_providers.dart';
import 'package:iptv_stream_app/features/theme/presentation/providers/theme_providers.dart';

class _FakeCurrentProfileNotifier extends CurrentProfileNotifier {
  final UserProfile? _fakeProfile;
  _FakeCurrentProfileNotifier([this._fakeProfile]);

  @override
  UserProfile? build() => _fakeProfile;
}

void main() {
  group('HomeNavigationDrawer Widget & Scrollability Tests', () {
    Widget buildTestHarness({
      UserProfile? profile,
      Size screenSize = const Size(360, 640),
    }) {
      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith(
            () => _FakeCurrentProfileNotifier(profile),
          ),
          themeConfigProvider.overrideWith(
            () => ThemeConfigNotifier(),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: screenSize),
            child: Scaffold(
              drawer: const HomeNavigationDrawer(),
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  child: const Text('Abrir Menú'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders cleanly without RenderFlex overflow on ultra-compact mobile screen (320x568)',
        (WidgetTester tester) async {
      // Arrange
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Act
      await tester.pumpWidget(buildTestHarness(screenSize: const Size(320, 568)));
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      // Assert
      expect(tester.takeException(), isNull,
          reason: 'HomeNavigationDrawer must never overflow on compact screens');
      expect(find.byType(HomeNavigationDrawer), findsOneWidget);
    });

    testWidgets('uses scrollable container with BouncingScrollPhysics to enable smooth compact scrolling',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestHarness());
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      // Assert
      final scrollableFinder = find.descendant(
        of: find.byType(HomeNavigationDrawer),
        matching: find.byType(Scrollable),
      );
      expect(scrollableFinder, findsOneWidget,
          reason: 'Drawer content must be wrapped in a scrollable view');

      final scrollable = tester.widget<Scrollable>(scrollableFinder);
      expect(scrollable.physics, isA<BouncingScrollPhysics>(),
          reason: 'HomeNavigationDrawer must use BouncingScrollPhysics for elastic scrolling');
    });

    testWidgets('eliminates unscrollable Column Spacer that caused unbounded constraint flex overflows',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestHarness());
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      // Assert
      final spacerFinder = find.descendant(
        of: find.byType(HomeNavigationDrawer),
        matching: find.byType(Spacer),
      );
      expect(spacerFinder, findsNothing,
          reason: 'Spacer inside Column in Drawer causes infinite flex overflow and must be eliminated');
    });

    testWidgets('allows scrolling all the way to bottom items on compact viewport',
        (WidgetTester tester) async {
      // Arrange
      tester.view.physicalSize = const Size(360, 520);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestHarness(screenSize: const Size(360, 520)));
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      final scrollableFinder = find.descendant(
        of: find.byType(HomeNavigationDrawer),
        matching: find.byType(Scrollable),
      );

      // Act - Scroll down to the bottom
      await tester.drag(scrollableFinder, const Offset(0, -1200));
      await tester.pumpAndSettle();

      // Assert - Bottom tiles become visible after scrolling
      expect(find.text('Exportar Backup (.zip)'), findsOneWidget);
      expect(find.text('Sincronizar Listas y EPG'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('displays current profile name, avatar letter, and account mode in header',
        (WidgetTester tester) async {
      // Arrange
      final customProfile = UserProfile()
        ..profileId = 'p-42'
        ..name = 'Disney Streamer'
        ..avatarColor = 0xFF113CCF
        ..isKidsMode = true
        ..createdAt = DateTime.now();

      // Act
      await tester.pumpWidget(buildTestHarness(profile: customProfile));
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Disney Streamer'), findsOneWidget);
      expect(find.text('Modo Infantil (Kids)'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
    });

    testWidgets('renders essential navigation destinations without errors',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestHarness());
      await tester.tap(find.text('Abrir Menú'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Match Center (Fútbol)'), findsOneWidget);
      expect(find.text('Motorsport Hub (F1 & MotoGP)'), findsOneWidget);
      expect(find.text('Catálogo Paginado (60fps)'), findsOneWidget);
      expect(find.text('Gestor de Listas M3U & Addons'), findsOneWidget);
      expect(find.text('Addon Hub (Sandbox 1-Clic)'), findsOneWidget);
    });
  });
}
