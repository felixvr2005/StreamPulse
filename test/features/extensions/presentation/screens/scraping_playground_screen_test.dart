import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_request.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_result.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_status.dart';
import 'package:iptv_stream_app/features/extensions/domain/repositories/scraping_sandbox_partition.dart';
import 'package:iptv_stream_app/features/extensions/presentation/providers/scraping_sandbox_providers.dart';
import 'package:iptv_stream_app/features/extensions/presentation/screens/scraping_playground_screen.dart';
import 'package:iptv_stream_app/features/extensions/presentation/widgets/scraping_output_viewer.dart';
import 'package:iptv_stream_app/features/extensions/presentation/widgets/scraping_preset_chips.dart';
import 'package:iptv_stream_app/features/extensions/presentation/widgets/scraping_telemetry_card.dart';

class FakeScrapingSandboxPartition implements ScrapingSandboxPartition {
  ScrapingExecutionResult resultToReturn;

  FakeScrapingSandboxPartition({
    ScrapingExecutionResult? initialResult,
  }) : resultToReturn = initialResult ??
            const ScrapingExecutionResult(
              status: ScrapingExecutionStatus.completed,
              extractedRecords: [
                {'channel': 'Live Sports 1', 'streamUrl': 'https://live.tv/stream.m3u8'}
              ],
              logs: ['[INFO] Extracted 1 record', '[INFO] Sandbox finished cleanly'],
              executionTimeMs: 45,
              memoryEstimateBytes: 12000,
              rawOutputPreview: '{"channel": "Live Sports 1"}',
            );

  @override
  Future<ScrapingExecutionResult> executeScraping(ScrapingExecutionRequest request) async {
    if (request.targetUrl.contains('127.0.0.1') || request.targetUrl.contains('192.168.')) {
      return const ScrapingExecutionResult(
        status: ScrapingExecutionStatus.blockedSsrf,
        extractedRecords: [],
        logs: ['[SECURITY] SSRF violation detected for restricted subnet.'],
        executionTimeMs: 2,
        memoryEstimateBytes: 512,
        errorMessage: 'SSRF Attack Blocked: Attempted access to private address space.',
      );
    }
    return resultToReturn;
  }
}

void main() {
  group('Prompt 88: ScrapingPlaygroundScreen Widget & Responsive Tests', () {
    late FakeScrapingSandboxPartition fakePartition;

    setUp(() {
      fakePartition = FakeScrapingSandboxPartition();
    });

    Widget createTestApp({ScrapingSandboxPartition? partitionOverride}) {
      return ProviderScope(
        overrides: [
          scrapingSandboxRepositoryProvider.overrideWithValue(
            partitionOverride ?? fakePartition,
          ),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const ScrapingPlaygroundScreen(),
        ),
      );
    }

    Future<void> configureViewport(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('renders all core playground UI elements correctly', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Scraping Sandbox Playground'), findsOneWidget);
      expect(find.byType(ScrapingPresetChips), findsOneWidget);
      expect(find.byType(ScrapingTelemetryCard), findsOneWidget);
      expect(find.byType(ScrapingOutputViewer), findsOneWidget);
      expect(find.byKey(const Key('scraping_run_button')), findsOneWidget);
    });

    testWidgets('preset chip selection populates request target and rule definitions', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Tap the JSON-LD Media preset chip
      final jsonLdChip = find.text('JSON-LD Media');
      expect(jsonLdChip, findsOneWidget);
      await tester.tap(jsonLdChip);
      await tester.pumpAndSettle();

      // Verify that rules for JSON-LD are populated
      expect(find.text('name'), findsWidgets);
    });

    testWidgets('tapping Ejecutar initiates sandbox run and displays telemetry result', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final runButton = find.byKey(const Key('scraping_run_button'));
      await tester.tap(runButton);
      await tester.pumpAndSettle();

      // Telemetry card should display completion status
      expect(find.text('completed'), findsOneWidget);
      expect(find.textContaining('45 ms'), findsOneWidget);
      expect(find.text('Live Sports 1'), findsOneWidget);
    });

    testWidgets('displays blockedSsrf alert banner when SSRF preset is executed', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Select SSRF Attack Probe preset
      final ssrfChip = find.text('SSRF Security Probe');
      expect(ssrfChip, findsOneWidget);
      await tester.tap(ssrfChip);
      await tester.pumpAndSettle();

      // Tap run
      final runButton = find.byKey(const Key('scraping_run_button'));
      await tester.tap(runButton);
      await tester.pumpAndSettle();

      // Verify SSRF block status badge and error banner
      expect(find.text('blockedSsrf'), findsOneWidget);
      expect(find.textContaining('SSRF Attack Blocked'), findsOneWidget);
    });

    testWidgets('allows adding and removing extraction rules via dialog', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Tap add rule icon
      final addRuleBtn = find.byTooltip('Añadir Regla');
      expect(addRuleBtn, findsOneWidget);
      await tester.ensureVisible(addRuleBtn);
      await tester.pumpAndSettle();
      await tester.tap(addRuleBtn);
      await tester.pumpAndSettle();

      // Fill in field
      final nameField = find.byKey(const Key('rule_name_input'));
      await tester.enterText(nameField, 'testCustomField');
      await tester.tap(find.text('Añadir'));
      await tester.pumpAndSettle();

      expect(find.text('testCustomField'), findsOneWidget);

      // Tap delete icon
      final deleteIcons = find.byIcon(Icons.delete_outline);
      await tester.ensureVisible(deleteIcons.last);
      await tester.pumpAndSettle();
      await tester.tap(deleteIcons.last);
      await tester.pumpAndSettle();

      expect(find.text('testCustomField'), findsNothing);
    });

    group('Responsive Multi-Viewport Validation with ZERO RenderFlex Overflow', () {
      testWidgets('Small Mobile (320x568) renders cleanly without overflow', (tester) async {
        await configureViewport(tester, const Size(320, 568));
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Scraping Sandbox Playground'), findsOneWidget);
        expect(find.byKey(const Key('scraping_run_button')), findsOneWidget);
      });

      testWidgets('Standard Mobile (390x844) renders cleanly without overflow', (tester) async {
        await configureViewport(tester, const Size(390, 844));
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Scraping Sandbox Playground'), findsOneWidget);
        expect(find.byType(ScrapingTelemetryCard), findsOneWidget);
      });

      testWidgets('Tablet (1024x768) renders dual-pane layout without overflow', (tester) async {
        await configureViewport(tester, const Size(1024, 768));
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Scraping Sandbox Playground'), findsOneWidget);
        expect(find.byType(ScrapingOutputViewer), findsOneWidget);
      });
    });
  });
}
