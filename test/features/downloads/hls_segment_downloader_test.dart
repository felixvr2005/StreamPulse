import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/features/downloads/data/services/hls_segment_downloader.dart';

class MockDio extends Mock implements Dio {}

void main() {
  group('HlsPlaylistInfo M3U8 Parsing Tests', () {
    test('parses media playlist extracting target duration, sequence, and segments', () {
      const m3u8Content = '''
#EXTM3U
#EXT-X-VERSION:3
#EXT-X-TARGETDURATION:10
#EXT-X-MEDIA-SEQUENCE:0
#EXTINF:9.009,
segment_000.ts
#EXTINF:9.009,
segment_001.ts
#EXTINF:4.500,
segment_002.ts
#EXT-X-ENDLIST
''';

      final info = HlsPlaylistInfo.parse(
        content: m3u8Content,
        baseUrl: 'https://stream.example.com/hls/',
      );

      expect(info.isMasterPlaylist, isFalse);
      expect(info.targetDuration, equals(10.0));
      expect(info.mediaSequence, equals(0));
      expect(info.segments.length, equals(3));
      expect(info.totalDuration, closeTo(22.518, 0.001));

      // Verifies segment URL resolution relative to base URL
      expect(info.segments[0].url, equals('https://stream.example.com/hls/segment_000.ts'));
      expect(info.segments[1].url, equals('https://stream.example.com/hls/segment_001.ts'));
      expect(info.segments[2].url, equals('https://stream.example.com/hls/segment_002.ts'));
      expect(info.segments[0].duration, closeTo(9.009, 0.001));
    });

    test('parses master playlist and extracts variant streams with bandwidth and resolution', () {
      const masterContent = '''
#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=800000,RESOLUTION=640x360
360p/playlist.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=2500000,RESOLUTION=1280x720
720p/playlist.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=5000000,RESOLUTION=1920x1080
1080p/playlist.m3u8
''';

      final info = HlsPlaylistInfo.parse(
        content: masterContent,
        baseUrl: 'https://stream.example.com/master/',
      );

      expect(info.isMasterPlaylist, isTrue);
      expect(info.variants.length, equals(3));
      expect(info.variants[0].bandwidth, equals(800000));
      expect(info.variants[0].resolution, equals('640x360'));
      expect(info.variants[0].url, equals('https://stream.example.com/master/360p/playlist.m3u8'));

      // Highest quality variant
      final best = info.highestQualityVariant;
      expect(best, isNotNull);
      expect(best!.bandwidth, equals(5000000));
      expect(best.resolution, equals('1920x1080'));
    });
  });

  group('HlsSegmentDownloader Chunk Downloading & Range Resumption Tests', () {
    late MockDio mockDio;
    late Directory tempDir;
    late HlsSegmentDownloader downloader;

    setUp(() async {
      mockDio = MockDio();
      tempDir = await Directory.systemTemp.createTemp('hls_test_');
      downloader = HlsSegmentDownloader(dio: mockDio);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('downloads segments sequentially and reports progress accurately', () async {
      final segments = [
        const HlsSegment(index: 0, url: 'https://cdn.com/seg0.ts', duration: 5.0),
        const HlsSegment(index: 1, url: 'https://cdn.com/seg1.ts', duration: 5.0),
      ];

      when(() => mockDio.get<ResponseBody>(
            any(),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        final dummyBytes = Uint8List.fromList(List.filled(188 * 2, 0x47)); // TS sync byte 0x47
        return Response<ResponseBody>(
          requestOptions: RequestOptions(path: path),
          statusCode: 200,
          data: ResponseBody(Stream.value(dummyBytes), 200),
        );
      });

      final progressReports = <double>[];

      final downloadedFiles = await downloader.downloadSegments(
        segments: segments,
        outputDirectory: tempDir,
        onProgress: (progress, completed, total) {
          progressReports.add(progress);
        },
      );

      expect(downloadedFiles.length, equals(2));
      expect(await downloadedFiles[0].exists(), isTrue);
      expect(await downloadedFiles[1].exists(), isTrue);
      expect(progressReports, isNotEmpty);
      expect(progressReports.last, equals(1.0));
    });

    test('sends Range HTTP header to resume partial segment when bytes already exist on disk', () async {
      final segFile = File('${tempDir.path}/seg_0.ts');
      // Existing partial data (188 bytes)
      await segFile.writeAsBytes(List.filled(188, 0x47));

      final segments = [
        const HlsSegment(index: 0, url: 'https://cdn.com/seg_0.ts', duration: 5.0),
      ];

      Map<String, dynamic>? capturedHeaders;

      when(() => mockDio.get<ResponseBody>(
            any(),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((invocation) async {
        final options = invocation.namedArguments[#options] as Options?;
        capturedHeaders = options?.headers;
        final remainderBytes = Uint8List.fromList(List.filled(188, 0x47));
        return Response<ResponseBody>(
          requestOptions: RequestOptions(path: 'https://cdn.com/seg_0.ts'),
          statusCode: 206, // Partial Content
          data: ResponseBody(Stream.value(remainderBytes), 206),
        );
      });

      await downloader.downloadSegments(
        segments: segments,
        outputDirectory: tempDir,
      );

      // Verifies Range: bytes=188- was sent
      expect(capturedHeaders, isNotNull);
      expect(capturedHeaders!['Range'], equals('bytes=188-'));
      // Verifies combined file has 376 bytes
      expect(await segFile.length(), equals(376));
    });
  });

  group('HlsOfflineAssembler Sequential Assembly Tests', () {
    late Directory tempDir;
    late HlsOfflineAssembler assembler;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hls_assembler_test_');
      assembler = const HlsOfflineAssembler();
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('assembles downloaded .ts segments cleanly into a single playable MPEG-TS file', () async {
      // 3 MPEG-TS segments with standard 188-byte packet synchronization
      final seg0 = File('${tempDir.path}/seg_0.ts');
      final seg1 = File('${tempDir.path}/seg_1.ts');
      final seg2 = File('${tempDir.path}/seg_2.ts');

      final packet0 = Uint8List.fromList([0x47, 0x01, 0x02, 0x03]);
      final packet1 = Uint8List.fromList([0x47, 0x04, 0x05, 0x06]);
      final packet2 = Uint8List.fromList([0x47, 0x07, 0x08, 0x09]);

      await seg0.writeAsBytes(packet0);
      await seg1.writeAsBytes(packet1);
      await seg2.writeAsBytes(packet2);

      final outputFile = File('${tempDir.path}/assembled_movie.mp4');

      final resultFile = await assembler.assembleToSingleFile(
        segmentFiles: [seg0, seg1, seg2],
        destinationFile: outputFile,
        deleteSourceSegments: true,
      );

      expect(await resultFile.exists(), isTrue);
      final assembledBytes = await resultFile.readAsBytes();
      // Total size: 4 + 4 + 4 = 12 bytes
      expect(assembledBytes.length, equals(12));
      // Bit-for-bit concatenation preserves exact MPEG-TS continuity
      expect(assembledBytes, equals([...packet0, ...packet1, ...packet2]));

      // Source segments deleted after successful assembly
      expect(await seg0.exists(), isFalse);
      expect(await seg1.exists(), isFalse);
      expect(await seg2.exists(), isFalse);
    });

    test('generates local offline M3U8 playlist with relative file references for media_kit', () async {
      final seg0 = File('${tempDir.path}/seg_0.ts')..writeAsBytesSync([0x47]);
      final seg1 = File('${tempDir.path}/seg_1.ts')..writeAsBytesSync([0x47]);

      final playlistFile = File('${tempDir.path}/offline.m3u8');

      final segments = [
        const HlsSegment(index: 0, url: 'seg_0.ts', duration: 4.0),
        const HlsSegment(index: 1, url: 'seg_1.ts', duration: 4.0),
      ];

      await assembler.generateOfflinePlaylist(
        segments: segments,
        segmentFiles: [seg0, seg1],
        playlistFile: playlistFile,
        targetDuration: 4.0,
      );

      expect(await playlistFile.exists(), isTrue);
      final content = await playlistFile.readAsString();
      expect(content, contains('#EXTM3U'));
      expect(content, contains('#EXT-X-TARGETDURATION:4'));
      expect(content, contains('#EXTINF:4.0,'));
      expect(content, contains('seg_0.ts'));
      expect(content, contains('seg_1.ts'));
      expect(content, contains('#EXT-X-ENDLIST'));
    });
  });
}
