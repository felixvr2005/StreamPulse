import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/data/engine/isolated_scraping_engine.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_request.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_execution_status.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_rule_type.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/scraping_script_rule.dart';

void main() {
  group('Prompt 88: IsolatedScrapingEngine & Anti-SSRF Tests', () {
    late IsolatedScrapingEngine engine;

    setUp(() {
      engine = const IsolatedScrapingEngine();
    });

    group('Anti-SSRF Protection & URL Validation', () {
      test('blocks RFC 1918 private IPv4 subnets', () {
        // 10.0.0.0/8
        expect(engine.isSsrfSafe('http://10.0.0.1/admin'), isFalse);
        expect(engine.isSsrfSafe('http://10.254.0.1:8080/metrics'), isFalse);

        // 172.16.0.0/12 (172.16.0.0 - 172.31.255.255)
        expect(engine.isSsrfSafe('http://172.16.0.1/'), isFalse);
        expect(engine.isSsrfSafe('http://172.24.50.1/api'), isFalse);
        expect(engine.isSsrfSafe('http://172.31.255.255/internal'), isFalse);

        // 192.168.0.0/16
        expect(engine.isSsrfSafe('http://192.168.1.1/router'), isFalse);
        expect(engine.isSsrfSafe('http://192.168.100.20:9000/'), isFalse);
      });

      test('blocks loopback, zero-network, link-local and cloud metadata addresses', () {
        expect(engine.isSsrfSafe('http://127.0.0.1:8000/secret'), isFalse);
        expect(engine.isSsrfSafe('http://127.100.0.1/'), isFalse);
        expect(engine.isSsrfSafe('http://localhost:5000/env'), isFalse);
        expect(engine.isSsrfSafe('http://0.0.0.0:80/'), isFalse);
        expect(engine.isSsrfSafe('http://169.254.169.254/latest/meta-data'), isFalse);
        expect(engine.isSsrfSafe('http://[::1]:8080/'), isFalse);
        expect(engine.isSsrfSafe('http://[::]:8080/'), isFalse);
        expect(engine.isSsrfSafe('http://[fc00::1]:8080/internal'), isFalse);
        expect(engine.isSsrfSafe('http://[fd12:3456::1]/'), isFalse);
        expect(engine.isSsrfSafe('http://[::ffff:127.0.0.1]/'), isFalse);
        expect(engine.isSsrfSafe('http://2130706433/'), isFalse); // Alternate integer IP notation
        expect(engine.isSsrfSafe('http://0x7f000001/'), isFalse); // Alternate hex notation
      });

      test('blocks non-HTTP/HTTPS protocols and file paths', () {
        expect(engine.isSsrfSafe('file:///etc/passwd'), isFalse);
        expect(engine.isSsrfSafe('gopher://127.0.0.1:70/_'), isFalse);
        expect(engine.isSsrfSafe('ftp://192.168.1.1/data'), isFalse);
        expect(engine.isSsrfSafe('javascript:alert(1)'), isFalse);
      });

      test('permits legitimate public web domains and public IP addresses', () {
        expect(engine.isSsrfSafe('https://example.com/stream.m3u8'), isTrue);
        expect(engine.isSsrfSafe('https://cdn.videoservice.net/hls/live.mp4'), isTrue);
        expect(engine.isSsrfSafe('http://93.184.216.34/index.html'), isTrue);
        // Outside 172.16.0.0/12
        expect(engine.isSsrfSafe('http://172.15.255.255/public'), isTrue);
        expect(engine.isSsrfSafe('http://172.32.0.1/public'), isTrue);
      });
    });

    group('JSON-LD Extraction', () {
      const htmlWithJsonLd = '''
        <!DOCTYPE html>
        <html>
          <head>
            <script type="application/ld+json">
            {
              "@context": "https://schema.org",
              "@type": "Movie",
              "name": "Interstellar",
              "director": "Christopher Nolan",
              "duration": "PT169M",
              "trailer": "https://video.cdn.com/trailer.mp4"
            }
            </script>
          </head>
          <body>
            <h1>Watch Interstellar</h1>
          </body>
        </html>
      ''';

      test('extracts metadata fields from JSON-LD schema block', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://movies.tv/interstellar',
          customHtmlPayload: htmlWithJsonLd,
          rules: const [
            ScrapingScriptRule(name: 'title', type: ScrapingRuleType.jsonLd, attribute: 'name'),
            ScrapingScriptRule(name: 'director', type: ScrapingRuleType.jsonLd, attribute: 'director'),
            ScrapingScriptRule(name: 'trailerUrl', type: ScrapingRuleType.jsonLd, attribute: 'trailer'),
          ],
        );

        final result = engine.execute(request);

        expect(result.status, equals(ScrapingExecutionStatus.completed));
        expect(result.extractedRecords.length, equals(1));
        final record = result.extractedRecords.first;
        expect(record['title'], equals('Interstellar'));
        expect(record['director'], equals('Christopher Nolan'));
        expect(record['trailerUrl'], equals('https://video.cdn.com/trailer.mp4'));
        expect(result.logs, anyElement(contains('JSON-LD')));
      });
    });

    group('HTML CSS & Attribute Extraction', () {
      const htmlPage = '''
        <div id="player-container">
          <meta property="og:title" content="Live Champions Final" />
          <h1 class="stream-title">Real Madrid vs Dortmund</h1>
          <video id="main-video" poster="https://img.cdn/thumb.jpg">
            <source src="https://streams.live.com/master.m3u8" type="application/x-mpegURL">
            <source src="https://streams.live.com/fallback.mp4" type="video/mp4">
          </video>
          <a class="download-link" href="https://dl.cdn/match.mkv">Download</a>
        </div>
      ''';

      test('extracts attributes from elements using CSS/Tag selectors', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://stream.sports/match',
          customHtmlPayload: htmlPage,
          rules: const [
            ScrapingScriptRule(
              name: 'poster',
              type: ScrapingRuleType.attribute,
              selector: 'video#main-video',
              attribute: 'poster',
            ),
            ScrapingScriptRule(
              name: 'hlsUrl',
              type: ScrapingRuleType.attribute,
              selector: 'source',
              attribute: 'src',
            ),
            ScrapingScriptRule(
              name: 'ogTitle',
              type: ScrapingRuleType.attribute,
              selector: 'meta[property="og:title"]',
              attribute: 'content',
            ),
            ScrapingScriptRule(
              name: 'headline',
              type: ScrapingRuleType.htmlCss,
              selector: 'h1.stream-title',
            ),
          ],
        );

        final result = engine.execute(request);

        expect(result.status, equals(ScrapingExecutionStatus.completed));
        expect(result.extractedRecords.length, equals(1));
        final record = result.extractedRecords.first;
        expect(record['poster'], equals('https://img.cdn/thumb.jpg'));
        expect(record['hlsUrl'], equals('https://streams.live.com/master.m3u8'));
        expect(record['ogTitle'], equals('Live Champions Final'));
        expect(record['headline'], equals('Real Madrid vs Dortmund'));
      });
    });

    group('Regex Extraction', () {
      const scriptPayload = '''
        <script>
          window.__STREAM_CONFIG__ = {
            "token": "tok_xyz98765",
            "stream": "https://secure-live.tv/stream/ch1.m3u8?auth=123"
          };
        </script>
      ''';

      test('extracts capture groups with flags support', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://secure-live.tv/watch',
          customHtmlPayload: scriptPayload,
          rules: const [
            ScrapingScriptRule(
              name: 'streamUrl',
              type: ScrapingRuleType.regex,
              regexPattern: r'"stream":\s*"([^"]+)"',
            ),
            ScrapingScriptRule(
              name: 'authToken',
              type: ScrapingRuleType.regex,
              regexPattern: r'"token":\s*"([^"]+)"',
              flags: ['caseInsensitive'],
            ),
          ],
        );

        final result = engine.execute(request);

        expect(result.status, equals(ScrapingExecutionStatus.completed));
        final record = result.extractedRecords.first;
        expect(record['streamUrl'], equals('https://secure-live.tv/stream/ch1.m3u8?auth=123'));
        expect(record['authToken'], equals('tok_xyz98765'));
      });
    });

    group('Memory Safety & SSRF Enforcement in Execution', () {
      test('immediately marks result as blockedSsrf when targetUrl is SSRF unsafe', () {
        final request = ScrapingExecutionRequest(
          targetUrl: 'http://169.254.169.254/latest/meta-data',
          rules: const [ScrapingScriptRule(name: 'data', type: ScrapingRuleType.regex, regexPattern: r'.*')],
        );

        final result = engine.execute(request);

        expect(result.status, equals(ScrapingExecutionStatus.blockedSsrf));
        expect(result.errorMessage, contains('SSRF'));
        expect(result.extractedRecords, isEmpty);
      });

      test('detects when payload or processing exceeds maxMemoryBytes and returns memoryLimitExceeded', () {
        // Create an excessive payload that exceeds a small memory limit (e.g. 50 KB)
        final hugeHtml = '<div>${'A' * (100 * 1024)}</div>';
        final request = ScrapingExecutionRequest(
          targetUrl: 'https://example.com/large',
          customHtmlPayload: hugeHtml,
          maxMemoryBytes: 50 * 1024, // 50 KB limit
          rules: const [ScrapingScriptRule(name: 'content', type: ScrapingRuleType.htmlCss, selector: 'div')],
        );

        final result = engine.execute(request);

        expect(result.status, equals(ScrapingExecutionStatus.memoryLimitExceeded));
        expect(result.errorMessage, contains('Memory limit'));
      });
    });
  });
}
