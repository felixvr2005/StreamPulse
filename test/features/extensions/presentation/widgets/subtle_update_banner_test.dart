import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/application/addon_auto_update_coordinator.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_update_severity.dart';
import 'package:iptv_stream_app/features/extensions/presentation/widgets/subtle_update_banner.dart';

void main() {
  group('Prompt 87: SubtleUpdateBanner Widget Tests', () {
    final baseDate = DateTime(2026, 11, 20, 12, 0, 0);

    PendingAddonUpdate createTestPendingUpdate({
      String id = 'org.stremio.subtitles',
      String name = 'OpenSubtitles v3 Oficial',
      String oldVersion = '1.0.0',
      String newVersion = '2.0.0',
      AddonUpdateSeverity severity = AddonUpdateSeverity.critical,
      Set<AddonPermission> escalatedPermissions = const {AddonPermission.streamsRead},
    }) {
      final current = AddonEntity(
        id: id,
        manifest: AddonManifest(
          id: id,
          name: name,
          version: oldVersion,
          description: 'Subtítulos oficiales',
          transportUrl: 'https://$id.com/manifest.json',
          requestedPermissions: const {AddonPermission.subtitlesRead},
        ),
        isEnabled: true,
        grantedPermissions: const {AddonPermission.subtitlesRead},
        installedAt: baseDate,
      );

      final candidate = AddonManifest(
        id: id,
        name: name,
        version: newVersion,
        description: 'Nueva versión con capacidades expandidas',
        transportUrl: 'https://$id.com/manifest.json',
        requestedPermissions: {
          AddonPermission.subtitlesRead,
          ...escalatedPermissions,
        },
      );

      return PendingAddonUpdate(
        currentAddon: current,
        candidateManifest: candidate,
        severity: severity,
        escalatedPermissions: escalatedPermissions,
        detectedAt: baseDate,
      );
    }

    Widget createTestApp({
      required List<PendingAddonUpdate> updates,
      void Function(PendingAddonUpdate)? onReview,
      void Function(PendingAddonUpdate)? onDismiss,
    }) {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SubtleUpdateBanner(
            updates: updates,
            onReview: onReview,
            onDismiss: onDismiss,
          ),
        ),
      );
    }

    group('Empty state validation', () {
      testWidgets('returns SizedBox.shrink() when updates list is empty', (tester) async {
        // Arrange & Act
        await tester.pumpWidget(createTestApp(updates: []));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byType(SubtleUpdateBanner), findsOneWidget);
        expect(find.text('Revisar'), findsNothing);
        expect(find.byIcon(Icons.close), findsNothing);

        final sizedBox = tester.widget<SizedBox>(find.descendant(
          of: find.byType(SubtleUpdateBanner),
          matching: find.byType(SizedBox),
        ));
        expect(sizedBox.width, equals(0.0));
        expect(sizedBox.height, equals(0.0));
      });
    });

    group('Visible Banner Rendering & Interactions', () {
      testWidgets('renders non-intrusive banner with title, version delta, and action button', (tester) async {
        // Arrange
        final update = createTestPendingUpdate(
          name: 'OpenSubtitles v3 Oficial',
          oldVersion: '1.0.0',
          newVersion: '2.0.0',
        );

        // Act
        await tester.pumpWidget(createTestApp(updates: [update]));
        await tester.pumpAndSettle();

        // Assert: Title, version delta, "Revisar" button, and dismiss icon are displayed
        expect(find.text('OpenSubtitles v3 Oficial'), findsOneWidget);
        expect(find.textContaining('1.0.0'), findsOneWidget);
        expect(find.textContaining('2.0.0'), findsOneWidget);
        expect(find.text('Revisar'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
      });

      testWidgets('tapping "Revisar" triggers onReview callback with pending update', (tester) async {
        // Arrange
        final update = createTestPendingUpdate(id: 'org.stremio.subtitles');
        PendingAddonUpdate? reviewedUpdate;

        // Act
        await tester.pumpWidget(createTestApp(
          updates: [update],
          onReview: (u) => reviewedUpdate = u,
        ));
        await tester.pumpAndSettle();

        final reviewButton = find.text('Revisar');
        expect(reviewButton, findsOneWidget);
        await tester.tap(reviewButton);
        await tester.pumpAndSettle();

        // Assert
        expect(reviewedUpdate, isNotNull);
        expect(reviewedUpdate!.addonId, equals('org.stremio.subtitles'));
      });

      testWidgets('tapping dismiss icon triggers onDismiss callback with pending update', (tester) async {
        // Arrange
        final update = createTestPendingUpdate(id: 'org.stremio.subtitles');
        PendingAddonUpdate? dismissedUpdate;

        // Act
        await tester.pumpWidget(createTestApp(
          updates: [update],
          onDismiss: (u) => dismissedUpdate = u,
        ));
        await tester.pumpAndSettle();

        final dismissIcon = find.byIcon(Icons.close);
        expect(dismissIcon, findsOneWidget);
        await tester.tap(dismissIcon);
        await tester.pumpAndSettle();

        // Assert
        expect(dismissedUpdate, isNotNull);
        expect(dismissedUpdate!.addonId, equals('org.stremio.subtitles'));
      });

      testWidgets('renders multi-update indicator when multiple critical updates are pending', (tester) async {
        // Arrange
        final update1 = createTestPendingUpdate(
          id: 'addon.one',
          name: 'Addon One',
          oldVersion: '1.0.0',
          newVersion: '2.0.0',
        );
        final update2 = createTestPendingUpdate(
          id: 'addon.two',
          name: 'Addon Two',
          oldVersion: '0.8.0',
          newVersion: '1.0.0',
        );

        // Act
        await tester.pumpWidget(createTestApp(updates: [update1, update2]));
        await tester.pumpAndSettle();

        // Assert: Shows banner and action button
        expect(find.text('Revisar'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    group('Responsive Multi-Viewport Validation with ZERO RenderFlex Overflow', () {
      Future<void> configureViewport(WidgetTester tester, Size size) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
      }

      testWidgets('Small Mobile (320x568) renders cleanly with ZERO overflow', (tester) async {
        // Arrange
        await configureViewport(tester, const Size(320, 568));
        final update = createTestPendingUpdate(
          name: 'OpenSubtitles v3 Oficial Extendido con Nombre Largo',
          oldVersion: '1.0.0',
          newVersion: '2.0.0',
        );

        // Act
        await tester.pumpWidget(createTestApp(updates: [update]));
        await tester.pumpAndSettle();

        // Assert
        expect(tester.takeException(), isNull);
        expect(find.text('Revisar'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
      });

      testWidgets('Standard Mobile (390x844) renders cleanly with ZERO overflow', (tester) async {
        // Arrange
        await configureViewport(tester, const Size(390, 844));
        final update = createTestPendingUpdate(
          name: 'OpenSubtitles v3 Oficial',
          oldVersion: '1.2.3',
          newVersion: '2.0.0',
        );

        // Act
        await tester.pumpWidget(createTestApp(updates: [update]));
        await tester.pumpAndSettle();

        // Assert
        expect(tester.takeException(), isNull);
        expect(find.text('Revisar'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
      });

      testWidgets('Tablet (1024x768) renders cleanly with ZERO overflow', (tester) async {
        // Arrange
        await configureViewport(tester, const Size(1024, 768));
        final update = createTestPendingUpdate(
          name: 'OpenSubtitles v3 Oficial',
          oldVersion: '1.0.0',
          newVersion: '2.0.0',
        );

        // Act
        await tester.pumpWidget(createTestApp(updates: [update]));
        await tester.pumpAndSettle();

        // Assert
        expect(tester.takeException(), isNull);
        expect(find.text('Revisar'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
      });
    });
  });
}
