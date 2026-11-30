import '../entities/match_entity.dart';
import '../entities/motorsport_event.dart';
import '../entities/sports_competition.dart';

abstract class SportsRepository {
  Future<List<MatchEntity>> getFootballMatches({
    String? competitionCode,
    DateTime? date,
  });

  Stream<List<MatchEntity>> watchLiveScores();

  Future<List<MotorsportEvent>> getMotorsportEvents({
    required SportsCompetition competition,
  });

  Future<void> toggleFavoriteEvent(String eventId);

  Future<Set<String>> getFavoriteEventIds();
}
