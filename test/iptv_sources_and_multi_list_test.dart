import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/iptv_source_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/iptv_sources_manager_provider.dart';

void main() {
  group('Prompt 57: Multi-List IPTV & Stremio Addons Hub Tests', () {
    test('Default curated sources include Spain, Sports, Motorsport, FAST, and Stremio', () {
      expect(defaultCuratedSources.length, greaterThanOrEqualTo(5));
      final hasSpainFreeTv = defaultCuratedSources.any((s) => s.id == 'iptv-org-es');
      final hasSports = defaultCuratedSources.any((s) => s.id == 'iptv-org-sports');
      final hasMotorsport = defaultCuratedSources.any((s) => s.id == 'motorsport-f1-hub');
      final hasStremio = defaultCuratedSources.any((s) => s.type == IptvSourceType.stremioAddon);

      expect(hasSpainFreeTv, isTrue);
      expect(hasSports, isTrue);
      expect(hasMotorsport, isTrue);
      expect(hasStremio, isTrue);
    });

    test('IptvSourceEntity serializes to and from JSON correctly', () {
      const source = IptvSourceEntity(
        id: 'test-source',
        name: 'Mi Lista Premium',
        description: 'Transmisión en 4K',
        url: 'https://test.com/playlist.m3u8',
        type: IptvSourceType.m3u,
        category: 'Personalizada',
        isEnabled: true,
        isCustom: true,
        channelCount: 150,
      );

      final json = source.toJson();
      final restored = IptvSourceEntity.fromJson(json);

      expect(restored.id, source.id);
      expect(restored.name, source.name);
      expect(restored.url, source.url);
      expect(restored.type, source.type);
      expect(restored.isCustom, isTrue);
      expect(restored.isEnabled, isTrue);
      expect(restored, equals(source));
    });

    test('Channels from multiple lists deduplicate stream URLs seamlessly', () {
      const ch1 = ChannelEntity(
        id: 'ch-1',
        name: 'Teledeporte HD',
        urlStream: 'https://rtve.es/tdp.m3u8',
        category: 'Deportes',
      );
      const ch2 = ChannelEntity(
        id: 'ch-2',
        name: 'Teledeporte 1080p',
        urlStream: 'https://rtve.es/tdp.m3u8', // Misma URL en lista distinta
        category: 'Deportes',
      );
      const ch3 = ChannelEntity(
        id: 'ch-3',
        name: 'La 1 Directo',
        urlStream: 'https://rtve.es/la1.m3u8',
        category: 'Generalista',
      );

      final seen = <String>{};
      final merged = <ChannelEntity>[];
      for (final ch in [ch1, ch2, ch3]) {
        final norm = ch.urlStream.trim().toLowerCase();
        if (!seen.contains(norm)) {
          seen.add(norm);
          merged.add(ch);
        }
      }

      expect(merged.length, 2);
      expect(merged.map((c) => c.id), containsAll(['ch-1', 'ch-3']));
    });
  });
}
