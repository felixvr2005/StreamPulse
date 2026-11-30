import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/epg_programme_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/signal_quality_tier.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/sports_competition.dart';
import 'package:iptv_stream_app/features/sports/domain/services/sports_fuzzy_matcher.dart';

void main() {
  late SportsFuzzyMatcher matcher;

  setUp(() {
    matcher = const SportsFuzzyMatcher();
  });

  group('SportsFuzzyMatcher - Team Alias Normalization', () {
    test('normalizes Atlético de Madrid aliases (Atleti, ATM, Club Atlético de Madrid)', () {
      expect(matcher.normalizeTeamName('Atleti'), 'Atlético de Madrid');
      expect(matcher.normalizeTeamName('atleti'), 'Atlético de Madrid');
      expect(matcher.normalizeTeamName('ATM'), 'Atlético de Madrid');
      expect(matcher.normalizeTeamName('Club Atlético de Madrid'), 'Atlético de Madrid');
      expect(matcher.normalizeTeamName('atletico de madrid'), 'Atlético de Madrid');
      expect(matcher.normalizeTeamName('Atletico'), 'Atlético de Madrid');
    });

    test('normalizes Real Madrid aliases (Madrid, RMA, Real Madrid CF)', () {
      expect(matcher.normalizeTeamName('Madrid'), 'Real Madrid');
      expect(matcher.normalizeTeamName('madrid'), 'Real Madrid');
      expect(matcher.normalizeTeamName('RMA'), 'Real Madrid');
      expect(matcher.normalizeTeamName('rma'), 'Real Madrid');
      expect(matcher.normalizeTeamName('Real Madrid CF'), 'Real Madrid');
    });

    test('normalizes FC Barcelona aliases (Barça, FCB, Barca, Barcelona)', () {
      expect(matcher.normalizeTeamName('Barça'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('barça'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('Barca'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('barca'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('FCB'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('fcb'), 'FC Barcelona');
      expect(matcher.normalizeTeamName('Barcelona'), 'FC Barcelona');
    });

    test('normalizes Manchester City aliases (City, Man City, MCFC)', () {
      expect(matcher.normalizeTeamName('City'), 'Manchester City');
      expect(matcher.normalizeTeamName('city'), 'Manchester City');
      expect(matcher.normalizeTeamName('Man City'), 'Manchester City');
      expect(matcher.normalizeTeamName('MCFC'), 'Manchester City');
    });

    test('normalizes Manchester United aliases (United, Man Utd, MUFC)', () {
      expect(matcher.normalizeTeamName('United'), 'Manchester United');
      expect(matcher.normalizeTeamName('united'), 'Manchester United');
      expect(matcher.normalizeTeamName('Man Utd'), 'Manchester United');
      expect(matcher.normalizeTeamName('MUFC'), 'Manchester United');
    });

    test('normalizes Juventus aliases (Juve, Juventus FC)', () {
      expect(matcher.normalizeTeamName('Juve'), 'Juventus');
      expect(matcher.normalizeTeamName('juve'), 'Juventus');
      expect(matcher.normalizeTeamName('Juventus FC'), 'Juventus');
    });

    test('normalizes Bayern Múnich aliases (Bayern, FC Bayern, Bayern Munich, Bayern München)', () {
      expect(matcher.normalizeTeamName('Bayern'), 'Bayern Múnich');
      expect(matcher.normalizeTeamName('bayern'), 'Bayern Múnich');
      expect(matcher.normalizeTeamName('FC Bayern'), 'Bayern Múnich');
      expect(matcher.normalizeTeamName('Bayern Munich'), 'Bayern Múnich');
      expect(matcher.normalizeTeamName('Bayern München'), 'Bayern Múnich');
    });

    test('handles unknown teams by returning trimmed normalized string', () {
      expect(matcher.normalizeTeamName('  Villarreal CF  '), 'Villarreal CF');
      expect(matcher.normalizeTeamName('Osasuna'), 'Osasuna');
      expect(matcher.normalizeTeamName(''), '');
    });
  });

  group('SportsFuzzyMatcher - Broadcaster Matching', () {
    test('identifies official Spanish and European sports broadcasters', () {
      // DAZN LaLiga
      expect(matcher.isRecognizedBroadcaster('DAZN LaLiga'), isTrue);
      expect(matcher.isRecognizedBroadcaster('DAZN LaLiga 2 HD'), isTrue);
      expect(matcher.isRecognizedBroadcaster('dazn laliga'), isTrue);

      // Movistar+ LaLiga
      expect(matcher.isRecognizedBroadcaster('M+ LaLiga'), isTrue);
      expect(matcher.isRecognizedBroadcaster('M+ LaLiga TV'), isTrue);
      expect(matcher.isRecognizedBroadcaster('Movistar LaLiga HD'), isTrue);

      // DAZN F1
      expect(matcher.isRecognizedBroadcaster('DAZN F1'), isTrue);
      expect(matcher.isRecognizedBroadcaster('DAZN F1 4K'), isTrue);

      // Movistar Deportes
      expect(matcher.isRecognizedBroadcaster('Movistar Deportes'), isTrue);
      expect(matcher.isRecognizedBroadcaster('M+ Deportes 2'), isTrue);

      // Eurosport
      expect(matcher.isRecognizedBroadcaster('Eurosport 1'), isTrue);
      expect(matcher.isRecognizedBroadcaster('Eurosport 2 HD'), isTrue);

      // Teledeporte & Gol
      expect(matcher.isRecognizedBroadcaster('Teledeporte'), isTrue);
      expect(matcher.isRecognizedBroadcaster('RTVE Teledeporte HD'), isTrue);
      expect(matcher.isRecognizedBroadcaster('Gol Play'), isTrue);
    });

    test('rejects non-sports and entertainment channels', () {
      expect(matcher.isRecognizedBroadcaster('Canal Cocina'), isFalse);
      expect(matcher.isRecognizedBroadcaster('Fox News HD'), isFalse);
      expect(matcher.isRecognizedBroadcaster('Cinemax'), isFalse);
      expect(matcher.isRecognizedBroadcaster('Disney Junior'), isFalse);
      expect(matcher.isRecognizedBroadcaster('Antena 3'), isFalse);
    });

    test('verifies competition-specific broadcaster compatibility', () {
      // DAZN LaLiga belongs to LaLiga, not F1
      expect(
        matcher.matchesCompetitionBroadcaster(
          channelName: 'DAZN LaLiga 1080p',
          competition: SportsCompetition.laLiga,
        ),
        isTrue,
      );
      expect(
        matcher.matchesCompetitionBroadcaster(
          channelName: 'DAZN LaLiga 1080p',
          competition: SportsCompetition.f1,
        ),
        isFalse,
      );

      // DAZN F1 belongs to F1, not LaLiga
      expect(
        matcher.matchesCompetitionBroadcaster(
          channelName: 'DAZN F1 4K',
          competition: SportsCompetition.f1,
        ),
        isTrue,
      );
      expect(
        matcher.matchesCompetitionBroadcaster(
          channelName: 'DAZN F1 4K',
          competition: SportsCompetition.laLiga,
        ),
        isFalse,
      );
    });
  });

  group('SportsFuzzyMatcher - Scoring Algorithm', () {
    final now = DateTime.now();

    final elClasico = MatchEntity(
      id: 'clasico-1',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      leagueName: 'LaLiga EA Sports',
      startTime: now,
      competition: SportsCompetition.laLiga,
      status: MatchStatus.live,
    );

    test('assigns high score (>= 90) when both teams are present in channel title', () {
      const channelBothTeams = ChannelEntity(
        id: 'ch-both',
        name: 'M+ LaLiga: Real Madrid - FC Barcelona HD',
        urlStream: 'https://stream.example.com/clasico.m3u8',
        category: 'Deportes',
      );

      final score = matcher.calculateMatchScore(
        match: elClasico,
        channel: channelBothTeams,
      );

      expect(score, greaterThanOrEqualTo(90.0));
    });

    test('assigns high score when normalized aliases match both teams (e.g. Madrid vs Barça)', () {
      const channelAliases = ChannelEntity(
        id: 'ch-aliases',
        name: 'DAZN 1: Madrid vs Barça Directo FHD',
        urlStream: 'https://stream.example.com/clasico_alias.m3u8',
        category: 'Deportes',
      );

      final score = matcher.calculateMatchScore(
        match: elClasico,
        channel: channelAliases,
      );

      expect(score, greaterThanOrEqualTo(90.0));
    });

    test('assigns intermediate score (50-80) when one team is present + broadcaster matches', () {
      final matchRealGetafe = MatchEntity(
        id: 'match-getafe',
        localTeam: 'Real Madrid',
        awayTeam: 'Getafe CF',
        leagueName: 'LaLiga EA Sports',
        startTime: now,
        competition: SportsCompetition.laLiga,
        status: MatchStatus.live,
      );

      const channelOneTeamOfficial = ChannelEntity(
        id: 'ch-dazn-laliga',
        name: 'DAZN LaLiga: Real Madrid Directo',
        urlStream: 'https://stream.example.com/dazn_laliga.m3u8',
        category: 'Deportes',
      );

      final score = matcher.calculateMatchScore(
        match: matchRealGetafe,
        channel: channelOneTeamOfficial,
      );

      expect(score, inInclusiveRange(50.0, 85.0));
    });

    test('assigns low score (< 40) when one team is present without broadcaster match', () {
      final matchRealGetafe = MatchEntity(
        id: 'match-getafe',
        localTeam: 'Real Madrid',
        awayTeam: 'Getafe CF',
        leagueName: 'LaLiga EA Sports',
        startTime: now,
        competition: SportsCompetition.laLiga,
        status: MatchStatus.live,
      );

      const channelGeneralNews = ChannelEntity(
        id: 'ch-news',
        name: 'Noticias 24: Actualidad Real Madrid',
        urlStream: 'https://stream.example.com/news.m3u8',
        category: 'Noticias',
      );

      final score = matcher.calculateMatchScore(
        match: matchRealGetafe,
        channel: channelGeneralNews,
      );

      expect(score, lessThan(40.0));
    });

    test('assigns zero score (0.0) when neither team matches', () {
      const channelUnrelated = ChannelEntity(
        id: 'ch-unrelated',
        name: 'DAZN Premier: Arsenal vs Chelsea HD',
        urlStream: 'https://stream.example.com/premier.m3u8',
        category: 'Deportes',
      );

      final score = matcher.calculateMatchScore(
        match: elClasico,
        channel: channelUnrelated,
      );

      expect(score, equals(0.0));
    });
  });

  group('SportsFuzzyMatcher - Anti-Collision Guards', () {
    final now = DateTime.now();

    final footballMatch = MatchEntity(
      id: 'ucl-final',
      localTeam: 'Real Madrid',
      awayTeam: 'Manchester City',
      leagueName: 'UEFA Champions League',
      startTime: now,
      competition: SportsCompetition.championsLeague,
      status: MatchStatus.live,
    );

    test('heavily penalizes motor channels (F1, MotoGP) for football matches', () {
      const motorChannel1 = ChannelEntity(
        id: 'f1-ch',
        name: 'DAZN F1 4K Directo',
        urlStream: 'https://stream.example.com/f1.m3u8',
        category: 'Motor',
      );

      const motorChannel2 = ChannelEntity(
        id: 'motogp-ch',
        name: 'MotoGP Red Bull Ring GP HD',
        urlStream: 'https://stream.example.com/moto.m3u8',
        category: 'Motor',
      );

      // Even if channel title accidentally mentions "Madrid" (e.g. Madrid F1 GP presentation)
      const deceptiveMotorChannel = ChannelEntity(
        id: 'deceptive-f1',
        name: 'F1 Madrid Grand Prix Preview Show',
        urlStream: 'https://stream.example.com/f1_madrid.m3u8',
        category: 'Motor',
      );

      expect(matcher.calculateMatchScore(match: footballMatch, channel: motorChannel1), equals(0.0));
      expect(matcher.calculateMatchScore(match: footballMatch, channel: motorChannel2), equals(0.0));
      expect(matcher.calculateMatchScore(match: footballMatch, channel: deceptiveMotorChannel), equals(0.0));
    });

    test('heavily penalizes football channels for motorsport events', () {
      final f1EventMatch = MatchEntity(
        id: 'gp-spain-match',
        localTeam: 'F1 Gran Premio de España',
        awayTeam: 'Fórmula 1 Montmeló',
        leagueName: 'Fórmula 1',
        startTime: now,
        competition: SportsCompetition.f1,
        status: MatchStatus.live,
      );

      const footballChannel1 = ChannelEntity(
        id: 'fb-ch1',
        name: 'DAZN LaLiga HD',
        urlStream: 'https://stream.example.com/laliga.m3u8',
        category: 'Fútbol',
      );

      const footballChannel2 = ChannelEntity(
        id: 'fb-ch2',
        name: 'M+ Liga de Campeones UHD',
        urlStream: 'https://stream.example.com/champions.m3u8',
        category: 'Fútbol',
      );

      expect(matcher.calculateMatchScore(match: f1EventMatch, channel: footballChannel1), equals(0.0));
      expect(matcher.calculateMatchScore(match: f1EventMatch, channel: footballChannel2), equals(0.0));
    });
  });

  group('SportsFuzzyMatcher - EPG Schedule Correlation', () {
    final eventTime = DateTime.utc(2026, 11, 22, 21, 0);

    final match = MatchEntity(
      id: 'm-epg',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      leagueName: 'LaLiga EA Sports',
      startTime: eventTime,
      competition: SportsCompetition.laLiga,
      status: MatchStatus.live,
    );

    test('boosts score significantly when EPG title mentions teams and time aligns with T_event ± 2h', () {
      const channel = ChannelEntity(
        id: 'ch-epg-ok',
        name: 'DAZN LaLiga HD',
        urlStream: 'https://stream.example.com/stream.m3u8',
        category: 'Deportes',
      );

      final matchingEpg = EpgProgrammeEntity(
        channelId: 'ch-epg-ok',
        title: 'Fútbol: Real Madrid vs FC Barcelona en Directo',
        description: 'LaLiga EA Sports jornada 14 desde el Santiago Bernabéu',
        start: eventTime.subtract(const Duration(minutes: 30)), // 20:30 (within ± 2h)
        stop: eventTime.add(const Duration(hours: 2, minutes: 15)), // 23:15
      );

      final scoreWithoutEpg = matcher.calculateMatchScore(
        match: match,
        channel: channel,
      );

      final scoreWithEpg = matcher.calculateMatchScore(
        match: match,
        channel: channel,
        epgProgramme: matchingEpg,
        currentTime: eventTime.add(const Duration(minutes: 30)),
      );

      expect(scoreWithEpg, greaterThan(scoreWithoutEpg));
      expect(scoreWithEpg, greaterThanOrEqualTo(95.0));
    });

    test('heavily penalizes score when EPG schedule shows unrelated news / telenovela during live match', () {
      const channel = ChannelEntity(
        id: 'ch-epg-unrelated',
        name: 'Canal General Deportes TV',
        urlStream: 'https://stream.example.com/stream.m3u8',
        category: 'General',
      );

      final unrelatedNewsEpg = EpgProgrammeEntity(
        channelId: 'ch-epg-unrelated',
        title: 'Telediario 2 Fin de Semana y El Tiempo',
        description: 'Noticias nacionales e internacionales',
        start: eventTime.subtract(const Duration(minutes: 15)),
        stop: eventTime.add(const Duration(minutes: 45)),
      );

      final scoreWithNews = matcher.calculateMatchScore(
        match: match,
        channel: channel,
        epgProgramme: unrelatedNewsEpg,
        currentTime: eventTime.add(const Duration(minutes: 10)),
      );

      expect(scoreWithNews, lessThanOrEqualTo(10.0));

      final telenovelaEpg = EpgProgrammeEntity(
        channelId: 'ch-epg-unrelated',
        title: 'Telenovela: Pasión de Gavilanes (Capítulo 45)',
        start: eventTime.subtract(const Duration(minutes: 15)),
        stop: eventTime.add(const Duration(hours: 1)),
      );

      final scoreWithSoap = matcher.calculateMatchScore(
        match: match,
        channel: channel,
        epgProgramme: telenovelaEpg,
        currentTime: eventTime.add(const Duration(minutes: 10)),
      );

      expect(scoreWithSoap, equals(0.0));
    });
  });

  group('SportsFuzzyMatcher - Candidate Signal Ranking', () {
    final eventTime = DateTime.utc(2026, 11, 22, 21, 0);

    final match = MatchEntity(
      id: 'clasico-ranking',
      localTeam: 'Real Madrid',
      awayTeam: 'FC Barcelona',
      leagueName: 'LaLiga EA Sports',
      startTime: eventTime,
      competition: SportsCompetition.laLiga,
      status: MatchStatus.live,
    );

    test('ranks candidates correctly combining match score, quality tier, and EPG validity', () {
      // Candidate 1: DAZN LaLiga 4K with full team match (highest quality + highest match score)
      const ch1 = ChannelEntity(
        id: 'ch-1',
        name: 'DAZN LaLiga: Real Madrid - FC Barcelona 4K UHD',
        urlStream: 'https://stream.example.com/4k.m3u8',
        category: 'Deportes',
      );

      // Candidate 2: M+ LaLiga FHD with full team match
      const ch2 = ChannelEntity(
        id: 'ch-2',
        name: 'M+ LaLiga: Real Madrid vs Barcelona 1080p FHD',
        urlStream: 'https://stream.example.com/fhd.m3u8',
        category: 'Deportes',
      );

      // Candidate 3: Movistar Deportes 720p HD with one team match
      const ch3 = ChannelEntity(
        id: 'ch-3',
        name: 'Movistar Deportes: Real Madrid HD 720p',
        urlStream: 'https://stream.example.com/hd.m3u8',
        category: 'Deportes',
      );

      // Candidate 4: DAZN F1 (motor channel - anti-collision penalty)
      const ch4 = ChannelEntity(
        id: 'ch-4',
        name: 'DAZN F1 4K Live',
        urlStream: 'https://stream.example.com/f1.m3u8',
        category: 'Motor',
      );

      // Candidate 5: Canal General with soap opera in EPG
      final ch5 = ChannelEntity(
        id: 'ch-5',
        name: 'Canal Entretenimiento HD',
        urlStream: 'https://stream.example.com/soap.m3u8',
        category: 'Entretenimiento',
        currentProgramme: EpgProgrammeEntity(
          channelId: 'ch-5',
          title: 'Telenovela de la Noche',
          start: eventTime.subtract(const Duration(minutes: 30)),
          stop: eventTime.add(const Duration(hours: 1)),
        ),
      );

      final candidates = [ch3, ch4, ch5, ch1, ch2];

      final ranked = matcher.rankCandidateSignals(
        match: match,
        channels: candidates,
        currentTime: eventTime,
      );

      // Broken / penalized channels (ch4, ch5) must be excluded or filtered
      expect(ranked.isNotEmpty, isTrue);
      expect(ranked.any((s) => s.id == 'ch-4'), isFalse);
      expect(ranked.any((s) => s.id == 'ch-5'), isFalse);

      // ch1 (4K) ranks #1
      expect(ranked.first.id, 'ch-1');
      expect(ranked.first.tier, SignalQualityTier.tier4K);

      // ch2 (FHD) ranks #2
      expect(ranked[1].id, 'ch-2');
      expect(ranked[1].tier, SignalQualityTier.tierFHD);

      // ch3 (HD) ranks #3
      expect(ranked[2].id, 'ch-3');
      expect(ranked[2].tier, SignalQualityTier.tierHD);
    });
  });
}
