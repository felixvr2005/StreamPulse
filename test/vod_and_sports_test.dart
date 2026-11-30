import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/sports/data/services/match_linking_service.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/grand_prix_weekend.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/vod/data/services/trailer_resolver_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/platform_hub_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/vod_player_screen.dart';

void main() {
  group('VOD & PlatformBadge Tests', () {
    test('PlatformBadge correctly detects streaming platforms from titles', () {
      expect(PlatformBadge.detect('Stranger Things [Netflix]'), PlatformBadge.netflix);
      expect(PlatformBadge.detect('Game of Thrones (HBO Max)'), PlatformBadge.hboMax);
      expect(PlatformBadge.detect('The Boys Prime Video FHD'), PlatformBadge.primeVideo);
      expect(PlatformBadge.detect('The Mandalorian Disney+'), PlatformBadge.disneyPlus);
      expect(PlatformBadge.detect('Ted Lasso Apple TV'), PlatformBadge.appleTv);
      expect(PlatformBadge.detect('Pelicula Aleatoria 2024'), PlatformBadge.general);
    });

    test('MediaEntity properly distinguishes between Movie and Series', () {
      const movie = MediaEntity(
        id: 'm1',
        title: 'Inception',
        type: MediaType.movie,
        streamUrl: 'https://example.com/movie.mp4',
      );
      expect(movie.isMovie, isTrue);
      expect(movie.isSeries, isFalse);

      const series = MediaEntity(
        id: 's1',
        title: 'Breaking Bad',
        type: MediaType.series,
        seasons: [],
      );
      expect(series.isSeries, isTrue);
      expect(series.isMovie, isFalse);
    });

    test('TrailerResolverService resolves official verified trailers', () {
      expect(TrailerResolverService.resolveTrailerKey(title: 'Stranger Things'), 'b9EkMc79ZSU');
      expect(TrailerResolverService.resolveTrailerKey(title: 'The Boys'), 'M1bhOaLV4FU');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Inception'), 'YoHD9XEInc0');
      expect(TrailerResolverService.resolveTrailerKey(title: 'Desconocido', explicitKey: 'custom123'), 'custom123');
    });

    test('VodPlayerScreen instantiates properly with valid movie & series parameters', () {
      const moviePlayer = VodPlayerScreen(
        title: 'Inception',
        imdbId: 'tt1375666',
      );
      expect(moviePlayer.title, 'Inception');
      expect(moviePlayer.imdbId, 'tt1375666');
      expect(moviePlayer.seasonNumber, isNull);

      const seriesPlayer = VodPlayerScreen(
        title: 'Stranger Things',
        imdbId: 'tt4574334',
        seasonNumber: 1,
        episodeNumber: 1,
      );
      expect(seriesPlayer.title, 'Stranger Things');
      expect(seriesPlayer.imdbId, 'tt4574334');
      expect(seriesPlayer.seasonNumber, 1);
      expect(seriesPlayer.episodeNumber, 1);
    });

    test('PlatformHubScreen instantiates for all 4 major streaming services', () {
      const netflixHub = PlatformHubScreen(platform: PlatformBadge.netflix);
      expect(netflixHub.platform, PlatformBadge.netflix);

      const primeHub = PlatformHubScreen(platform: PlatformBadge.primeVideo);
      expect(primeHub.platform, PlatformBadge.primeVideo);

      const hboHub = PlatformHubScreen(platform: PlatformBadge.hboMax);
      expect(hboHub.platform, PlatformBadge.hboMax);

      const crunchyHub = PlatformHubScreen(platform: PlatformBadge.crunchyroll);
      expect(crunchyHub.platform, PlatformBadge.crunchyroll);
    });
  });

  group('MatchCenter & Motorsport Tests', () {
    test('MatchLinkingService links sports channels to live match', () {
      final match = MatchEntity(
        id: 'cl1',
        localTeam: 'Real Madrid',
        awayTeam: 'Manchester City',
        leagueName: 'Champions League',
        startTime: DateTime.now(),
        status: MatchStatus.live,
      );

      final channels = [
        const ChannelEntity(
          id: '1',
          name: 'DAZN 1 Real Madrid HD',
          urlStream: 'https://example.com/dazn1.m3u8',
          category: 'Deportes',
        ),
        const ChannelEntity(
          id: '2',
          name: 'Canal Cocina',
          urlStream: 'https://example.com/cocina.m3u8',
          category: 'Entretenimiento',
        ),
      ];

      final linked = MatchLinkingService.linkBroadcastChannels(
        match: match,
        channels: channels,
      );

      expect(linked.isNotEmpty, true);
      expect(linked.first.label, contains('Real Madrid'));
    });

    test('GrandPrixWeekend correctly calculates next upcoming session', () {
      final now = DateTime.now();
      final gp = GrandPrixWeekend(
        id: 'f1-test',
        name: 'GP de España',
        category: 'Fórmula 1',
        circuitName: 'Montmeló',
        countryFlag: '🇪🇸',
        sessions: [
          GpSession(name: 'Libres 1', startTime: now.subtract(const Duration(hours: 4))),
          GpSession(name: 'Carrera', startTime: now.add(const Duration(hours: 2))),
        ],
      );

      final nextSession = gp.currentOrNextSession;
      expect(nextSession, isNotNull);
      expect(nextSession!.name, 'Carrera');
    });
  });
}
