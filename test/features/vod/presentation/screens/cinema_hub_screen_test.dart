import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/vod/data/repositories/cinema_reminder_repository_impl.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/cinema_release_status.dart';
import 'package:iptv_stream_app/features/vod/domain/repositories/cinema_reminder_repository.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/cinema_hub_notifier.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/cinema_calendar_tab_view.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/cinema_hub_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/cinema_countdown_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/cinema_hero_banner.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/cinema_movie_card.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/cinema_section_shelf.dart';

class FakeCinemaReminderRepository implements CinemaReminderRepository {
  final Set<String> _activeIds = {};

  @override
  Future<Set<String>> getActiveReminderIds() async => Set.from(_activeIds);

  @override
  Future<void> removeReminder(String movieId) async => _activeIds.remove(movieId);

  @override
  Future<void> saveReminder(String movieId) async => _activeIds.add(movieId);
}

void main() {
  final now = DateTime.now();

  final testNowPlaying = [
    const CinemaMovie(
      id: 'tmdb:101',
      tmdbId: 101,
      title: 'Gladiator II',
      overview: 'Años después de presenciar la muerte del admirado héroe Máximo.',
      genre: 'Acción, Drama',
      status: CinemaReleaseStatus.inTheaters,
      rating: 8.4,
      trailerYoutubeKey: 'gladiator_trailer_es',
    ),
  ];

  final testUpcoming = [
    CinemaMovie(
      id: 'tmdb:201',
      tmdbId: 201,
      title: 'Avatar: Fire and Ash',
      overview: 'Tercera entrega de la saga de James Cameron.',
      genre: 'Ciencia Ficción',
      status: CinemaReleaseStatus.upcoming,
      rating: 8.9,
      releaseDate: now.add(const Duration(days: 25)),
    ),
    CinemaMovie(
      id: 'tmdb:202',
      tmdbId: 202,
      title: 'Nosferatu',
      overview: 'Una historia gótica de obsesión entre una joven atormentada.',
      genre: 'Terror',
      status: CinemaReleaseStatus.upcoming,
      rating: 8.0,
      releaseDate: now.add(const Duration(days: 40)),
    ),
  ];

  final testDigitalReleases = [
    const CinemaMovie(
      id: 'tmdb:301',
      tmdbId: 301,
      title: 'Alien: Romulus',
      overview: 'Jóvenes colonizadores espaciales se encuentran cara a cara.',
      genre: 'Terror, Ciencia Ficción',
      status: CinemaReleaseStatus.digitalAvailable,
      rating: 7.8,
    ),
  ];

  final testTrending = [
    const CinemaMovie(
      id: 'tmdb:401',
      tmdbId: 401,
      title: 'The Substance',
      overview: 'Una celebridad en decadencia decide usar una droga del mercado negro.',
      genre: 'Drama, Terror',
      status: CinemaReleaseStatus.inTheaters,
      rating: 8.1,
    ),
  ];

  Widget createWidgetUnderTest({
    CinemaHubState? customState,
  }) {
    final defaultState = CinemaHubState(
      isLoading: false,
      isRefreshing: false,
      nowPlaying: testNowPlaying,
      upcoming: testUpcoming,
      digitalReleases: testDigitalReleases,
      trendingWeekly: testTrending,
      selectedTab: CinemaHubTab.billboard,
    );

    final fakeRepo = FakeCinemaReminderRepository();

    return ProviderScope(
      overrides: [
        cinemaReminderRepositoryProvider.overrideWithValue(fakeRepo),
        cinemaHubNotifierProvider.overrideWith(
          () => CinemaHubNotifier(
            reminderRepo: fakeRepo,
            initialState: customState ?? defaultState,
          ),
        ),
      ],
      child: const MaterialApp(
        home: CinemaHubScreen(),
      ),
    );
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('renders Cinema Hub screen with branding, hero banner, tabs, and shelves', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify AppBar branding
    expect(find.text('CINE'), findsOneWidget);
    expect(find.text('Cartelera & Estrenos'), findsOneWidget);

    // Verify Tab switcher buttons
    expect(find.text('Cartelera & VOD'), findsOneWidget);
    expect(find.text('Calendario'), findsOneWidget);

    // Verify Hero Banner
    expect(find.byType(CinemaHeroBanner), findsOneWidget);
    expect(find.text('Gladiator II'), findsWidgets);
    expect(find.text('Ver Tráiler'), findsOneWidget);

    // Verify Status Badges
    expect(find.byType(CinemaCountdownBadge), findsWidgets);
    expect(find.text('EN CINES'), findsWidgets);

    // Verify Shelves
    expect(find.byType(CinemaSectionShelf), findsNWidgets(4));
    expect(find.text('En Cines Ahora'), findsOneWidget);
    expect(find.text('Recién Llegadas a Digital'), findsOneWidget);
    expect(find.text('Top Taquilla & Tendencias'), findsOneWidget);
    expect(find.text('Próximos Estrenos'), findsOneWidget);

    // Verify Movie Cards
    expect(find.byType(CinemaMovieCard), findsWidgets);
    expect(find.text('Alien: Romulus'), findsOneWidget);
  });

  testWidgets('hero banner displays Reproducir strictly when premier is digitalAvailable', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // When the first movie in nowPlaying is digitalAvailable
    final digitalPremierState = CinemaHubState(
      isLoading: false,
      isRefreshing: false,
      nowPlaying: testDigitalReleases,
      upcoming: testUpcoming,
      digitalReleases: testDigitalReleases,
      trendingWeekly: testTrending,
      selectedTab: CinemaHubTab.billboard,
    );

    await tester.pumpWidget(createWidgetUnderTest(customState: digitalPremierState));
    await tester.pumpAndSettle();

    // Should display Reproducir for digital HD release
    expect(find.text('Reproducir'), findsOneWidget);
    expect(find.text('Alien: Romulus'), findsWidgets);
    expect(find.text('ESTRENO HD'), findsWidgets);
  });

  testWidgets('reminder button triggers reminder toggle and displays floating SnackBar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Find reminder button in hero banner
    final reminderButton = find.text('Avisar Estreno HD');
    expect(reminderButton, findsOneWidget);

    await tester.tap(reminderButton);
    await tester.pump();

    // SnackBar should be displayed
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Aviso activado para "Gladiator II"'), findsOneWidget);
  });

  testWidgets('switching tab to Calendario displays CinemaCalendarTabView with countdowns', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Tap Calendario tab button
    final calendarTab = find.text('Calendario');
    expect(calendarTab, findsOneWidget);
    await tester.tap(calendarTab);
    await tester.pumpAndSettle();

    // Calendar view should appear
    expect(find.byType(CinemaCalendarTabView), findsOneWidget);
    expect(find.text('Avatar: Fire and Ash'), findsOneWidget);
    expect(find.text('Nosferatu'), findsOneWidget);

    // Filter by 'Terror' genre chip
    final terrorChip = find.text('Terror');
    expect(terrorChip, findsOneWidget);
    await tester.tap(terrorChip);
    await tester.pumpAndSettle();

    // Only Nosferatu should be visible under Terror
    expect(find.text('Nosferatu'), findsOneWidget);
    expect(find.text('Avatar: Fire and Ash'), findsNothing);
  });
}
