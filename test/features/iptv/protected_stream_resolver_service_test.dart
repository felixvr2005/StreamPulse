import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/core/network/header_profile.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/resolved_stream_info.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/protected_stream_resolver_service.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ProtectedStreamResolverService resolverService;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(Options());
  });

  setUp(() {
    mockDio = MockDio();
    resolverService = ProtectedStreamResolverService(
      dio: mockDio,
      maxRedirects: 5,
    );
  });

  group('ProtectedStreamResolverService - Dynamic Token Preservation', () {
    test('preserves token and expiration query parameters across resolution', () {
      const originalUrl = 'https://stream.example.com/live/ch1.m3u8?token=abc123xyz&exp=1790000000';
      const redirectLocation = 'https://edge-node-04.cdn.example.com/live/ch1.m3u8';

      final preserved = resolverService.preserveUrlTokens(
        originalUrl: originalUrl,
        targetUrl: redirectLocation,
      );

      final uri = Uri.parse(preserved);
      expect(uri.queryParameters['token'], 'abc123xyz');
      expect(uri.queryParameters['exp'], '1790000000');
      expect(uri.host, 'edge-node-04.cdn.example.com');
    });

    test('preserves complex query params (signature, auth token, hmac)', () {
      const originalUrl = 'https://stream.com/live.m3u8?wmsAuthSign=c2lnbjEyMw==&sig=deadbeef&hdntl=exp=1800~acl=*';
      const targetUrl = 'https://cdn.target.com/hls/live.m3u8';

      final preserved = resolverService.preserveUrlTokens(
        originalUrl: originalUrl,
        targetUrl: targetUrl,
      );

      final uri = Uri.parse(preserved);
      expect(uri.queryParameters['wmsAuthSign'], 'c2lnbjEyMw==');
      expect(uri.queryParameters['sig'], 'deadbeef');
      expect(uri.queryParameters['hdntl'], 'exp=1800~acl=*');
    });

    test('retains existing target query params while merging original tokens', () {
      const original = 'https://stream.com/live.m3u8?token=tokenA';
      const target = 'https://cdn.com/live.m3u8?session=sessionB';

      final merged = resolverService.preserveUrlTokens(
        originalUrl: original,
        targetUrl: target,
      );

      final uri = Uri.parse(merged);
      expect(uri.queryParameters['token'], 'tokenA');
      expect(uri.queryParameters['session'], 'sessionB');
    });

    test('handles URLs without query params without appending trailing questions', () {
      const original = 'https://stream.com/live/ch1.m3u8';
      const target = 'https://cdn.com/live/ch1.m3u8';

      final result = resolverService.preserveUrlTokens(
        originalUrl: original,
        targetUrl: target,
      );

      expect(result, target);
      expect(result.contains('?'), isFalse);
    });
  });

  group('ProtectedStreamResolverService - HeaderProfile Detection by Domain/Pattern', () {
    test('detects RTVE profile for rtve.es and related live subdomains', () {
      final profile = resolverService.detectProfile('https://ztnr.rtve.es/live/la1/master.m3u8');
      expect(profile.name.toLowerCase(), contains('rtve'));
      expect(profile.referer, contains('rtve.es'));
    });

    test('detects Akamai CDN profile for akamaized.net streams', () {
      final profile = resolverService.detectProfile('https://rtve-live.akamaized.net/hls/live/la2.m3u8');
      expect(profile.name.toLowerCase(), contains('akamai'));
    });

    test('detects Pluto TV profile for pluto.tv streams', () {
      final profile = resolverService.detectProfile('https://stitcher.pluto.tv/v1/stitch/embed/hls/channel.m3u8');
      expect(profile.name.toLowerCase(), contains('pluto'));
    });

    test('detects Xtream Codes server pattern (ports 8000/8080 or live credentials in path)', () {
      final profilePort = resolverService.detectProfile('http://server.iptv:8000/live/user/pass/123.m3u8');
      expect(
        profilePort == HeaderProfile.smartTv || profilePort == HeaderProfile.vlcMedia,
        isTrue,
      );

      final profilePath = resolverService.detectProfile('http://myiptv.net/live/demoUser/demoPass/999.ts');
      expect(
        profilePath == HeaderProfile.smartTv || profilePath == HeaderProfile.vlcMedia,
        isTrue,
      );
    });

    test('falls back to standard profile for general unknown domains', () {
      final profile = resolverService.detectProfile('https://generic-streaming-provider.com/live.m3u8');
      expect(profile, HeaderProfile.standard);
    });
  });

  group('ProtectedStreamResolverService - Chained 302 Redirection Resolution', () {
    test('resolves direct 200 OK stream with zero redirect hops', () async {
      const directUrl = 'https://direct.stream.com/live.m3u8?token=xyz';

      when(() => mockDio.head(
            directUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: directUrl),
            statusCode: 200,
          ));

      final result = await resolverService.resolve(directUrl);

      expect(result, isA<ResolvedStreamInfo>());
      expect(result.originalUrl, directUrl);
      expect(result.resolvedUrl, directUrl);
      expect(result.redirectHops, 0);
      expect(result.headerProfile, isNotNull);
    });

    test('resolves single 302 redirect preserving original tokens', () async {
      const urlA = 'https://origin.com/stream.m3u8?token=myToken123';
      const urlB = 'https://edge.cdn.com/stream.m3u8';

      // First call to urlA returns 302 with Location: urlB
      when(() => mockDio.head(
            urlA,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: urlA),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [urlB],
            }),
          ));

      // Second call to urlB (with preserved token) returns 200
      final expectedResolvedUrl = 'https://edge.cdn.com/stream.m3u8?token=myToken123';
      when(() => mockDio.head(
            expectedResolvedUrl,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: expectedResolvedUrl),
            statusCode: 200,
          ));

      final result = await resolverService.resolve(urlA);

      expect(result.redirectHops, 1);
      expect(result.resolvedUrl, contains('edge.cdn.com'));
      expect(result.resolvedUrl, contains('token=myToken123'));
    });

    test('resolves chained 302 redirects across multiple hops', () async {
      const hop1 = 'https://auth.stream.com/entry.m3u8?token=secretPass';
      const hop2 = 'https://load-balancer.stream.com/redirect';
      const hop3 = 'https://edge-07.node.cdn.com/hls/live.m3u8';

      when(() => mockDio.head(
            hop1,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: hop1),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [hop2],
            }),
          ));

      final hop2WithToken = 'https://load-balancer.stream.com/redirect?token=secretPass';
      when(() => mockDio.head(
            hop2WithToken,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: hop2WithToken),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [hop3],
            }),
          ));

      final hop3WithToken = 'https://edge-07.node.cdn.com/hls/live.m3u8?token=secretPass';
      when(() => mockDio.head(
            hop3WithToken,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: hop3WithToken),
            statusCode: 200,
          ));

      final result = await resolverService.resolve(hop1);

      expect(result.redirectHops, 2);
      expect(result.resolvedUrl, hop3WithToken);
    });

    test('stops after maxRedirects and avoids infinite loops', () async {
      const loopA = 'https://loop.com/a.m3u8';
      const loopB = 'https://loop.com/b.m3u8';

      when(() => mockDio.head(
            loopA,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: loopA),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [loopB],
            }),
          ));

      when(() => mockDio.head(
            loopB,
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: loopB),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [loopA],
            }),
          ));

      expect(
        () => resolverService.resolve(loopA),
        throwsA(isA<DioException>().having((e) => e.message, 'message', contains('redirect'))),
      );
    });
  });
}
