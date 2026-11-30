import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/core/architecture/swr/swr_cache_manager.dart';
import 'package:iptv_stream_app/features/vod/data/repositories/cinema_reminder_repository_impl.dart';
import 'package:iptv_stream_app/features/vod/data/services/cinema_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/cinema_release_status.dart';
import 'package:iptv_stream_app/features/vod/domain/repositories/cinema_reminder_repository.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/cinema_hub_notifier.dart';

class MockCinemaCatalogService extends Mock implements CinemaCatalogService {}
class MockSwrCacheManager extends Mock implements SwrCacheManager {}
class MockCinemaReminderRepository extends Mock implements CinemaReminderRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockCinemaCatalogService mockCatalogService;
  late MockSwrCacheManager mockCacheManager;
  late MockCinemaReminderRepository mockReminderRepo;
  late ProviderContainer container;

  final sampleNowPlaying = [
    CinemaMovie(
      id: 'tmdb:101',
      tmdbId: 101,
      title: 'Gladiator II',
      genre: 'Acción, Drama',
      status: CinemaReleaseStatus.inTheaters,
      releaseDate: DateTime(2026, 11, 15),
      rating: 8.2,
    ),
    CinemaMovie(
      id: 'tmdb:102',
      tmdbId: 102,
      title: 'Wicked',
      genre: 'Fantasía, Musical',
      status: CinemaReleaseStatus.inTheaters,
      releaseDate: DateTime(2026, 11, 22),
      rating: 7.9,
    ),
  ];

  final sampleUpcoming = [
    CinemaMovie(
      id: 'tmdb:201',
      tmdbId: 201,
      title: 'Avatar: Fire and Ash',
      genre: 'Ciencia Ficción, Aventura',
      status: CinemaReleaseStatus.upcoming,
      releaseDate: DateTime(2026, 12, 18),
      rating: 8.9,
    ),
    CinemaMovie(
      id: 'tmdb:202',
      tmdbId: 202,
      title: 'Deadpool & Wolverine 2',
      genre: 'Acción, Comedia',
      status: CinemaReleaseStatus.upcoming,
      releaseDate: DateTime(2027, 2, 14),
      rating: 8.5,
    ),
    CinemaMovie(
      id: 'tmdb:203',
      tmdbId: 203,
      title: 'Paddington in Peru',
      genre: 'Comedia, Familiar',
      status: CinemaReleaseStatus.upcoming,
      releaseDate: DateTime(2027, 1, 10),
      rating: 7.4,
    ),
  ];

  final sampleDigital = [
    CinemaMovie(
      id: 'tmdb:301',
      tmdbId: 301,
      title: 'Alien: Romulus',
      genre: 'Terror, Ciencia Ficción',
      status: CinemaReleaseStatus.digitalAvailable,
      releaseDate: DateTime(2024, 8, 16),
      rating: 7.7,
    ),
  ];

  final sampleTrending = [
    const CinemaMovie(
      id: 'tmdb:101', // Present in nowPlaying -> should be deduplicated
      tmdbId: 101,
      title: 'Gladiator II',
      genre: 'Acción, Drama',
      status: CinemaReleaseStatus.inTheaters,
      rating: 8.2,
    ),
    const CinemaMovie(
      id: 'tmdb:201', // Present in upcoming -> should be deduplicated
      tmdbId: 201,
      title: 'Avatar: Fire and Ash',
      genre: 'Ciencia Ficción',
      status: CinemaReleaseStatus.upcoming,
      rating: 8.9,
    ),
    const CinemaMovie(
      id: 'tmdb:301', // Present in digitalReleases -> should be deduplicated
      tmdbId: 301,
      title: 'Alien: Romulus',
      genre: 'Terror',
      status: CinemaReleaseStatus.digitalAvailable,
      rating: 7.7,
    ),
    const CinemaMovie(
      id: 'tmdb:401', // Unique to trending
      tmdbId: 401,
      title: 'The Substance',
      genre: 'Drama, Terror',
      status: CinemaReleaseStatus.inTheaters,
      rating: 8.1,
    ),
    const CinemaMovie(
      id: 'tmdb:402', // Unique to trending
      tmdbId: 402,
      title: 'Beetlejuice Beetlejuice',
      genre: 'Comedia, Fantasía',
      status: CinemaReleaseStatus.digitalAvailable,
      rating: 7.0,
    ),
  ];

  setUp(() {
    mockCatalogService = MockCinemaCatalogService();
    mockCacheManager = MockSwrCacheManager();
    mockReminderRepo = MockCinemaReminderRepository();

    // Default cache stub: returns null
    when(() => mockCacheManager.load<Map<String, dynamic>>(
          key: any(named: 'key'),
          fromJson: any(named: 'fromJson'),
          allowStale: any(named: 'allowStale'),
        )).thenAnswer((_) async => null);

    when(() => mockCacheManager.save<Map<String, dynamic>>(
          key: any(named: 'key'),
          data: any(named: 'data'),
          toJson: any(named: 'toJson'),
          ttl: any(named: 'ttl'),
        )).thenAnswer((_) async {});

    // Default network stubs
    when(() => mockCatalogService.fetchNowPlaying(page: any(named: 'page')))
        .thenAnswer((_) async => sampleNowPlaying);
    when(() => mockCatalogService.fetchUpcoming(page: any(named: 'page')))
        .thenAnswer((_) async => sampleUpcoming);
    when(() => mockCatalogService.fetchDigitalReleases(page: any(named: 'page')))
        .thenAnswer((_) async => sampleDigital);
    when(() => mockCatalogService.fetchTrendingWeekly(page: any(named: 'page')))
        .thenAnswer((_) async => sampleTrending);

    // Default reminder repo stubs
    when(() => mockReminderRepo.getActiveReminderIds())
        .thenAnswer((_) async => <String>{});
    when(() => mockReminderRepo.saveReminder(any()))
        .thenAnswer((_) async {});
    when(() => mockReminderRepo.removeReminder(any()))
        .thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        cinemaCatalogServiceProvider.overrideWithValue(mockCatalogService),
        swrCacheManagerProvider.overrideWithValue(mockCacheManager),
        cinemaReminderRepositoryProvider.overrideWithValue(mockReminderRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('CinemaHubNotifier - Initial State SWR', () {
    test('loads cached data immediately from Isar/SwrCacheManager before network call resolves', () async {
      // Arrange
      final cachedNowPlaying = [
        const CinemaMovie(
          id: 'tmdb:cached-99',
          title: 'Cached Now Playing',
          status: CinemaReleaseStatus.inTheaters,
        ),
      ];

      final networkCompleter = Completer<List<CinemaMovie>>();

      // Mock cache returning immediate cached data
      when(() => mockCacheManager.load<Map<String, dynamic>>(
            key: any(named: 'key'),
            fromJson: any(named: 'fromJson'),
            allowStale: any(named: 'allowStale'),
          )).thenAnswer((_) async => {
            'nowPlaying': cachedNowPlaying.map((m) => m.toJson()).toList(),
            'upcoming': <Map<String, dynamic>>[],
            'digitalReleases': <Map<String, dynamic>>[],
            'trendingWeekly': <Map<String, dynamic>>[],
          });

      // Network hangs until we complete it
      when(() => mockCatalogService.fetchNowPlaying(page: any(named: 'page')))
          .thenAnswer((_) => networkCompleter.future);

      // Act
      final notifier = container.read(cinemaHubNotifierProvider.notifier);
      final loadFuture = notifier.loadHub();

      // Pump microtasks to allow cache read to resolve
      await Future<void>.delayed(Duration.zero);

      // Assert SWR Initial Phase: Cache data is emitted while revalidating
      final stateDuringRevalidation = container.read(cinemaHubNotifierProvider);
      expect(stateDuringRevalidation.nowPlaying.map((m) => m.id), contains('tmdb:cached-99'));
      expect(stateDuringRevalidation.isRefreshing, isTrue);

      // Resolve network revalidation
      networkCompleter.complete(sampleNowPlaying);
      await loadFuture;

      // Assert Final Phase: Fresh network data replaces cache
      final stateAfterRevalidation = container.read(cinemaHubNotifierProvider);
      expect(stateAfterRevalidation.nowPlaying.map((m) => m.id), contains('tmdb:101'));
      expect(stateAfterRevalidation.isRefreshing, isFalse);
    });
  });

  group('CinemaHubNotifier - Revalidation & Deduplication', () {
    test('updates state with fresh data and deduplicates trendingWeekly against nowPlaying, upcoming, and digitalReleases', () async {
      // Act
      final notifier = container.read(cinemaHubNotifierProvider.notifier);
      await notifier.loadHub();

      // Assert
      final state = container.read(cinemaHubNotifierProvider);

      expect(state.nowPlaying.length, equals(2));
      expect(state.upcoming.length, equals(3));
      expect(state.digitalReleases.length, equals(1));

      // trendingWeekly should strictly exclude tmdb:101 (in nowPlaying), tmdb:201 (in upcoming), and tmdb:301 (in digitalReleases)
      expect(state.trendingWeekly.length, equals(2));
      expect(state.trendingWeekly.map((m) => m.id), equals(['tmdb:401', 'tmdb:402']));

      // Double check no overlap exists between trendingWeekly and other sections
      final Set<String> activeIds = <String>{
        ...state.nowPlaying.map((m) => m.id),
        ...state.upcoming.map((m) => m.id),
        ...state.digitalReleases.map((m) => m.id),
      };

      for (final trending in state.trendingWeekly) {
        expect(activeIds.contains(trending.id), isFalse,
            reason: 'Movie ${trending.id} must not appear in trendingWeekly because it exists in another hub section');
      }
    });
  });

  group('CinemaHubNotifier - Genre Filter', () {
    test('filters upcoming calendar strictly by selected genre', () async {
      // Arrange
      final notifier = container.read(cinemaHubNotifierProvider.notifier);
      await notifier.loadHub();

      final initialUpcoming = container.read(cinemaHubNotifierProvider).upcomingCalendar;
      expect(initialUpcoming.length, equals(3), reason: 'Default without filter shows all upcoming');

      // Act: Filter by 'Acción'
      notifier.selectGenre('Acción');

      // Assert
      final actionFiltered = container.read(cinemaHubNotifierProvider).upcomingCalendar;
      expect(actionFiltered.length, equals(1));
      expect(actionFiltered.first.title, equals('Deadpool & Wolverine 2'));
      expect(actionFiltered.first.genre, contains('Acción'));

      // Act: Filter by 'Comedia'
      notifier.selectGenre('Comedia');

      // Assert
      final comedyFiltered = container.read(cinemaHubNotifierProvider).upcomingCalendar;
      expect(comedyFiltered.length, equals(2));
      expect(comedyFiltered.map((m) => m.title), containsAll([
        'Deadpool & Wolverine 2',
        'Paddington in Peru',
      ]));

      // Act: Clear filter with null or 'Todos'
      notifier.selectGenre(null);

      // Assert: Returns to full upcoming list
      final clearedFiltered = container.read(cinemaHubNotifierProvider).upcomingCalendar;
      expect(clearedFiltered.length, equals(3));
    });
  });

  group('CinemaHubNotifier - Tab Selection', () {
    test('switches active tab between billboard and calendar smoothly', () {
      // Arrange
      final notifier = container.read(cinemaHubNotifierProvider.notifier);
      expect(container.read(cinemaHubNotifierProvider).selectedTab, equals(CinemaHubTab.billboard));

      // Act: Select calendar
      notifier.selectTab(CinemaHubTab.calendar);

      // Assert
      expect(container.read(cinemaHubNotifierProvider).selectedTab, equals(CinemaHubTab.calendar));

      // Act: Switch back to billboard
      notifier.selectTab(CinemaHubTab.billboard);

      // Assert
      expect(container.read(cinemaHubNotifierProvider).selectedTab, equals(CinemaHubTab.billboard));
    });
  });

  group('CinemaHubNotifier - Reminder Toggling', () {
    test('toggles movie in activeReminderIds and persists changes in repository', () async {
      // Arrange
      when(() => mockReminderRepo.getActiveReminderIds())
          .thenAnswer((_) async => <String>{'tmdb:existing'});

      final notifier = container.read(cinemaHubNotifierProvider.notifier);
      await notifier.loadHub();

      // Initial state has 'tmdb:existing'
      expect(container.read(cinemaHubNotifierProvider).activeReminderIds, contains('tmdb:existing'));

      // Act 1: Toggle new reminder on for 'tmdb:201'
      await notifier.toggleReminder('tmdb:201');

      // Assert 1: Added to activeReminderIds and repository save called
      expect(container.read(cinemaHubNotifierProvider).activeReminderIds, contains('tmdb:201'));
      verify(() => mockReminderRepo.saveReminder('tmdb:201')).called(1);

      // Act 2: Toggle 'tmdb:201' again (toggle off)
      await notifier.toggleReminder('tmdb:201');

      // Assert 2: Removed from activeReminderIds and repository remove called
      expect(container.read(cinemaHubNotifierProvider).activeReminderIds.contains('tmdb:201'), isFalse);
      verify(() => mockReminderRepo.removeReminder('tmdb:201')).called(1);
    });
  });
}
