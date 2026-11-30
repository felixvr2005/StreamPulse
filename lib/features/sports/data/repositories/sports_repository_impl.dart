import 'dart:async';
import '../../../../core/network/header_profile.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../domain/entities/camera_feed_entity.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/entities/motorsport_event.dart';
import '../../domain/entities/sports_competition.dart';
import '../../domain/entities/sports_event_status.dart';
import '../../domain/repositories/sports_repository.dart';

class SportsRepositoryImpl implements SportsRepository {
  final Set<String> _favoriteIds = {};
  final StreamController<List<MatchEntity>> _liveScoreController =
      StreamController<List<MatchEntity>>.broadcast();
  Timer? _tickerTimer;

  SportsRepositoryImpl() {
    _startLiveScoreTicker();
  }

  void _startLiveScoreTicker() {
    _tickerTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _liveScoreController.add(_getBaseFootballMatches());
    });
  }

  void dispose() {
    _tickerTimer?.cancel();
    _liveScoreController.close();
  }

  @override
  Future<List<MatchEntity>> getFootballMatches({
    String? competitionCode,
    DateTime? date,
  }) async {
    final all = _getBaseFootballMatches();
    if (competitionCode == null || competitionCode.isEmpty || competitionCode == 'Todas') {
      return all;
    }
    return all.where((m) {
      if (m.competition?.code == competitionCode) return true;
      if (m.competition?.displayName.toLowerCase() == competitionCode.toLowerCase()) return true;
      if (m.leagueName.toLowerCase().contains(competitionCode.toLowerCase())) return true;
      return false;
    }).toList();
  }

  @override
  Stream<List<MatchEntity>> watchLiveScores() {
    return _liveScoreController.stream;
  }

  @override
  Future<List<MotorsportEvent>> getMotorsportEvents({
    required SportsCompetition competition,
  }) async {
    if (competition == SportsCompetition.f1) {
      return [_f1SpainGp, _f1MonacoGp];
    }
    return [_motoGpJerezGp];
  }

  @override
  Future<void> toggleFavoriteEvent(String eventId) async {
    if (_favoriteIds.contains(eventId)) {
      _favoriteIds.remove(eventId);
    } else {
      _favoriteIds.add(eventId);
    }
  }

  @override
  Future<Set<String>> getFavoriteEventIds() async {
    return Set.unmodifiable(_favoriteIds);
  }

  List<MatchEntity> _getBaseFootballMatches() {
    final now = DateTime.now();

    return [
      MatchEntity(
        id: 'ucl-1',
        leagueName: 'UEFA Champions League',
        competition: SportsCompetition.championsLeague,
        localTeam: 'Real Madrid',
        awayTeam: 'Manchester City',
        localBadgeUrl: 'https://crests.football-data.org/86.png',
        awayBadgeUrl: 'https://crests.football-data.org/65.png',
        status: MatchStatus.live,
        score: '2 - 1',
        homeScore: 2,
        awayScore: 1,
        startTime: now.subtract(const Duration(minutes: 68)),
        eventStatus: const SportsEventStatus.live(
          period: SportsPeriod.secondHalf,
          minute: 68,
        ),
        isFavorite: _favoriteIds.contains('ucl-1'),
      ),
      MatchEntity(
        id: 'ucl-2',
        leagueName: 'UEFA Champions League',
        competition: SportsCompetition.championsLeague,
        localTeam: 'FC Barcelona',
        awayTeam: 'Bayern Múnich',
        localBadgeUrl: 'https://crests.football-data.org/81.png',
        awayBadgeUrl: 'https://crests.football-data.org/5.png',
        status: MatchStatus.live,
        score: '1 - 1',
        homeScore: 1,
        awayScore: 1,
        startTime: now.subtract(const Duration(minutes: 42)),
        eventStatus: const SportsEventStatus.live(
          period: SportsPeriod.firstHalf,
          minute: 42,
        ),
        isFavorite: _favoriteIds.contains('ucl-2'),
      ),
      MatchEntity(
        id: 'laliga-1',
        leagueName: 'LaLiga EA Sports',
        competition: SportsCompetition.laLiga,
        localTeam: 'Atlético de Madrid',
        awayTeam: 'Sevilla FC',
        localBadgeUrl: 'https://crests.football-data.org/78.png',
        awayBadgeUrl: 'https://crests.football-data.org/559.png',
        status: MatchStatus.live,
        score: '2 - 0',
        homeScore: 2,
        awayScore: 0,
        startTime: now.subtract(const Duration(minutes: 75)),
        eventStatus: const SportsEventStatus.live(
          period: SportsPeriod.secondHalf,
          minute: 75,
        ),
        isFavorite: _favoriteIds.contains('laliga-1'),
      ),
      MatchEntity(
        id: 'prem-1',
        leagueName: 'Premier League',
        competition: SportsCompetition.premierLeague,
        localTeam: 'Arsenal',
        awayTeam: 'Liverpool',
        localBadgeUrl: 'https://crests.football-data.org/57.png',
        awayBadgeUrl: 'https://crests.football-data.org/64.png',
        status: MatchStatus.live,
        score: '2 - 2',
        homeScore: 2,
        awayScore: 2,
        startTime: now.subtract(const Duration(minutes: 62)),
        eventStatus: const SportsEventStatus.live(
          period: SportsPeriod.secondHalf,
          minute: 62,
        ),
        isFavorite: _favoriteIds.contains('prem-1'),
      ),
      MatchEntity(
        id: 'laliga-up-1',
        leagueName: 'LaLiga EA Sports',
        competition: SportsCompetition.laLiga,
        localTeam: 'Real Madrid',
        awayTeam: 'FC Barcelona',
        localBadgeUrl: 'https://crests.football-data.org/86.png',
        awayBadgeUrl: 'https://crests.football-data.org/81.png',
        status: MatchStatus.upcoming,
        startTime: now.add(const Duration(hours: 3)),
        eventStatus: SportsEventStatus.upcoming(now.add(const Duration(hours: 3))),
        isFavorite: _favoriteIds.contains('laliga-up-1'),
      ),
      MatchEntity(
        id: 'laliga-up-2',
        leagueName: 'LaLiga EA Sports',
        competition: SportsCompetition.laLiga,
        localTeam: 'Real Betis',
        awayTeam: 'Valencia CF',
        localBadgeUrl: 'https://crests.football-data.org/90.png',
        awayBadgeUrl: 'https://crests.football-data.org/95.png',
        status: MatchStatus.upcoming,
        startTime: now.add(const Duration(hours: 5)),
        eventStatus: SportsEventStatus.upcoming(now.add(const Duration(hours: 5))),
        isFavorite: _favoriteIds.contains('laliga-up-2'),
      ),
      MatchEntity(
        id: 'ucl-fin-1',
        leagueName: 'UEFA Champions League',
        competition: SportsCompetition.championsLeague,
        localTeam: 'Paris Saint-Germain',
        awayTeam: 'Borussia Dortmund',
        localBadgeUrl: 'https://crests.football-data.org/524.png',
        awayBadgeUrl: 'https://crests.football-data.org/4.png',
        status: MatchStatus.finished,
        score: '2 - 0',
        homeScore: 2,
        awayScore: 0,
        startTime: now.subtract(const Duration(hours: 4)),
        eventStatus: const SportsEventStatus.finished(),
        isFavorite: _favoriteIds.contains('ucl-fin-1'),
      ),
    ];
  }

  static final MotorsportEvent _f1SpainGp = MotorsportEvent(
    id: 'f1-spain-gp',
    name: 'Gran Premio de España (F1)',
    competition: SportsCompetition.f1,
    circuitName: 'Circuit de Barcelona-Catalunya',
    country: 'España',
    countryFlag: '🇪🇸',
    totalLaps: 66,
    sessions: [
      MotorsportSession(
        id: 'f1-spain-fp1',
        name: 'Libres 1',
        type: MotorsportSessionType.fp1,
        startTime: DateTime.now().subtract(const Duration(days: 2)),
        isLive: false,
        isFinished: true,
      ),
      MotorsportSession(
        id: 'f1-spain-qualy',
        name: 'Clasificación',
        type: MotorsportSessionType.qualifying,
        startTime: DateTime.now().subtract(const Duration(days: 1)),
        isLive: false,
        isFinished: true,
      ),
      MotorsportSession(
        id: 'f1-spain-race',
        name: 'Carrera Oficial (En Vivo)',
        type: MotorsportSessionType.race,
        startTime: DateTime.now().subtract(const Duration(minutes: 35)),
        totalLaps: 66,
        isLive: true,
        isFinished: false,
        cameraFeeds: const [
          CameraFeedEntity(
            id: 'c-main',
            name: 'Señal Principal 4K',
            angleType: CameraAngleType.main,
            streamSource: StreamSource(
              label: 'Señal Principal F1 HD',
              url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
          CameraFeedEntity(
            id: 'c-onboard-14',
            name: 'Onboard Fernando Alonso #14',
            angleType: CameraAngleType.onboard,
            driverNumber: 14,
            driverName: 'Fernando Alonso',
            streamSource: StreamSource(
              label: 'Onboard Alonso #14 HD',
              url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
          CameraFeedEntity(
            id: 'c-pitlane',
            name: 'Pit Lane & Boxes',
            angleType: CameraAngleType.pitlane,
            streamSource: StreamSource(
              label: 'Pitlane & Telemetría HD',
              url: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
          CameraFeedEntity(
            id: 'c-timing',
            name: 'Tabla de Tiempos & Sectores',
            angleType: CameraAngleType.timing,
            streamSource: StreamSource(
              label: 'Live Timing Data Screen',
              url: 'https://rtvelivestream.rtve.es/rtvesec/la1/la1_main_dvr.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
        ],
      ),
    ],
  );

  static final MotorsportEvent _f1MonacoGp = MotorsportEvent(
    id: 'f1-monaco-gp',
    name: 'Gran Premio de Mónaco (F1)',
    competition: SportsCompetition.f1,
    circuitName: 'Circuit de Monaco',
    country: 'Mónaco',
    countryFlag: '🇲🇨',
    totalLaps: 78,
    sessions: [
      MotorsportSession(
        id: 'f1-monaco-race',
        name: 'Carrera Oficial',
        type: MotorsportSessionType.race,
        startTime: DateTime.now().add(const Duration(days: 7)),
        totalLaps: 78,
        isLive: false,
        isFinished: false,
      ),
    ],
  );

  static final MotorsportEvent _motoGpJerezGp = MotorsportEvent(
    id: 'motogp-jerez-gp',
    name: 'Gran Premio de España (MotoGP)',
    competition: SportsCompetition.motogp,
    circuitName: 'Circuito de Jerez-Ángel Nieto',
    country: 'España',
    countryFlag: '🇪🇸',
    totalLaps: 25,
    sessions: [
      MotorsportSession(
        id: 'moto-jerez-sprint',
        name: 'Carrera Sprint',
        type: MotorsportSessionType.sprint,
        startTime: DateTime.now().subtract(const Duration(days: 1)),
        isLive: false,
        isFinished: true,
      ),
      MotorsportSession(
        id: 'moto-jerez-race',
        name: 'Gran Carrera MotoGP (En Vivo)',
        type: MotorsportSessionType.race,
        startTime: DateTime.now().subtract(const Duration(minutes: 20)),
        totalLaps: 25,
        isLive: true,
        isFinished: false,
        cameraFeeds: const [
          CameraFeedEntity(
            id: 'c-moto-main',
            name: 'Señal Principal MotoGP',
            angleType: CameraAngleType.main,
            streamSource: StreamSource(
              label: 'Señal Principal MotoGP HD',
              url: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
          CameraFeedEntity(
            id: 'c-moto-onboard-93',
            name: 'Onboard Marc Márquez #93',
            angleType: CameraAngleType.onboard,
            driverNumber: 93,
            driverName: 'Marc Márquez',
            streamSource: StreamSource(
              label: 'Onboard Márquez #93 HD',
              url: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
              headerProfile: HeaderProfile.sportsLive,
            ),
          ),
        ],
      ),
    ],
  );
}
