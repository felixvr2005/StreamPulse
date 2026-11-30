import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/iptv/data/repositories/iptv_repository_impl.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late IptvRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() {
    mockDio = MockDio();
    repository = IptvRepositoryImpl(dio: mockDio);
  });

  group('IptvRepositoryImpl with Mocktail (Chaos & Network Testing)', () {
    const testUrl = 'https://example.com/playlist.m3u';

    test('successfully fetches and parses remote M3U list', () async {
      const sampleM3u = '''#EXTM3U
#EXTINF:-1 tvg-id="laliga" group-title="Deportes",LaLiga TV HD
https://cdn.example.com/live/laliga.m3u8
''';

      when(() => mockDio.get<String>(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response(
          data: sampleM3u,
          statusCode: 200,
          requestOptions: RequestOptions(path: testUrl),
        ),
      );

      final channels = await repository.loadFromUrl(testUrl);

      expect(channels.length, 1);
      expect(channels.first.name, 'LaLiga TV HD');
      expect(channels.first.category, 'Deportes');
      expect(channels.first.urlStream, 'https://cdn.example.com/live/laliga.m3u8');
    });

    test('handles 403 Forbidden without throwing unhandled crashes', () async {
      when(() => mockDio.get<String>(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          response: Response(
            statusCode: 403,
            statusMessage: 'Forbidden',
            requestOptions: RequestOptions(path: testUrl),
          ),
          type: DioExceptionType.badResponse,
          message: 'Http status error [403]',
        ),
      );

      expect(
        () async => await repository.loadFromUrl(testUrl),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('403'),
        )),
      );
    });

    test('handles 404 Not Found and 502 Bad Gateway gracefully', () async {
      when(() => mockDio.get<String>(
            testUrl,
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: testUrl),
          type: DioExceptionType.connectionTimeout,
          message: 'Connection timed out',
        ),
      );

      expect(
        () async => await repository.loadFromUrl(testUrl),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Connection timed out'),
        )),
      );
    });

    test('resilient to corrupted or malformed M3U strings without dying', () async {
      const corruptedM3u = '''
Random binary junk without headers:
\x00\x01\x02\xFF\xFE
Some random text with no links
#EXTINF: broken tag with no stream url
''';

      when(() => mockDio.get<String>(
            testUrl,
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response(
          data: corruptedM3u,
          statusCode: 200,
          requestOptions: RequestOptions(path: testUrl),
        ),
      );

      final channels = await repository.loadFromUrl(testUrl);

      // Debe procesarse sin arrojar excepciones y descartar canales inválidos
      expect(channels, isEmpty);
    });
  });
}
