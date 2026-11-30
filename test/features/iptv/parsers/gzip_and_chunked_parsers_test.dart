import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/iptv/data/datasources/parsers/chunked_m3u_parser.dart';
import 'package:iptv_stream_app/features/iptv/data/datasources/parsers/chunked_xmltv_parser.dart';
import 'package:iptv_stream_app/features/iptv/data/datasources/parsers/gzip_archive_helper.dart';
import 'package:iptv_stream_app/features/iptv/data/datasources/parsers/iptv_isolate_runner.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/epg_programme_entity.dart';

void main() {
  group('GzipArchiveHelper Tests', () {
    test('detects GZIP magic bytes correctly', () {
      final gzipHeader = [0x1F, 0x8B, 0x08, 0x00];
      final plainHeader = [0x23, 0x45, 0x58, 0x54]; // '#EXT'

      expect(GzipArchiveHelper.isGzip(gzipHeader), isTrue);
      expect(GzipArchiveHelper.isGzip(plainHeader), isFalse);
      expect(GzipArchiveHelper.isGzip([]), isFalse);
      expect(GzipArchiveHelper.isGzip([0x1F]), isFalse);
    });

    test('compresses with GZipCodec and successfully decompresses', () {
      const originalText = '#EXTM3U\n#EXTINF:-1,Channel 1\nhttp://stream1';
      final compressed = gzip.encode(utf8.encode(originalText));

      expect(GzipArchiveHelper.isGzip(compressed), isTrue);

      final decompressedBytes = GzipArchiveHelper.decompressBytes(compressed);
      expect(utf8.decode(decompressedBytes), equals(originalText));

      final decompressedString = GzipArchiveHelper.decodeToString(compressed);
      expect(decompressedString, equals(originalText));
    });

    test('returns untouched bytes if input is not GZIP', () {
      final plainBytes = utf8.encode('Hello World');
      final result = GzipArchiveHelper.decompressBytes(plainBytes);
      expect(result, equals(plainBytes));
    });
  });

  group('ChunkedM3uParser Tests', () {
    const sampleM3u = '''#EXTM3U
#EXTINF:-1 tvg-id="c1" tvg-name="Canal 1" tvg-logo="https://logo.png" group-title="Noticias",Canal Uno
#EXTVLCOPT:http-user-agent=CustomUA
https://example.com/c1.m3u8
#EXTINF:-1 tvg-id="c2" group-title="Deportes",Canal Dos
https://example.com/c2.m3u8
#EXTINF:-1 tvg-id="c3" group-title="Cine",Canal Tres
https://example.com/c3.m3u8
''';

    test('emits chunks when batch size is reached', () {
      final emittedChunks = <List<ChannelEntity>>[];

      final allChannels = ChunkedM3uParser.parse(
        sampleM3u,
        chunkSize: 2,
        onChunk: (chunk) => emittedChunks.add(chunk),
      );

      expect(allChannels.length, 3);
      expect(emittedChunks.length, 2); // chunk 1 (2 items), chunk 2 (1 item)
      expect(emittedChunks[0].length, 2);
      expect(emittedChunks[1].length, 1);
      expect(allChannels[0].httpHeaders['User-Agent'], 'CustomUA');
      expect(allChannels[0].category, 'Noticias');
      expect(allChannels[1].category, 'Deportes');
    });

    test('parses GZIP compressed M3U bytes directly', () {
      final compressed = gzip.encode(utf8.encode(sampleM3u));
      final channels = ChunkedM3uParser.parseBytes(compressed, chunkSize: 2);

      expect(channels.length, 3);
      expect(channels[0].name, 'Canal Uno');
      expect(channels[1].name, 'Canal Dos');
      expect(channels[2].name, 'Canal Tres');
    });
  });

  group('ChunkedXmltvParser Tests', () {
    const sampleXml = '''<?xml version="1.0" encoding="UTF-8"?>
<tv>
  <programme start="20261122100000 +0100" stop="20261122110000 +0100" channel="c1">
    <title>Noticias Mañana</title>
    <desc>El resumen informativo del día</desc>
    <category>Informativos</category>
  </programme>
  <programme start="20261122110000 +0100" stop="20261122130000 +0100" channel="c1">
    <title>Gran Premio F1</title>
    <desc>Carrera en directo</desc>
    <category>Deportes</category>
    <icon src="https://example.com/f1.jpg" />
  </programme>
  <programme start="20261122130000 +0100" stop="20261122150000 +0100" channel="c2">
    <title>Cine de Acción</title>
    <category>Películas</category>
  </programme>
</tv>
''';

    test('emits chunks of EpgProgrammeEntity according to chunkSize', () {
      final emittedChunks = <List<EpgProgrammeEntity>>[];

      final allProgrammes = ChunkedXmltvParser.parse(
        sampleXml,
        chunkSize: 2,
        onChunk: (chunk) => emittedChunks.add(chunk),
      );

      expect(allProgrammes.length, 3);
      expect(emittedChunks.length, 2);
      expect(emittedChunks[0].length, 2);
      expect(emittedChunks[1].length, 1);
      expect(allProgrammes[1].title, 'Gran Premio F1');
      expect(allProgrammes[1].iconUrl, 'https://example.com/f1.jpg');
    });

    test('parses GZIP compressed XMLTV bytes directly', () {
      final compressed = gzip.encode(utf8.encode(sampleXml));
      final programmes = ChunkedXmltvParser.parseBytes(compressed);

      expect(programmes.length, 3);
      expect(programmes[0].title, 'Noticias Mañana');
      expect(programmes[1].title, 'Gran Premio F1');
    });
  });

  group('IptvIsolateRunner Tests (Background Isolate Execution)', () {
    const sampleM3u = '''#EXTM3U
#EXTINF:-1 tvg-id="test1",Isolate Channel 1
http://example.com/1.m3u8
#EXTINF:-1 tvg-id="test2",Isolate Channel 2
http://example.com/2.m3u8
''';

    const sampleXml = '''<?xml version="1.0" encoding="UTF-8"?>
<tv>
  <programme start="20261122100000 +0100" stop="20261122110000 +0100" channel="test1">
    <title>Isolate Programme</title>
  </programme>
</tv>
''';

    test('parses M3U string in background isolate without UI blocking', () async {
      final channels = await IptvIsolateRunner.parseM3u(sampleM3u);
      expect(channels.length, 2);
      expect(channels.first.name, 'Isolate Channel 1');
    });

    test('parses M3U compressed bytes in background isolate', () async {
      final compressed = gzip.encode(utf8.encode(sampleM3u));
      final channels = await IptvIsolateRunner.parseM3uBytes(compressed);
      expect(channels.length, 2);
    });

    test('parses XMLTV in background isolate', () async {
      final programmes = await IptvIsolateRunner.parseXmltv(sampleXml);
      expect(programmes.length, 1);
      expect(programmes.first.title, 'Isolate Programme');
    });

    test('parses XMLTV compressed bytes in background isolate', () async {
      final compressed = gzip.encode(utf8.encode(sampleXml));
      final programmes = await IptvIsolateRunner.parseXmltvBytes(compressed);
      expect(programmes.length, 1);
    });
  });
}
