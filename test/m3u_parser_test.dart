import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/data/datasources/m3u_parser.dart';

void main() {
  group('M3uParser Tests', () {
    test('parses standard EXTINF with tvg-logo and group-title', () {
      const sampleM3u = '''#EXTM3U
#EXTINF:-1 tvg-id="la1.es" tvg-name="La 1 HD" tvg-logo="https://example.com/la1.png" group-title="General",La 1 HD
https://example.com/live/la1.m3u8
#EXTINF:-1 tvg-id="teledeporte" tvg-logo="https://example.com/tdp.png" group-title="Deportes",Teledeporte
https://example.com/live/tdp.m3u8
''';

      final channels = M3uParser.parse(sampleM3u);

      expect(channels.length, 2);

      // Primer canal
      expect(channels[0].name, 'La 1 HD');
      expect(channels[0].urlStream, 'https://example.com/live/la1.m3u8');
      expect(channels[0].urlLogo, 'https://example.com/la1.png');
      expect(channels[0].category, 'General');
      expect(channels[0].epgId, 'la1.es');

      // Segundo canal
      expect(channels[1].name, 'Teledeporte');
      expect(channels[1].urlStream, 'https://example.com/live/tdp.m3u8');
      expect(channels[1].urlLogo, 'https://example.com/tdp.png');
      expect(channels[1].category, 'Deportes');
    });

    test('parses EXTGRP directive and custom user-agent headers', () {
      const sampleM3u = '''#EXTM3U
#EXTINF:-1 tvg-name="Canal Cine" tvg-logo="https://example.com/cine.png",Cine Premium
#EXTGRP:Peliculas
#EXTVLCOPT:http-user-agent=CustomPlayer/1.0
#EXTVLCOPT:http-referrer=https://stream.com/
https://example.com/live/cine.m3u8
''';

      final channels = M3uParser.parse(sampleM3u);

      expect(channels.length, 1);
      final channel = channels.first;
      expect(channel.name, 'Cine Premium');
      expect(channel.category, 'Peliculas');
      expect(channel.httpHeaders['User-Agent'], 'CustomPlayer/1.0');
      expect(channel.httpHeaders['Referer'], 'https://stream.com/');
      expect(channel.urlStream, 'https://example.com/live/cine.m3u8');
    });

    test('handles empty or malformed input safely', () {
      expect(M3uParser.parse(''), isEmpty);
      expect(M3uParser.parse('#EXTM3U\n#Just comments\n\n'), isEmpty);
    });
  });
}
