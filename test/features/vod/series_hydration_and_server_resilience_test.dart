import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/sports/data/services/match_linking_service.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/sports_competition.dart';
import 'package:iptv_stream_app/features/sports/domain/services/sports_fuzzy_matcher.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/series_episode_hydrator.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/vod_server_resolver_helper.dart';

void main() {
  group('SeriesEpisodeHydrator Tests', () {
    test('parses and groups Cinemeta videos into sorted seasons and episodes', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'meta': {
                    'videos': [
                      {
                        'season': 1,
                        'number': 2,
                        'name': 'That Day',
                        'overview': 'The fall of Shiganshina',
                        'thumbnail': 'https://img.test/1_2.jpg',
                        'id': 'tt2560140:1:2',
                      },
                      {
                        'season': 1,
                        'number': 1,
                        'name': 'To You, in 2000 Years',
                        'overview': 'Attack on Titan begins',
                        'thumbnail': 'https://img.test/1_1.jpg',
                        'id': 'tt2560140:1:1',
                      },
                      {
                        'season': 2,
                        'number': 1,
                        'name': 'Beast Titan',
                        'overview': 'The beast appears',
                        'thumbnail': 'https://img.test/2_1.jpg',
                        'id': 'tt2560140:2:1',
                      },
                      {
                        'season': 0,
                        'number': 1,
                        'name': 'Special OVA',
                        'id': 'tt2560140:0:1',
                      },
                    ],
                  },
                },
              ),
            );
          },
        ),
      );

      final seasons = await SeriesEpisodeHydrator.hydrateSeasons(
        imdbId: 'tt2560140',
        dioClient: dio,
      );

      expect(seasons, isNotNull);
      expect(seasons!.length, 2); // Season 1 and Season 2 (excluding season 0 special)
      expect(seasons[0].seasonNumber, 1);
      expect(seasons[0].episodes.length, 2);
      expect(seasons[0].episodes[0].episodeNumber, 1);
      expect(seasons[0].episodes[0].title, 'To You, in 2000 Years');
      expect(seasons[0].episodes[1].episodeNumber, 2);

      expect(seasons[1].seasonNumber, 2);
      expect(seasons[1].episodes.length, 1);
      expect(seasons[1].episodes[0].title, 'Beast Titan');
    });

    test('returns null for non-imdb id or empty response', () async {
      final seasons = await SeriesEpisodeHydrator.hydrateSeasons(imdbId: 'invalid-id');
      expect(seasons, isNull);
    });
  });

  group('VodServerResolverHelper Verified Mirror Priority Tests', () {
    test('buildBaseServers starts with AutoEmbed Fast and omits dead vidlink mirror', () {
      final servers = VodServerResolverHelper.buildBaseServers(
        imdbId: 'tt2560140',
        activeLanguage: 'es',
      );

      expect(servers.any((s) => s['url']!.contains('vidlink.pro')), isFalse);
      expect(servers.any((s) => s['shortName'] == 'AutoEmbed Fast'), isTrue);
      expect(servers.first['shortName'], 'AutoEmbed Fast');
    });

    test('resolveServers maps es-419 strictly to Castellano UnlimPlay + Embed69 without PlayLatin demo', () {
      final servers = VodServerResolverHelper.resolveServers(
        imdbId: 'tt2560140',
        activeLanguage: 'es-419',
        seasonNumber: 1,
        episodeNumber: 1,
      );

      final embed69 = servers.firstWhere((s) => s['shortName'] == 'Embed69 ESP');
      expect(embed69['url'], contains('/f/tt2560140-1x01'));
      final unlimPlay = servers.firstWhere((s) => s['shortName'] == 'UnlimPlay');
      expect(unlimPlay['url'], contains('/f/embed/tv/tt2560140/1/1'));
      expect(servers.any((s) => s['shortName'] == 'PlayLatin'), isFalse);
    });
  });

  group('Sports Fuzzy Matcher & Club PR Channel Penalization Tests', () {
    const matcher = SportsFuzzyMatcher();

    final testMatch = MatchEntity(
      id: 'el-clasico-1',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      leagueName: 'LaLiga EA Sports',
      startTime: DateTime.now(),
      competition: SportsCompetition.laLiga,
    );

    test('penalizes Real Madrid TV and Top Barça so they are not ranked for LaLiga fixtures', () {
      const rmtvChannel = ChannelEntity(
        id: 'rmtv',
        name: 'Real Madrid TV (Oficial)',
        category: 'Deportes',
        urlStream: 'https://rmtv.test/stream.m3u8',
      );

      const barcaTvChannel = ChannelEntity(
        id: 'barcatv',
        name: 'Top Barça (Oficial)',
        category: 'Deportes',
        urlStream: 'https://barcatv.test/stream.m3u8',
      );

      final rmtvScore = matcher.calculateMatchScore(match: testMatch, channel: rmtvChannel);
      final barcaScore = matcher.calculateMatchScore(match: testMatch, channel: barcaTvChannel);

      expect(rmtvScore, lessThanOrEqualTo(10.0));
      expect(barcaScore, lessThanOrEqualTo(10.0));

      final ranked = matcher.rankCandidateSignals(
        match: testMatch,
        channels: [rmtvChannel, barcaTvChannel],
      );
      expect(ranked, isEmpty);
    });

    test('MatchLinkingService does not dump club PR channels as fallbacks', () {
      final linked = MatchLinkingService.linkBroadcastChannels(
        match: testMatch,
        channels: [],
      );

      expect(linked.any((s) => s.label.contains('Real Madrid TV')), isFalse);
      expect(linked.any((s) => s.label.contains('Top Barça')), isFalse);
      expect(linked.any((s) => s.label.contains('Teledeporte')), isTrue);
    });
  });
}
