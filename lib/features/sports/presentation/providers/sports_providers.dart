import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/repositories/sports_repository_impl.dart';
import '../../data/services/sports_pre_warm_service.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/entities/motorsport_event.dart';
import '../../domain/entities/sports_competition.dart';
import '../../domain/repositories/sports_repository.dart';
import '../../domain/services/sports_fuzzy_matcher.dart';

final sportsRepositoryProvider = Provider<SportsRepository>((ref) {
  final repo = SportsRepositoryImpl();
  ref.onDispose(repo.dispose);
  return repo;
});

final sportsFuzzyMatcherProvider = Provider<SportsFuzzyMatcher>((ref) {
  return const SportsFuzzyMatcher();
});

final sportsPreWarmServiceProvider = Provider<SportsPreWarmService>((ref) {
  final dio = ref.watch(apiDioProvider);
  return SportsPreWarmService(dio: dio);
});

class FavoriteSportsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    _loadFavorites();
    return {};
  }

  Future<void> _loadFavorites() async {
    final repo = ref.read(sportsRepositoryProvider);
    state = await repo.getFavoriteEventIds();
  }

  Future<void> toggleFavorite(String eventId) async {
    final repo = ref.read(sportsRepositoryProvider);
    await repo.toggleFavoriteEvent(eventId);
    state = await repo.getFavoriteEventIds();
  }
}

final favoriteSportsEventsProvider =
    NotifierProvider<FavoriteSportsNotifier, Set<String>>(FavoriteSportsNotifier.new);

final footballMatchesProvider =
    FutureProvider.family<List<MatchEntity>, String?>((ref, competition) async {
  final repo = ref.watch(sportsRepositoryProvider);
  return repo.getFootballMatches(competitionCode: competition);
});

final motorsportEventsProvider =
    FutureProvider.family<List<MotorsportEvent>, SportsCompetition>((ref, competition) async {
  final repo = ref.watch(sportsRepositoryProvider);
  return repo.getMotorsportEvents(competition: competition);
});
