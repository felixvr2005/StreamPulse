import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/channel_logo_resolver.dart';
import 'package:iptv_stream_app/features/iptv/presentation/widgets/channel_logo_badge.dart';
import 'package:iptv_stream_app/features/vod/data/services/tmdb_service.dart';
import 'package:iptv_stream_app/features/vod/data/services/trailer_resolver_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prompt 2 - TrailerResolverService Multi-Candidate Cascade', () {
    test('resolveTrailerCandidatesAsync returns non-empty list of candidate keys', () async {
      final candidates = await TrailerResolverService.resolveTrailerCandidatesAsync(
        title: 'Stranger Things',
      );

      expect(candidates, isNotEmpty);
      expect(candidates, contains('b9EkMc79ZSU'));
    });

    test('resolveTrailerCandidatesAsync prioritizes explicitKey if valid', () async {
      final candidates = await TrailerResolverService.resolveTrailerCandidatesAsync(
        title: 'Unknown Title 12345',
        explicitKey: 'customKey99',
      );

      expect(candidates, isNotEmpty);
      expect(candidates.first, equals('customKey99'));
    });

    test('resolveTrailerKeyAsync returns first candidate', () async {
      final key = await TrailerResolverService.resolveTrailerKeyAsync(
        title: 'Stranger Things',
      );

      expect(key, equals('b9EkMc79ZSU'));
    });
  });

  group('Prompt 2 - TMDB Localized Poster Prioritization', () {
    test('resolveLocalizedPosterPath selects Spanish poster (iso_639_1 == es) over en and null', () {
      final mockJson = {
        'poster_path': '/default_poster.jpg',
        'images': {
          'posters': [
            {'file_path': '/english_poster.jpg', 'iso_639_1': 'en'},
            {'file_path': '/spanish_poster.jpg', 'iso_639_1': 'es'},
            {'file_path': '/textless_poster.jpg', 'iso_639_1': null},
          ]
        }
      };

      final resolved = TmdbService.resolveLocalizedPosterPath(mockJson);
      expect(resolved, equals('/spanish_poster.jpg'));
    });

    test('resolveLocalizedPosterPath falls back to null/textless when no Spanish poster exists', () {
      final mockJson = {
        'poster_path': '/default_poster.jpg',
        'images': {
          'posters': [
            {'file_path': '/english_poster.jpg', 'iso_639_1': 'en'},
            {'file_path': '/textless_poster.jpg', 'iso_639_1': null},
          ]
        }
      };

      final resolved = TmdbService.resolveLocalizedPosterPath(mockJson);
      expect(resolved, equals('/textless_poster.jpg'));
    });

    test('resolveLocalizedPosterPath defaults to poster_path when no posters list exists', () {
      final mockJson = {
        'poster_path': '/fallback_poster.jpg',
      };

      final resolved = TmdbService.resolveLocalizedPosterPath(mockJson);
      expect(resolved, equals('/fallback_poster.jpg'));
    });

    test('resolveLocalizedBackdropPath prioritizes Spanish backdrop', () {
      final mockJson = {
        'backdrop_path': '/default_backdrop.jpg',
        'images': {
          'backdrops': [
            {'file_path': '/en_backdrop.jpg', 'iso_639_1': 'en'},
            {'file_path': '/es_backdrop.jpg', 'iso_639_1': 'es'},
          ]
        }
      };

      final resolved = TmdbService.resolveLocalizedBackdropPath(mockJson);
      expect(resolved, equals('/es_backdrop.jpg'));
    });
  });

  group('Prompt 2 - ChannelLogoResolver & OLED Badges', () {
    test('resolveLogoUrl replaces Wikimedia Commons URLs with curated tv-logos PNGs (zero wsrv.nl)', () {
      const wikimediaUrl =
          'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e0/La_1_logo_%282008%29.svg/200px-La_1_logo_%282008%29.svg.png';
      final resolved = ChannelLogoResolver.resolveLogoUrl(
        channelName: 'La 1 HD',
        rawUrl: wikimediaUrl,
      );

      expect(resolved, isNotNull);
      expect(resolved!, contains('tve-1-es.png'));
      expect(resolved.contains('wsrv.nl'), isFalse);
    });

    test('resolveLogoUrl matches curated tv-logos repository when rawUrl is null or empty', () {
      final resolvedLa1 = ChannelLogoResolver.resolveLogoUrl(
        channelName: 'La 1 HD (TVE Directo)',
        rawUrl: null,
      );
      expect(resolvedLa1, contains('tve-1-es.png'));

      final resolvedRMTV = ChannelLogoResolver.resolveLogoUrl(
        channelName: 'Real Madrid TV HD (Oficial)',
        rawUrl: '',
      );
      expect(resolvedRMTV, contains('real-madrid-tv-es.png'));

      final resolvedBarca = ChannelLogoResolver.resolveLogoUrl(
        channelName: 'Top Barça HD',
        rawUrl: null,
      );
      expect(resolvedBarca, contains('barca-tv-es.png'));
    });

    test('getInitials extracts concise uppercase initials for channels', () {
      expect(ChannelLogoResolver.getInitials('Real Madrid TV HD (Oficial)'), equals('RMTV'));
      expect(ChannelLogoResolver.getInitials('Top Barça HD (Oficial)'), equals('FCB'));
      expect(ChannelLogoResolver.getInitials('La 1 HD (TVE Directo)'), equals('LA 1'));
      expect(ChannelLogoResolver.getInitials('La 2 HD (TVE Directo)'), equals('LA 2'));
      expect(ChannelLogoResolver.getInitials('24 Horas Noticias (RTVE)'), equals('24H'));
      expect(ChannelLogoResolver.getInitials('TRECE TV Directo'), equals('TRECE'));
      expect(ChannelLogoResolver.getInitials('Teledeporte'), equals('TDP'));
      expect(ChannelLogoResolver.getInitials('DAZN 1 HD'), equals('DAZN'));
      expect(ChannelLogoResolver.getInitials('Canal Sur'), equals('CSUR'));
    });

    test('getBrandColors returns valid deterministic dual gradient colors', () {
      final (c1, c2) = ChannelLogoResolver.getBrandColors('Real Madrid TV');
      expect(c1, isNotNull);
      expect(c2, isNotNull);

      final (b1, b2) = ChannelLogoResolver.getBrandColors('Top Barça HD');
      expect(b1, isNotNull);
      expect(b2, isNotNull);

      final (g1, g2) = ChannelLogoResolver.getBrandColors('Custom Unknown Channel');
      expect(g1, isNotNull);
      expect(g2, isNotNull);
    });

    testWidgets('ChannelLogoBadge renders without crash when logoUrl is null (OLED badge)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ChannelLogoBadge(
              channelName: 'Liga Deportes HD',
              logoUrl: null,
              width: 80,
              height: 80,
            ),
          ),
        ),
      );

      expect(find.text('LD'), findsOneWidget);
      expect(find.text('LIVE'), findsNothing);
    });
  });
}
