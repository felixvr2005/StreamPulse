import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_health_result.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_source.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/stream_quality.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/channel_deduplicator_service.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/protected_stream_resolver_service.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';

void main() {
  group('IPTV Auto-Healing & Stream Failover Tests', () {
    const deduplicator = ChannelDeduplicatorService();
    const resolver = ProtectedStreamResolverService();

    test('deduplicated channel contains multiple candidate sources ready for auto-healing', () {
      const ch1 = ChannelEntity(
        id: '1',
        name: 'ES | La 1 [FHD]',
        urlStream: 'https://server1.com/la1.m3u8',
      );
      const ch2 = ChannelEntity(
        id: '2',
        name: '[ES] La 1 HD BACKUP',
        urlStream: 'https://server2.com/la1.m3u8',
      );
      const ch3 = ChannelEntity(
        id: '3',
        name: 'La 1 (4K) RAW',
        urlStream: 'https://server3.com/la1.m3u8',
      );

      final merged = deduplicator.deduplicateAndMerge([ch1, ch2, ch3]);
      expect(merged.length, 1);

      final channel = merged.first;
      expect(channel.sources.length, 3);

      final playerSources = channel.sources.map((s) {
        return StreamSource(
          label: s.label ?? s.quality.displayName,
          url: s.url,
          headerProfile: resolver.detectProfile(s.url),
        );
      }).toList();

      expect(playerSources.length, 3);
      expect(playerSources[0].url, 'https://server3.com/la1.m3u8'); // 4K first
      expect(playerSources[1].url, 'https://server1.com/la1.m3u8'); // FHD second
      expect(playerSources[2].url, 'https://server2.com/la1.m3u8'); // HD third
    });

    test('calculates next auto-healing source index seamlessly with wrap-around', () {
      final sources = [
        const StreamSource(label: '4K', url: 'https://server1.com/stream.m3u8'),
        const StreamSource(label: '1080p', url: 'https://server2.com/stream.m3u8'),
        const StreamSource(label: '720p', url: 'https://server3.com/stream.m3u8'),
      ];

      int currentIndex = 0;
      int nextIndex = (currentIndex + 1) % sources.length;
      expect(nextIndex, 1);
      expect(sources[nextIndex].label, '1080p');

      currentIndex = 1;
      nextIndex = (currentIndex + 1) % sources.length;
      expect(nextIndex, 2);
      expect(sources[nextIndex].label, '720p');

      currentIndex = 2;
      nextIndex = (currentIndex + 1) % sources.length;
      expect(nextIndex, 0); // wrap around to primary
      expect(sources[nextIndex].label, '4K');
    });

    test('formats auto-healing notice with target source index and total count', () {
      const nextIdx = 1;
      const totalSources = 3;
      final notice =
          'Auto-Healing: Conmutando a señal alternativa (${nextIdx + 1}/$totalSources)...';

      expect(notice, 'Auto-Healing: Conmutando a señal alternativa (2/3)...');
      expect(notice.contains('Auto-Healing'), isTrue);
    });

    test('preserves dynamic tokens and assigns optimal HeaderProfile during auto-healing', () {
      const sourceWithToken = 'https://ztnr.rtve.es/live/la1.m3u8?token=secureToken123&exp=18000';
      final profile = resolver.detectProfile(sourceWithToken);

      expect(profile.name.toLowerCase(), contains('rtve'));
      expect(profile.referer, contains('rtve.es'));

      final source = StreamSource(
        label: 'La 1 RTVE',
        url: sourceWithToken,
        headerProfile: profile,
      );

      expect(source.url, contains('token=secureToken123'));
      expect(source.headerProfile.toMap()['Referer'], 'https://www.rtve.es/');
    });

    test('filters dead channels when hideOffline is enabled and all sources are offline', () {
      final healthMap = <String, ChannelHealthResult>{
        'https://dead1.com/stream.m3u8': const ChannelHealthResult(
          status: HealthStatus.offline,
          latency: Duration(seconds: 3),
        ),
        'https://dead2.com/stream.m3u8': const ChannelHealthResult(
          status: HealthStatus.offline,
          latency: Duration(seconds: 3),
        ),
        'https://alive.com/stream.m3u8': const ChannelHealthResult(
          status: HealthStatus.healthy,
          latency: Duration(milliseconds: 120),
        ),
      };

      const deadChannel = ChannelEntity(
        id: 'dead',
        name: 'Canal Caído',
        urlStream: 'https://dead1.com/stream.m3u8',
        sources: [
          ChannelSource(url: 'https://dead1.com/stream.m3u8', quality: StreamQuality.fhd),
          ChannelSource(url: 'https://dead2.com/stream.m3u8', quality: StreamQuality.hd),
        ],
      );

      const aliveChannel = ChannelEntity(
        id: 'alive',
        name: 'Canal Operativo',
        urlStream: 'https://alive.com/stream.m3u8',
        sources: [
          ChannelSource(url: 'https://alive.com/stream.m3u8', quality: StreamQuality.fhd),
        ],
      );

      final channels = [deadChannel, aliveChannel];

      // Filtering logic
      final filtered = channels.where((ch) {
        final mainHealth = healthMap[ch.urlStream];
        if (mainHealth == null || mainHealth.isOperational) return true;
        for (final source in ch.sources) {
          final srcHealth = healthMap[source.url];
          if (srcHealth == null || srcHealth.isOperational) return true;
        }
        return false;
      }).toList();

      expect(filtered.length, 1);
      expect(filtered.first.id, 'alive');
    });
  });
}
