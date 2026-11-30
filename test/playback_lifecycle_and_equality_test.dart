import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/network/header_profile.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';

void main() {
  group('Prompt 56: StreamSource Value Equality & Playback Lifecycle Tests', () {
    test('StreamSource implements value equality and identical hash codes', () {
      const source1 = StreamSource(
        label: 'Servidor 1 HD',
        url: 'https://content.jwplatform.com/manifests/vM7nH0Kl.m3u8',
        headerProfile: HeaderProfile.standard,
      );

      const source2 = StreamSource(
        label: 'Servidor 1 HD',
        url: 'https://content.jwplatform.com/manifests/vM7nH0Kl.m3u8',
        headerProfile: HeaderProfile.standard,
      );

      const source3 = StreamSource(
        label: 'Servidor Respaldo',
        url: 'https://test.com/backup.m3u8',
        headerProfile: HeaderProfile.smartTv,
      );

      expect(source1, equals(source2));
      expect(source1.hashCode, equals(source2.hashCode));
      expect(source1, isNot(equals(source3)));
    });

    test('StreamSource copyWith updates properties correctly while keeping equality', () {
      const source = StreamSource(
        label: 'Directo F1',
        url: 'https://f1.test.com/live.m3u8',
      );

      final copy = source.copyWith(label: 'Fórmula 1 HD');
      expect(copy.label, 'Fórmula 1 HD');
      expect(copy.url, source.url);
      expect(copy.headerProfile, source.headerProfile);

      final identicalCopy = source.copyWith();
      expect(identicalCopy, equals(source));
    });
  });
}
