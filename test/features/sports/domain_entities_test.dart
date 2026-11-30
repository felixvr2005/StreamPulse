import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/alternative_signal_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/camera_feed_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/match_entity.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/motorsport_event.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/signal_quality_tier.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/sports_competition.dart';
import 'package:iptv_stream_app/features/sports/domain/entities/sports_event_status.dart';

void main() {
  group('SportsCompetition Domain Entity Tests', () {
    test('defines all 6 major football competitions with code, display name, and icon', () {
      // LaLiga
      expect(SportsCompetition.laLiga.code, 'PD');
      expect(SportsCompetition.laLiga.displayName, 'LaLiga EA Sports');
      expect(SportsCompetition.laLiga.icon, contains('laliga'));
      expect(SportsCompetition.laLiga.isFootball, isTrue);
      expect(SportsCompetition.laLiga.isMotorsport, isFalse);

      // Champions League
      expect(SportsCompetition.championsLeague.code, 'CL');
      expect(SportsCompetition.championsLeague.displayName, 'UEFA Champions League');
      expect(SportsCompetition.championsLeague.icon, contains('champions'));
      expect(SportsCompetition.championsLeague.isFootball, isTrue);
      expect(SportsCompetition.championsLeague.isMotorsport, isFalse);

      // Premier League
      expect(SportsCompetition.premierLeague.code, 'PL');
      expect(SportsCompetition.premierLeague.displayName, 'Premier League');
      expect(SportsCompetition.premierLeague.icon, contains('premier'));
      expect(SportsCompetition.premierLeague.isFootball, isTrue);
      expect(SportsCompetition.premierLeague.isMotorsport, isFalse);

      // Serie A
      expect(SportsCompetition.serieA.code, 'SA');
      expect(SportsCompetition.serieA.displayName, 'Serie A');
      expect(SportsCompetition.serieA.icon, contains('serie_a'));
      expect(SportsCompetition.serieA.isFootball, isTrue);
      expect(SportsCompetition.serieA.isMotorsport, isFalse);

      // Bundesliga
      expect(SportsCompetition.bundesliga.code, 'BL1');
      expect(SportsCompetition.bundesliga.displayName, 'Bundesliga');
      expect(SportsCompetition.bundesliga.icon, contains('bundesliga'));
      expect(SportsCompetition.bundesliga.isFootball, isTrue);
      expect(SportsCompetition.bundesliga.isMotorsport, isFalse);

      // Copa del Rey
      expect(SportsCompetition.copaDelRey.code, 'CDR');
      expect(SportsCompetition.copaDelRey.displayName, 'Copa del Rey');
      expect(SportsCompetition.copaDelRey.icon, contains('copa_del_rey'));
      expect(SportsCompetition.copaDelRey.isFootball, isTrue);
      expect(SportsCompetition.copaDelRey.isMotorsport, isFalse);
    });

    test('defines motorsport categories (F1 and MotoGP) with correct classification', () {
      // Formula 1
      expect(SportsCompetition.f1.code, 'F1');
      expect(SportsCompetition.f1.displayName, 'Fórmula 1');
      expect(SportsCompetition.f1.icon, contains('f1'));
      expect(SportsCompetition.f1.isMotorsport, isTrue);
      expect(SportsCompetition.f1.isFootball, isFalse);

      // MotoGP
      expect(SportsCompetition.motogp.code, 'MOTOGP');
      expect(SportsCompetition.motogp.displayName, 'MotoGP');
      expect(SportsCompetition.motogp.icon, contains('motogp'));
      expect(SportsCompetition.motogp.isMotorsport, isTrue);
      expect(SportsCompetition.motogp.isFootball, isFalse);
    });

    test('fromCode parses valid codes case-insensitively and returns correct enum', () {
      expect(SportsCompetition.fromCode('PD'), SportsCompetition.laLiga);
      expect(SportsCompetition.fromCode('pd'), SportsCompetition.laLiga);
      expect(SportsCompetition.fromCode('CL'), SportsCompetition.championsLeague);
      expect(SportsCompetition.fromCode('cl'), SportsCompetition.championsLeague);
      expect(SportsCompetition.fromCode('F1'), SportsCompetition.f1);
      expect(SportsCompetition.fromCode('f1'), SportsCompetition.f1);
      expect(SportsCompetition.fromCode('MOTOGP'), SportsCompetition.motogp);
    });

    test('tryFromCode returns null for unrecognized competition codes', () {
      expect(SportsCompetition.tryFromCode('UNKNOWN'), isNull);
      expect(SportsCompetition.tryFromCode(''), isNull);
      expect(SportsCompetition.tryFromCode(null), isNull);
    });
  });

  group('SportsEventStatus Domain Entity Tests', () {
    test('supports all major statuses: upcoming, live, finished, postponed', () {
      final upcoming = SportsEventStatus.upcoming(DateTime(2026, 11, 22, 21, 0));
      expect(upcoming.isUpcoming, isTrue);
      expect(upcoming.isLive, isFalse);
      expect(upcoming.isFinished, isFalse);
      expect(upcoming.isPostponed, isFalse);
      expect(upcoming.state, SportsEventStateType.upcoming);

      final live = const SportsEventStatus.live(period: SportsPeriod.firstHalf, minute: 32);
      expect(live.isLive, isTrue);
      expect(live.isUpcoming, isFalse);
      expect(live.state, SportsEventStateType.live);

      final finished = const SportsEventStatus.finished();
      expect(finished.isFinished, isTrue);
      expect(finished.isLive, isFalse);
      expect(finished.state, SportsEventStateType.finished);

      final postponed = const SportsEventStatus.postponed();
      expect(postponed.isPostponed, isTrue);
      expect(postponed.isLive, isFalse);
      expect(postponed.state, SportsEventStateType.postponed);
    });

    test('formats regular elapsed minute correctly (e.g. 68\')', () {
      final statusFirstHalf = const SportsEventStatus.live(
        period: SportsPeriod.firstHalf,
        minute: 24,
      );
      expect(statusFirstHalf.formattedDisplay, "24'");

      final statusSecondHalf = const SportsEventStatus.live(
        period: SportsPeriod.secondHalf,
        minute: 68,
      );
      expect(statusSecondHalf.formattedDisplay, "68'");
    });

    test('formats stoppage / injury time correctly (e.g. 90+3\', 45+2\')', () {
      final firstHalfAdded = const SportsEventStatus.live(
        period: SportsPeriod.firstHalf,
        minute: 45,
        extraMinute: 2,
      );
      expect(firstHalfAdded.formattedDisplay, "45+2'");

      final secondHalfAdded = const SportsEventStatus.live(
        period: SportsPeriod.secondHalf,
        minute: 90,
        extraMinute: 3,
      );
      expect(secondHalfAdded.formattedDisplay, "90+3'");
    });

    test('formats special period indicators (HT, PEN, FT, Aplazado)', () {
      final ht = const SportsEventStatus.halfTime();
      expect(ht.formattedDisplay, 'HT');
      expect(ht.period, SportsPeriod.halfTime);
      expect(ht.isLive, isTrue);

      final pen = const SportsEventStatus.live(period: SportsPeriod.penalties);
      expect(pen.formattedDisplay, 'PEN');
      expect(pen.period, SportsPeriod.penalties);

      final ft = const SportsEventStatus.finished();
      expect(ft.formattedDisplay, 'FT');

      final postponed = const SportsEventStatus.postponed();
      expect(postponed.formattedDisplay, 'Aplazado');
    });

    test('formats upcoming match display with local time (e.g. Próximo 21:00)', () {
      final scheduledTime = DateTime(2026, 11, 22, 21, 0);
      final upcoming = SportsEventStatus.upcoming(scheduledTime);
      expect(upcoming.formattedDisplay, 'Próximo 21:00');
    });

    test('formats motorsport lap counters (e.g. 44/71) and tracks lap progress', () {
      final motorsportStatus = const SportsEventStatus.motorsportLive(
        currentLap: 44,
        totalLaps: 71,
      );
      expect(motorsportStatus.isLive, isTrue);
      expect(motorsportStatus.currentLap, 44);
      expect(motorsportStatus.totalLaps, 71);
      expect(motorsportStatus.formattedDisplay, '44/71');
      expect(motorsportStatus.formattedLapCounter, '44/71');
      expect(motorsportStatus.lapProgress, closeTo(44 / 71, 0.001));
    });

    test('supports value equality and copyWith immutability', () {
      final status1 = const SportsEventStatus.live(
        period: SportsPeriod.secondHalf,
        minute: 68,
      );
      final status2 = const SportsEventStatus.live(
        period: SportsPeriod.secondHalf,
        minute: 68,
      );
      expect(status1, equals(status2));
      expect(status1.hashCode, equals(status2.hashCode));

      final updated = status1.copyWith(minute: 69);
      expect(updated.minute, 69);
      expect(updated.period, SportsPeriod.secondHalf);
      expect(status1.minute, 68); // Original is unchanged
    });
  });

  group('MatchEntity Domain Entity Tests', () {
    final utcStartTime = DateTime.utc(2026, 11, 22, 20, 0); // 20:00 UTC

    test('formats local start time and local date according to device timezone', () {
      final match = MatchEntity(
        id: 'match-1',
        localTeam: 'Real Madrid',
        awayTeam: 'FC Barcelona',
        leagueName: 'LaLiga EA Sports',
        startTime: utcStartTime,
        competition: SportsCompetition.laLiga,
      );

      final expectedLocal = utcStartTime.toLocal();
      final expectedHour = expectedLocal.hour.toString().padLeft(2, '0');
      final expectedMinute = expectedLocal.minute.toString().padLeft(2, '0');
      final expectedTime = '$expectedHour:$expectedMinute';

      final expectedYear = expectedLocal.year.toString();
      final expectedMonth = expectedLocal.month.toString().padLeft(2, '0');
      final expectedDay = expectedLocal.day.toString().padLeft(2, '0');
      final expectedDate = '$expectedYear-$expectedMonth-$expectedDay';

      expect(match.formattedLocalStartTime, expectedTime);
      expect(match.formattedLocalDate, expectedDate);
    });

    test('handles score parsing and exposes structured home and away scores', () {
      final matchWithScore = MatchEntity(
        id: 'match-2',
        localTeam: 'Real Madrid',
        awayTeam: 'Manchester City',
        leagueName: 'UEFA Champions League',
        startTime: utcStartTime,
        score: '2 - 1',
        homeScore: 2,
        awayScore: 1,
        status: MatchStatus.live,
        eventStatus: const SportsEventStatus.live(
          period: SportsPeriod.secondHalf,
          minute: 68,
        ),
      );

      expect(matchWithScore.score, '2 - 1');
      expect(matchWithScore.homeScore, 2);
      expect(matchWithScore.awayScore, 1);
      expect(matchWithScore.isLive, isTrue);
      expect(matchWithScore.eventStatus?.formattedDisplay, "68'");
    });

    test('handles null score and upcoming match gracefully', () {
      final upcomingMatch = MatchEntity(
        id: 'match-3',
        localTeam: 'Atlético de Madrid',
        awayTeam: 'Sevilla',
        leagueName: 'LaLiga EA Sports',
        startTime: utcStartTime,
        status: MatchStatus.upcoming,
        eventStatus: SportsEventStatus.upcoming(utcStartTime.toLocal()),
      );

      expect(upcomingMatch.score, isNull);
      expect(upcomingMatch.homeScore, isNull);
      expect(upcomingMatch.awayScore, isNull);
      expect(upcomingMatch.isLive, isFalse);
    });

    test('supports value equality, immutability, and copyWith', () {
      final match1 = MatchEntity(
        id: 'match-4',
        localTeam: 'Arsenal',
        awayTeam: 'Chelsea',
        leagueName: 'Premier League',
        startTime: utcStartTime,
        competition: SportsCompetition.premierLeague,
      );

      final match2 = MatchEntity(
        id: 'match-4',
        localTeam: 'Arsenal',
        awayTeam: 'Chelsea',
        leagueName: 'Premier League',
        startTime: utcStartTime,
        competition: SportsCompetition.premierLeague,
      );

      expect(match1, equals(match2));
      expect(match1.hashCode, equals(match2.hashCode));

      final updatedMatch = match1.copyWith(
        score: '1 - 0',
        homeScore: 1,
        awayScore: 0,
        status: MatchStatus.live,
        broadcastLinks: [
          const StreamSource(
            label: 'DAZN 1',
            url: 'https://stream.example.com/live.m3u8',
          ),
        ],
      );

      expect(updatedMatch.id, 'match-4');
      expect(updatedMatch.score, '1 - 0');
      expect(updatedMatch.broadcastLinks.length, 1);
      expect(match1.score, isNull); // Original immutability preserved
      expect(match1.broadcastLinks, isEmpty);
    });
  });

  group('CameraFeedEntity & CameraAngleType Tests', () {
    test('CameraAngleType includes all 6 specialized angles', () {
      expect(CameraAngleType.values, containsAll([
        CameraAngleType.main,
        CameraAngleType.onboard,
        CameraAngleType.pitlane,
        CameraAngleType.timing,
        CameraAngleType.helicopter,
        CameraAngleType.driverTracker,
      ]));
    });

    test('CameraFeedEntity instantiates main world feed correctly', () {
      const source = StreamSource(
        label: 'F1 Main World Feed',
        url: 'https://stream.example.com/f1_main.m3u8',
      );

      const feed = CameraFeedEntity(
        id: 'feed-main',
        name: 'Transmisión Principal',
        angleType: CameraAngleType.main,
        streamSource: source,
      );

      expect(feed.id, 'feed-main');
      expect(feed.name, 'Transmisión Principal');
      expect(feed.angleType, CameraAngleType.main);
      expect(feed.isMain, isTrue);
      expect(feed.hasDriver, isFalse);
      expect(feed.driverNumber, isNull);
    });

    test('CameraFeedEntity supports driver-specific onboard feeds with driver number', () {
      const source = StreamSource(
        label: 'Onboard Fernando Alonso #14',
        url: 'https://stream.example.com/alonso_14.m3u8',
      );

      const feed = CameraFeedEntity(
        id: 'feed-onboard-14',
        name: 'Onboard Fernando Alonso',
        angleType: CameraAngleType.onboard,
        streamSource: source,
        driverNumber: 14,
        driverName: 'Fernando Alonso',
      );

      expect(feed.angleType, CameraAngleType.onboard);
      expect(feed.isMain, isFalse);
      expect(feed.hasDriver, isTrue);
      expect(feed.driverNumber, 14);
      expect(feed.driverName, 'Fernando Alonso');
    });

    test('CameraFeedEntity supports equality, hashCode, and copyWith', () {
      const source = StreamSource(
        label: 'Pitlane Feed',
        url: 'https://stream.example.com/pitlane.m3u8',
      );

      const feed1 = CameraFeedEntity(
        id: 'feed-pit',
        name: 'Pitlane Cam',
        angleType: CameraAngleType.pitlane,
        streamSource: source,
      );

      const feed2 = CameraFeedEntity(
        id: 'feed-pit',
        name: 'Pitlane Cam',
        angleType: CameraAngleType.pitlane,
        streamSource: source,
      );

      expect(feed1, equals(feed2));
      expect(feed1.hashCode, equals(feed2.hashCode));

      final updated = feed1.copyWith(name: 'Pitlane & Telemetry');
      expect(updated.name, 'Pitlane & Telemetry');
      expect(feed1.name, 'Pitlane Cam');
    });
  });

  group('MotorsportEvent & MotorsportSession Tests', () {
    test('MotorsportSessionType covers all official F1 & MotoGP sessions', () {
      expect(MotorsportSessionType.values, containsAll([
        MotorsportSessionType.fp1,
        MotorsportSessionType.fp2,
        MotorsportSessionType.fp3,
        MotorsportSessionType.sprintQualy,
        MotorsportSessionType.sprint,
        MotorsportSessionType.qualifying,
        MotorsportSessionType.race,
      ]));
    });

    test('MotorsportSession exposes session state, timing, and multi-camera feeds', () {
      final now = DateTime.now();
      const mainSource = StreamSource(
        label: 'Race Main',
        url: 'https://stream.example.com/race.m3u8',
      );

      final session = MotorsportSession(
        id: 'session-race-1',
        name: 'Carrera',
        type: MotorsportSessionType.race,
        startTime: now.subtract(const Duration(minutes: 30)),
        endTime: now.add(const Duration(minutes: 90)),
        totalLaps: 66,
        cameraFeeds: const [
          CameraFeedEntity(
            id: 'c1',
            name: 'Señal Principal',
            angleType: CameraAngleType.main,
            streamSource: mainSource,
          ),
        ],
        isLive: true,
        isFinished: false,
      );

      expect(session.name, 'Carrera');
      expect(session.type, MotorsportSessionType.race);
      expect(session.isLive, isTrue);
      expect(session.isFinished, isFalse);
      expect(session.totalLaps, 66);
      expect(session.cameraFeeds.length, 1);
      expect(session.cameraFeeds.first.isMain, isTrue);
    });

    test('MotorsportEvent resolves current live session or next upcoming session correctly', () {
      final now = DateTime.now();

      final fp1 = MotorsportSession(
        id: 'fp1',
        name: 'Prácticas Libres 1',
        type: MotorsportSessionType.fp1,
        startTime: now.subtract(const Duration(hours: 24)),
        isLive: false,
        isFinished: true,
      );

      final qualy = MotorsportSession(
        id: 'qualy',
        name: 'Clasificación',
        type: MotorsportSessionType.qualifying,
        startTime: now.subtract(const Duration(minutes: 20)),
        isLive: true,
        isFinished: false,
      );

      final race = MotorsportSession(
        id: 'race',
        name: 'Carrera',
        type: MotorsportSessionType.race,
        startTime: now.add(const Duration(hours: 20)),
        isLive: false,
        isFinished: false,
      );

      final event = MotorsportEvent(
        id: 'gp-spain-2026',
        name: 'Gran Premio de España',
        competition: SportsCompetition.f1,
        circuitName: 'Circuit de Barcelona-Catalunya',
        country: 'España',
        countryFlag: '🇪🇸',
        sessions: [fp1, qualy, race],
        totalLaps: 66,
      );

      expect(event.competition, SportsCompetition.f1);
      expect(event.isLive, isTrue);
      expect(event.currentSession?.id, 'qualy');
      expect(event.currentOrNextSession?.id, 'qualy');

      // When qualy finishes and race is upcoming
      final finishedQualy = qualy.copyWith(isLive: false, isFinished: true);
      final eventBeforeRace = event.copyWith(
        sessions: [fp1, finishedQualy, race],
      );

      expect(eventBeforeRace.isLive, isFalse);
      expect(eventBeforeRace.currentSession, isNull);
      expect(eventBeforeRace.nextSession?.id, 'race');
      expect(eventBeforeRace.currentOrNextSession?.id, 'race');
    });

    test('MotorsportEvent returns last session when all sessions have finished', () {
      final now = DateTime.now();
      final finishedRace = MotorsportSession(
        id: 'race',
        name: 'Carrera',
        type: MotorsportSessionType.race,
        startTime: now.subtract(const Duration(hours: 3)),
        isLive: false,
        isFinished: true,
      );

      final event = MotorsportEvent(
        id: 'gp-monaco',
        name: 'Gran Premio de Mónaco',
        competition: SportsCompetition.f1,
        circuitName: 'Circuit de Monaco',
        country: 'Mónaco',
        countryFlag: '🇲🇨',
        sessions: [finishedRace],
      );

      expect(event.currentSession, isNull);
      expect(event.nextSession, isNull);
      expect(event.currentOrNextSession?.id, 'race');
    });
  });

  group('SignalQualityTier & AlternativeSignalEntity Tests', () {
    test('SignalQualityTier identifies tiers by pixel height', () {
      expect(SignalQualityTier.fromResolution(height: 2160), SignalQualityTier.tier4K);
      expect(SignalQualityTier.fromResolution(height: 1080), SignalQualityTier.tierFHD);
      expect(SignalQualityTier.fromResolution(height: 720), SignalQualityTier.tierHD);
      expect(SignalQualityTier.fromResolution(height: 576), SignalQualityTier.tierBackup);
      expect(SignalQualityTier.fromResolution(height: 480), SignalQualityTier.tierBackup);
    });

    test('SignalQualityTier identifies tiers by stream label keywords', () {
      expect(SignalQualityTier.fromResolution(label: 'DAZN 1 [4K UHD 2160p]'), SignalQualityTier.tier4K);
      expect(SignalQualityTier.fromResolution(label: 'Movistar LaLiga 1080p FHD'), SignalQualityTier.tierFHD);
      expect(SignalQualityTier.fromResolution(label: 'Teledeporte 720p HD'), SignalQualityTier.tierHD);
      expect(SignalQualityTier.fromResolution(label: 'Servidor Espejo SD Backup'), SignalQualityTier.tierBackup);
      expect(SignalQualityTier.fromResolution(label: 'Sky Sports F1 UK (International feed)'), SignalQualityTier.tierInternational);
    });

    test('SignalQualityTier enforces strict priority weight ordering', () {
      expect(SignalQualityTier.tier4K.priorityWeight, greaterThan(SignalQualityTier.tierFHD.priorityWeight));
      expect(SignalQualityTier.tierFHD.priorityWeight, greaterThan(SignalQualityTier.tierHD.priorityWeight));
      expect(SignalQualityTier.tierHD.priorityWeight, greaterThan(SignalQualityTier.tierInternational.priorityWeight));
      expect(SignalQualityTier.tierInternational.priorityWeight, greaterThan(SignalQualityTier.tierBackup.priorityWeight));
    });

    test('AlternativeSignalEntity computes quality score combining tier, latency, and official broadcaster', () {
      const source4k = StreamSource(
        label: 'DAZN LaLiga 4K',
        url: 'https://stream.example.com/4k.m3u8',
      );

      final score4kOfficial = AlternativeSignalEntity.calculateQualityScore(
        tier: SignalQualityTier.tier4K,
        latencyMs: 80,
        isOfficialBroadcaster: true,
      );

      final scoreFhdUnofficial = AlternativeSignalEntity.calculateQualityScore(
        tier: SignalQualityTier.tierFHD,
        latencyMs: 250,
        isOfficialBroadcaster: false,
      );

      expect(score4kOfficial, greaterThan(scoreFhdUnofficial));

      final signal = AlternativeSignalEntity(
        id: 'alt-1',
        name: 'DAZN LaLiga 4K Directo',
        streamSource: source4k,
        tier: SignalQualityTier.tier4K,
        latencyMs: 80,
        qualityScore: score4kOfficial,
        broadcaster: 'DAZN',
        resolution: '3840x2160',
        bitrateKbps: 15000,
      );

      expect(signal.tier, SignalQualityTier.tier4K);
      expect(signal.latencyMs, 80);
      expect(signal.qualityScore, score4kOfficial);
      expect(signal.resolution, '3840x2160');
      expect(signal.bitrateKbps, 15000);
    });

    test('AlternativeSignalEntity sorts candidates descending by quality score', () {
      const source = StreamSource(label: 'Stream', url: 'https://example.com/stream.m3u8');

      const highSignal = AlternativeSignalEntity(
        id: 's-high',
        name: 'High Quality 4K',
        streamSource: source,
        tier: SignalQualityTier.tier4K,
        latencyMs: 70,
        qualityScore: 95.0,
      );

      const midSignal = AlternativeSignalEntity(
        id: 's-mid',
        name: 'Mid Quality FHD',
        streamSource: source,
        tier: SignalQualityTier.tierFHD,
        latencyMs: 120,
        qualityScore: 78.0,
      );

      const lowSignal = AlternativeSignalEntity(
        id: 's-low',
        name: 'Low Quality HD',
        streamSource: source,
        tier: SignalQualityTier.tierHD,
        latencyMs: 400,
        qualityScore: 50.0,
      );

      final list = [midSignal, lowSignal, highSignal];
      list.sort(); // Natural ordering should sort highest qualityScore first

      expect(list.first.id, 's-high');
      expect(list[1].id, 's-mid');
      expect(list.last.id, 's-low');
    });
  });
}
