import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_request.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_result.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_status.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_rule_type.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_script_rule.dart';
import 'package:iptv_stream_app/features/extensions/domain/repositories/scraping_sandbox_partition.dart';
import 'package:iptv_stream_app/features/extensions/presentation/providers/scraping_sandbox_providers.dart';

class MockPartition implements ScrapingSandboxPartition {
  ScrapingExecutionResult resultToReturn = const ScrapingExecutionResult(
    status: ScrapingExecutionStatus.completed,
    extractedRecords: [
      {'title': 'Tested Movie'}
    ],
  );

  @override
  Future<ScrapingExecutionResult> executeScraping(ScrapingExecutionRequest request) async {
    return resultToReturn;
  }
}

void main() {
  group('Prompt 88: ScrapingSandboxCoordinator Unit Tests', () {
    late ProviderContainer container;
    late MockPartition mockPartition;

    setUp(() {
      mockPartition = MockPartition();
      container = ProviderContainer(
        overrides: [
          scrapingSandboxRepositoryProvider.overrideWithValue(mockPartition),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initializes with default presets and default request', () {
      final state = container.read(scrapingPlaygroundCoordinatorProvider);
      expect(state.presets, isNotEmpty);
      expect(state.currentRequest.targetUrl, contains('stream-demo.tv'));
      expect(state.isExecuting, isFalse);
      expect(state.currentResult, isNull);
    });

    test('updates target URL, custom HTML, and timeout', () {
      final coordinator = container.read(scrapingPlaygroundCoordinatorProvider.notifier);

      coordinator.setTargetUrl('https://new-stream.org/playlist');
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.targetUrl,
        equals('https://new-stream.org/playlist'),
      );

      coordinator.setCustomHtml('<html><body>Test</body></html>');
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.customHtmlPayload,
        equals('<html><body>Test</body></html>'),
      );

      coordinator.setTimeout(const Duration(seconds: 8));
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.timeout,
        equals(const Duration(seconds: 8)),
      );
    });

    test('adds, updates, and removes declarative rules', () {
      final coordinator = container.read(scrapingPlaygroundCoordinatorProvider.notifier);
      final initialRulesCount = container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.rules.length;

      const newRule = ScrapingScriptRule(name: 'subtitle', type: ScrapingRuleType.attribute, selector: 'track', attribute: 'src');
      coordinator.addRule(newRule);
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.rules.length,
        equals(initialRulesCount + 1),
      );

      const modifiedRule = ScrapingScriptRule(name: 'subtitle', type: ScrapingRuleType.attribute, selector: 'track', attribute: 'srclang');
      coordinator.updateRule(initialRulesCount, modifiedRule);
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.rules[initialRulesCount].attribute,
        equals('srclang'),
      );

      coordinator.removeRule(initialRulesCount);
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.rules.length,
        equals(initialRulesCount),
      );
    });

    test('loads preset and executes current request updating history', () async {
      final coordinator = container.read(scrapingPlaygroundCoordinatorProvider.notifier);
      final jsonLdPreset = container.read(scrapingPlaygroundCoordinatorProvider).presets.firstWhere((p) => p.name.contains('JSON-LD'));

      coordinator.loadPreset(jsonLdPreset);
      expect(
        container.read(scrapingPlaygroundCoordinatorProvider).currentRequest.targetUrl,
        equals(jsonLdPreset.request.targetUrl),
      );

      await coordinator.executeCurrentRequest();

      final stateAfter = container.read(scrapingPlaygroundCoordinatorProvider);
      expect(stateAfter.currentResult, isNotNull);
      expect(stateAfter.currentResult?.status, equals(ScrapingExecutionStatus.completed));
      expect(stateAfter.history.length, equals(1));

      coordinator.clearResults();
      expect(container.read(scrapingPlaygroundCoordinatorProvider).currentResult, isNull);
    });
  });
}
