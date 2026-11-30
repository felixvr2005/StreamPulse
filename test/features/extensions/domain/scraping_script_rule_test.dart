import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_request.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_result.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_status.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_rule_type.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_script_rule.dart';

void main() {
  group('Prompt 88: Domain Entities & Value Objects Tests', () {
    group('ScrapingExecutionStatus enum', () {
      test('contains all required lifecycle and failure states', () {
        expect(ScrapingExecutionStatus.values, containsAll([
          ScrapingExecutionStatus.idle,
          ScrapingExecutionStatus.running,
          ScrapingExecutionStatus.completed,
          ScrapingExecutionStatus.timeoutKilled,
          ScrapingExecutionStatus.memoryLimitExceeded,
          ScrapingExecutionStatus.blockedSsrf,
          ScrapingExecutionStatus.executionError,
        ]));
      });

      test('status helpers accurately reflect outcome category and localized label', () {
        expect(ScrapingExecutionStatus.completed.isSuccess, isTrue);
        expect(ScrapingExecutionStatus.idle.isSuccess, isFalse);

        expect(ScrapingExecutionStatus.timeoutKilled.isKilled, isTrue);
        expect(ScrapingExecutionStatus.memoryLimitExceeded.isKilled, isTrue);
        expect(ScrapingExecutionStatus.completed.isKilled, isFalse);

        expect(ScrapingExecutionStatus.blockedSsrf.isError, isTrue);
        expect(ScrapingExecutionStatus.executionError.isError, isTrue);
        expect(ScrapingExecutionStatus.completed.isError, isFalse);

        for (final status in ScrapingExecutionStatus.values) {
          expect(status.label, isNotEmpty);
        }
      });
    });

    group('ScrapingRuleType enum', () {
      test('provides meaningful labels for all supported rule extraction strategies', () {
        for (final type in ScrapingRuleType.values) {
          expect(type.label, isNotEmpty);
        }
      });
    });

    group('ScrapingScriptRule entity', () {
      test('creates immutable instance with all fields intact', () {
        const rule = ScrapingScriptRule(
          name: 'streamUrl',
          type: ScrapingRuleType.regex,
          selector: 'source[type="video/mp4"]',
          regexPattern: r'src="([^"]+)"',
          attribute: 'src',
          defaultValue: 'https://fallback.com/video.mp4',
          flags: ['caseInsensitive'],
        );

        expect(rule.name, equals('streamUrl'));
        expect(rule.type, equals(ScrapingRuleType.regex));
        expect(rule.selector, equals('source[type="video/mp4"]'));
        expect(rule.regexPattern, equals(r'src="([^"]+)"'));
        expect(rule.attribute, equals('src'));
        expect(rule.defaultValue, equals('https://fallback.com/video.mp4'));
        expect(rule.flags, equals(['caseInsensitive']));
      });

      test('copyWith creates a distinct modified copy without mutating original', () {
        const original = ScrapingScriptRule(
          name: 'title',
          type: ScrapingRuleType.htmlCss,
          selector: 'h1.title',
        );

        final updated = original.copyWith(
          name: 'headline',
          attribute: 'text',
        );

        expect(updated.name, equals('headline'));
        expect(updated.type, equals(ScrapingRuleType.htmlCss));
        expect(updated.selector, equals('h1.title'));
        expect(updated.attribute, equals('text'));
        expect(original.name, equals('title'));
        expect(original.attribute, isNull);
      });

      test('toJson and fromJson maintain data integrity across all rule types', () {
        const rule = ScrapingScriptRule(
          name: 'movieMetadata',
          type: ScrapingRuleType.jsonLd,
          selector: 'Movie',
          attribute: 'description',
          flags: ['dotAll', 'multiline'],
        );

        final json = rule.toJson();
        final deserialized = ScrapingScriptRule.fromJson(json);

        expect(deserialized, equals(rule));
        expect(deserialized.flags, containsAll(['dotAll', 'multiline']));
      });

      test('equality and hashCode verify value equivalence', () {
        const rule1 = ScrapingScriptRule(name: 'thumb', type: ScrapingRuleType.attribute);
        const rule2 = ScrapingScriptRule(name: 'thumb', type: ScrapingRuleType.attribute);
        const rule3 = ScrapingScriptRule(name: 'thumb', type: ScrapingRuleType.regex);

        expect(rule1, equals(rule2));
        expect(rule1.hashCode, equals(rule2.hashCode));
        expect(rule1, isNot(equals(rule3)));
      });
    });

    group('ScrapingExecutionRequest entity', () {
      test('applies sensible defaults for timeout and memory threshold', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://example.com/stream',
          rules: const [ScrapingScriptRule(name: 'source', type: ScrapingRuleType.htmlCss)],
        );

        expect(request.timeout, equals(const Duration(seconds: 5)));
        expect(request.maxMemoryBytes, equals(2 * 1024 * 1024));
        expect(request.customHtmlPayload, isNull);
      });

      test('clamps timeout to maximum 10 seconds and fallback for non-positive duration', () {
        final excessiveTimeoutRequest = ScrapingExecutionRequest(
          targetUrl: 'https://example.com/huge',
          timeout: const Duration(seconds: 45),
        );
        expect(excessiveTimeoutRequest.timeout, equals(const Duration(seconds: 10)));

        final zeroTimeoutRequest = ScrapingExecutionRequest(
          targetUrl: 'https://example.com/zero',
          timeout: Duration.zero,
        );
        expect(zeroTimeoutRequest.timeout, equals(const Duration(seconds: 5)));
      });

      test('toJson and fromJson support full request serialization', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://test.tv/live',
          rules: const [
            ScrapingScriptRule(name: 'channel', type: ScrapingRuleType.htmlCss, selector: '.name'),
          ],
          customHtmlPayload: '<html><body><div class="name">Sports 1</div></body></html>',
          timeout: const Duration(seconds: 8),
          maxMemoryBytes: 4 * 1024 * 1024,
        );

        final json = request.toJson();
        final restored = ScrapingExecutionRequest.fromJson(json);

        expect(restored, equals(request));
        expect(restored.rules.first.name, equals('channel'));
        expect(restored.customHtmlPayload, contains('Sports 1'));

        final modified = request.copyWith(targetUrl: 'https://other.tv');
        expect(modified.targetUrl, equals('https://other.tv'));
        expect(modified.rules, equals(request.rules));
        expect(request.toString(), contains('https://test.tv/live'));
      });
    });

    group('ScrapingExecutionResult entity', () {
      test('constructs valid result and factory helpers', () {
        final idle = ScrapingExecutionResult.idle();
        expect(idle.status, equals(ScrapingExecutionStatus.idle));
        expect(idle.extractedRecords, isEmpty);
        expect(idle.logs, isEmpty);

        const completed = ScrapingExecutionResult(
          status: ScrapingExecutionStatus.completed,
          extractedRecords: [
            {'title': 'Big Buck Bunny', 'url': 'https://test.com/bbb.mp4'},
          ],
          logs: ['[INFO] Execution started', '[INFO] Found 1 record'],
          executionTimeMs: 42,
          memoryEstimateBytes: 15360,
          rawOutputPreview: '<html>...</html>',
        );

        expect(completed.status, equals(ScrapingExecutionStatus.completed));
        expect(completed.extractedRecords.length, equals(1));
        expect(completed.executionTimeMs, equals(42));
        expect(completed.memoryEstimateBytes, equals(15360));
        expect(completed.errorMessage, isNull);

        final updated = completed.copyWith(
          status: ScrapingExecutionStatus.executionError,
          errorMessage: 'An error occurred',
        );
        expect(updated.status, equals(ScrapingExecutionStatus.executionError));
        expect(updated.errorMessage, equals('An error occurred'));
        expect(completed.toString(), contains('42ms'));
      });

      test('serializes and deserializes result to json with exact roundtrip fidelity', () {
        const result = ScrapingExecutionResult(
          status: ScrapingExecutionStatus.timeoutKilled,
          extractedRecords: [],
          logs: ['[WATCHDOG] Execution timeout killed after 5000ms'],
          executionTimeMs: 5002,
          memoryEstimateBytes: 2048,
          errorMessage: 'Script execution exceeded allocated timeout.',
        );

        final json = result.toJson();
        final fromJson = ScrapingExecutionResult.fromJson(json);

        expect(fromJson, equals(result));
        expect(fromJson.status, equals(ScrapingExecutionStatus.timeoutKilled));
        expect(fromJson.errorMessage, equals('Script execution exceeded allocated timeout.'));
      });
    });
  });
}
