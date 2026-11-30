import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/data/repositories/scraping_sandbox_repository_impl.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_request.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_status.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_rule_type.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_script_rule.dart';
import 'package:iptv_stream_app/features/extensions/domain/repositories/scraping_sandbox_partition.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  group('Prompt 88: ScrapingSandboxRepository & Isolate Watchdog Tests', () {
    late MockDio mockDio;
    late ScrapingSandboxPartition repository;

    setUp(() {
      mockDio = MockDio();
      repository = ScrapingSandboxRepositoryImpl(dio: mockDio);
    });

    test('executes scraping in an isolated worker partition with custom HTML', () async {
      const html = '''
        <html>
          <body>
            <span class="channel-name">Sky Sports F1</span>
            <a class="stream-source" href="https://stream.provider/f1.m3u8">Watch Live</a>
          </body>
        </html>
      ''';

      final request = ScrapingExecutionRequest(
        targetUrl: 'https://iptv-guide.tv/f1',
        customHtmlPayload: html,
        rules: const [
          ScrapingScriptRule(name: 'channel', type: ScrapingRuleType.htmlCss, selector: '.channel-name'),
          ScrapingScriptRule(name: 'url', type: ScrapingRuleType.attribute, selector: '.stream-source', attribute: 'href'),
        ],
      );

      final result = await repository.executeScraping(request);

      expect(result.status, equals(ScrapingExecutionStatus.completed));
      expect(result.extractedRecords.length, equals(1));
      expect(result.extractedRecords.first['channel'], equals('Sky Sports F1'));
      expect(result.extractedRecords.first['url'], equals('https://stream.provider/f1.m3u8'));
      expect(result.executionTimeMs, greaterThanOrEqualTo(0));
      expect(result.logs, isNotEmpty);
    });

    test('preemptively terminates isolate when execution exceeds watchdog timeout', () async {
      // Craft a regex with catastrophic backtracking or an infinite simulation to trigger watchdog timeout
      // using a tiny timeout like 50ms (or repository timeout override for test)
      final request = ScrapingExecutionRequest(
        targetUrl: 'https://example.com/slow',
        customHtmlPayload: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa!',
        timeout: const Duration(milliseconds: 100),
        rules: const [
          // Exponential backtracking regex (a+)+$ against 'aaaaaaaa...!'
          ScrapingScriptRule(
            name: 'evilRegex',
            type: ScrapingRuleType.regex,
            regexPattern: r'^(a+)+$',
          ),
        ],
      );

      final stopwatch = Stopwatch()..start();
      final result = await repository.executeScraping(request);
      stopwatch.stop();

      expect(result.status, equals(ScrapingExecutionStatus.timeoutKilled));
      expect(result.errorMessage, contains('timeout'));
      expect(result.logs, anyElement(contains('WATCHDOG')));
      // Watchdog should have killed the isolate near 100ms, not hung indefinitely
      expect(stopwatch.elapsedMilliseconds, lessThan(3500));
    });

    test('blocks SSRF attack to internal network before touching network or isolate', () async {
      final request = ScrapingExecutionRequest(
        targetUrl: 'http://192.168.1.1/admin/config.xml',
        rules: const [ScrapingScriptRule(name: 'data', type: ScrapingRuleType.htmlCss)],
      );

      final result = await repository.executeScraping(request);

      expect(result.status, equals(ScrapingExecutionStatus.blockedSsrf));
      expect(result.errorMessage, contains('SSRF'));
      verifyZeroInteractions(mockDio);
    });

    test('fetches HTML over network when customHtmlPayload is null and URL is safe', () async {
      const targetUrl = 'https://public-web.tv/stream';
      when(() => mockDio.get<String>(
            targetUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response<String>(
            data: '<div class="title">HBO Live</div>',
            statusCode: 200,
            requestOptions: RequestOptions(path: targetUrl),
          ));

      final request = ScrapingExecutionRequest(
        targetUrl: targetUrl,
        rules: const [
          ScrapingScriptRule(name: 'title', type: ScrapingRuleType.htmlCss, selector: '.title'),
        ],
      );

      final result = await repository.executeScraping(request);

      expect(result.status, equals(ScrapingExecutionStatus.completed));
      expect(result.extractedRecords.first['title'], equals('HBO Live'));
      verify(() => mockDio.get<String>(targetUrl, options: any(named: 'options'))).called(1);
    });
  });
}
