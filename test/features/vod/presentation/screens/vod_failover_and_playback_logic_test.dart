import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/vod/data/services/ad_shield_engine.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/server_health_record.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_server_circuit_breaker.dart';

class MockCircuitBreakerListener extends Mock {
  void call(Map<String, ServerHealthRecord>? previous, Map<String, ServerHealthRecord> next);
}

void main() {
  group('VOD Failover & Circuit Breaker Coordination Tests', () {
    late ProviderContainer container;
    late MockCircuitBreakerListener listener;
    late AdShieldEngine adShield;

    setUp(() {
      container = ProviderContainer();
      listener = MockCircuitBreakerListener();
      adShield = AdShieldEngine();

      container.listen(
        vodServerCircuitBreakerProvider,
        listener.call,
        fireImmediately: true,
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('failover cycle trips circuit breaker on 2nd failure and moves server to tail', () {
      final notifier = container.read(vodServerCircuitBreakerProvider.notifier);
      final rawServers = [
        {'shortName': 'VidLink Pro', 'url': 'https://vidlink.pro/test'},
        {'shortName': 'AutoEmbed Fast', 'url': 'https://autoembed.me/test'},
        {'shortName': 'VidPrime', 'url': 'https://vidprime.top/test'},
      ];

      // Initial state: server queue unchanged
      var prioritized = notifier.prioritizeServers(rawServers);
      expect(prioritized.first['shortName'], 'VidLink Pro');

      // 1st failure on VidLink Pro (e.g. timeout after 8s)
      notifier.recordFailure('VidLink Pro');
      expect(notifier.isServerCircuitOpen('VidLink Pro'), isFalse);
      prioritized = notifier.prioritizeServers(rawServers);
      expect(prioritized.first['shortName'], 'VidLink Pro');

      // 2nd consecutive failure on VidLink Pro (circuit breaker opens)
      notifier.recordFailure('VidLink Pro');
      expect(notifier.isServerCircuitOpen('VidLink Pro'), isTrue);

      // Verify that failover queue automatically deprioritizes VidLink Pro for 15 min
      prioritized = notifier.prioritizeServers(rawServers);
      expect(prioritized.first['shortName'], 'AutoEmbed Fast');
      expect(prioritized[1]['shortName'], 'VidPrime');
      expect(prioritized.last['shortName'], 'VidLink Pro');

      // Verify mock listener captured the transitions
      verify(() => listener.call(any(), any())).called(greaterThanOrEqualTo(3));
    });

    test('successful playback clears circuit breaker and restores server priority', () {
      final notifier = container.read(vodServerCircuitBreakerProvider.notifier);
      final rawServers = [
        {'shortName': 'VidLink Pro', 'url': 'https://vidlink.pro/test'},
        {'shortName': 'AutoEmbed Fast', 'url': 'https://autoembed.me/test'},
      ];

      // Trip circuit
      notifier.recordFailure('VidLink Pro');
      notifier.recordFailure('VidLink Pro');
      expect(notifier.isServerCircuitOpen('VidLink Pro'), isTrue);

      // On video ready or HLS sniffed, success is recorded
      notifier.recordSuccess('VidLink Pro');
      expect(notifier.isServerCircuitOpen('VidLink Pro'), isFalse);

      final prioritized = notifier.prioritizeServers(rawServers);
      expect(prioritized.first['shortName'], 'VidLink Pro');
    });

    test('HLS stream validation distinguishes valid media manifests from ad trackers', () {
      const validHls1 = 'https://stream.provider.com/live/master.m3u8';
      const validHls2 = 'https://cdn.movies.net/hls/video_1080p.m3u8?token=xyz';
      const adUrl1 = 'https://adsterra.com/track.m3u8';
      const adUrl2 = 'https://doubleclick.net/ad.m3u8';
      const nonHls = 'https://provider.com/movie/watch';

      bool isRealHls(String url) {
        final lower = url.toLowerCase();
        if (!lower.contains('.m3u8')) return false;
        if (adShield.isBlockedDomain(url)) return false;
        const adKeywords = ['adsterra', 'doubleclick', 'clickadu'];
        final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
        if (adKeywords.any((k) => host.contains(k))) return false;
        return true;
      }

      expect(isRealHls(validHls1), isTrue);
      expect(isRealHls(validHls2), isTrue);
      expect(isRealHls(adUrl1), isFalse);
      expect(isRealHls(adUrl2), isFalse);
      expect(isRealHls(nonHls), isFalse);
    });

    test('AdShield scripts implement all required iOS WebKit security and failover contracts', () {
      // 1. Preload script overrides window.open and neutralizes target=_blank
      final preload = adShield.generatePreloadShieldScript();
      expect(preload, contains('window.open = function()'));
      expect(preload, contains("target.setAttribute('target', '_self')"));
      expect(preload, contains('beforeunload'));

      // 2. Anti-clickjacking script contains MutationObserver and transparent overlay detection
      final antiClickjack = adShield.generateAntiClickjackingScript();
      expect(antiClickjack, contains('MutationObserver'));
      expect(antiClickjack, contains('zIndex'));
      expect(antiClickjack, contains('opacity'));

      // 3. Health watchdog script detects video.readyState >= 2 and bot interstitial
      final watchdog = adShield.generateHealthWatchdogScript();
      expect(watchdog, contains('readyState >= 2'));
      expect(watchdog, contains('FlutterVideoReady'));
      expect(watchdog, contains('FlutterBotDetected'));

      // 4. HLS sniffer hooks fetch, XHR and video.src
      final hlsSniffer = adShield.generateHlsSnifferScript();
      expect(hlsSniffer, contains('.m3u8'));
      expect(hlsSniffer, contains('FlutterHlsSniffer'));
      expect(hlsSniffer, contains('window.fetch'));
      expect(hlsSniffer, contains('XMLHttpRequest.prototype.open'));

      // 5. Native WKContentRuleList is valid JSON with trigger and action
      final jsonRules = adShield.generateWKContentRuleListJson();
      final decoded = jsonDecode(jsonRules) as List<dynamic>;
      expect(decoded, isNotEmpty);
      final firstRule = decoded.first as Map<String, dynamic>;
      expect(firstRule['trigger'], isNotNull);
      expect(firstRule['action'], isNotNull);
      expect(firstRule['action']['type'], 'block');
    });
  });
}
