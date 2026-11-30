import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_category.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_channel.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event_status.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_vod_item.dart';
import 'package:iptv_stream_app/features/dazn/presentation/providers/dazn_hub_notifier.dart';
import 'package:iptv_stream_app/features/dazn/presentation/providers/dazn_hub_state.dart';

void main() {
  final now = DateTime.now();

  final testChannels = [
    const DaznChannel(
      id: 'ch-dazn-1',
      name: 'DAZN 1 HD',
      callsign: 'DAZN 1',
      category: DaznCategory.futbol,
    ),
    const DaznChannel(
      id: 'ch-dazn-f1',
      name: 'DAZN F1 4K UHD',
      callsign: 'DAZN F1',
      category: DaznCategory.formula1,
    ),
    const DaznChannel(
      id: 'ch-dazn-laliga',
      name: 'DAZN LaLiga',
      callsign: 'DAZN LaLiga',
      category: DaznCategory.futbol,
    ),
  ];

  final testEvents = [
    DaznEvent(
      id: 'ev-live-f1',
      title: 'Gran Premio de España - Carrera',
      competition: 'Fórmula 1',
      subtitle: 'Circuito de Barcelona-Catalunya',
      category: DaznCategory.formula1,
      startTime: now.subtract(const Duration(minutes: 40)),
      status: DaznEventStatus.live,
      channelCallsign: 'DAZN F1',
    ),
    DaznEvent(
      id: 'ev-up-near-laliga',
      title: 'Real Madrid vs Atlético de Madrid',
      competition: 'LaLiga EA Sports',
      subtitle: 'Derbi Madrileño',
      category: DaznCategory.futbol,
      startTime: now.add(const Duration(minutes: 20)),
      status: DaznEventStatus.upcoming,
      channelCallsign: 'DAZN LaLiga',
    ),
    DaznEvent(
      id: 'ev-up-far-premier',
      title: 'Arsenal vs Manchester City',
      competition: 'Premier League',
      subtitle: 'Emirates Stadium',
      category: DaznCategory.futbol,
      startTime: now.add(const Duration(hours: 4)),
      status: DaznEventStatus.upcoming,
      channelCallsign: 'DAZN 1',
    ),
    DaznEvent(
      id: 'ev-up-motogp',
      title: 'GP de Mugello - Carrera',
      competition: 'MotoGP',
      subtitle: 'Autodromo Internazionale del Mugello',
      category: DaznCategory.motogp,
      startTime: now.add(const Duration(hours: 2)),
      status: DaznEventStatus.upcoming,
    ),
  ];

  final testVodItems = const [
    DaznVodItem(
      id: 'vod-f1-doc',
      title: 'Fernando Alonso: El Regreso Inesperado',
      description: 'Documental exclusivo que explora la trayectoria deportiva de Alonso.',
      category: DaznCategory.formula1,
      duration: Duration(minutes: 75),
      rating: 9.3,
    ),
    DaznVodItem(
      id: 'vod-clasico-doc',
      title: 'Crónica de El Clásico',
      description: 'Los mejores momentos de los clásicos de la última década.',
      category: DaznCategory.futbol,
      duration: Duration(minutes: 50),
      rating: 8.7,
    ),
    DaznVodItem(
      id: 'vod-boxing-highlight',
      title: 'Canelo Álvarez vs Benavidez - Highlights',
      description: 'Resumen completo de la pelea de boxeo del año.',
      category: DaznCategory.boxeoMma,
      duration: Duration(minutes: 30),
      rating: 8.0,
    ),
  ];

  ProviderContainer createContainer({
    List<DaznChannel>? channels,
    List<DaznEvent>? events,
    List<DaznVodItem>? vodItems,
  }) {
    final container = ProviderContainer(
      overrides: [
        daznHubNotifierProvider.overrideWith(
          () => DaznHubNotifier(
            initialChannels: channels ?? testChannels,
            initialEvents: events ?? testEvents,
            initialVodItems: vodItems ?? testVodItems,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('DaznHubNotifier - Default State', () {
    test('initializes with all channels, events, and VOD items loaded from catalog', () {
      // Arrange
      final container = createContainer();

      // Act
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.channels.length, 3);
      expect(state.events.length, 4);
      expect(state.vodItems.length, 3);
      expect(state.selectedCategory, DaznCategory.todos);
      expect(state.onlyLive, isFalse);
      expect(state.searchQuery, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.errorMessage, isNull);
      expect(state.filteredEvents.length, 4);
      expect(state.filteredVodItems.length, 3);
    });

    test('loadCatalog replaces channels, events, and vod items in state', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.loadCatalog(
        channels: [testChannels.first],
        events: [testEvents.first],
        vodItems: [testVodItems.first],
      );
      final updatedState = container.read(daznHubNotifierProvider);

      // Assert
      expect(updatedState.channels.length, 1);
      expect(updatedState.events.length, 1);
      expect(updatedState.vodItems.length, 1);
    });
  });

  group('DaznHubNotifier - Category Filtering', () {
    test('filters events and vod items when specific sport category is selected', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act: Filter by Fútbol
      notifier.setCategory(DaznCategory.futbol);
      final stateFutbol = container.read(daznHubNotifierProvider);

      // Assert: Only football events and VOD
      expect(stateFutbol.selectedCategory, DaznCategory.futbol);
      expect(stateFutbol.filteredEvents.length, 2);
      expect(stateFutbol.filteredEvents.every((e) => e.category == DaznCategory.futbol), isTrue);
      expect(stateFutbol.filteredVodItems.length, 1);
      expect(stateFutbol.filteredVodItems.first.id, 'vod-clasico-doc');

      // Act: Filter by Formula 1
      notifier.setCategory(DaznCategory.formula1);
      final stateF1 = container.read(daznHubNotifierProvider);

      // Assert: Only F1 events and VOD
      expect(stateF1.selectedCategory, DaznCategory.formula1);
      expect(stateF1.filteredEvents.length, 1);
      expect(stateF1.filteredEvents.first.id, 'ev-live-f1');
      expect(stateF1.filteredVodItems.length, 1);
      expect(stateF1.filteredVodItems.first.id, 'vod-f1-doc');
    });

    test('filters to only live events when enDirectoAhora category is selected', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setCategory(DaznCategory.enDirectoAhora);
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.selectedCategory, DaznCategory.enDirectoAhora);
      expect(state.filteredEvents.length, 1);
      expect(state.filteredEvents.first.isLive, isTrue);
      expect(state.filteredEvents.first.id, 'ev-live-f1');
      // On-demand items are not live, so filteredVodItems should be empty
      expect(state.filteredVodItems, isEmpty);
    });

    test('reverts to all items when category is reset to todos', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setCategory(DaznCategory.futbol);
      expect(container.read(daznHubNotifierProvider).filteredEvents.length, 2);

      notifier.setCategory(DaznCategory.todos);
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.selectedCategory, DaznCategory.todos);
      expect(state.filteredEvents.length, 4);
      expect(state.filteredVodItems.length, 3);
    });
  });

  group('DaznHubNotifier - OnlyLive Toggle Filtering', () {
    test('filters events strictly to live ones when onlyLive toggle is enabled', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act: Enable onlyLive
      notifier.toggleOnlyLive(true);
      final stateLive = container.read(daznHubNotifierProvider);

      // Assert
      expect(stateLive.onlyLive, isTrue);
      expect(stateLive.filteredEvents.length, 1);
      expect(stateLive.filteredEvents.first.id, 'ev-live-f1');
      expect(stateLive.filteredEvents.first.isLive, isTrue);

      // Act: Disable onlyLive
      notifier.toggleOnlyLive(false);
      final stateAll = container.read(daznHubNotifierProvider);

      // Assert
      expect(stateAll.onlyLive, isFalse);
      expect(stateAll.filteredEvents.length, 4);
    });

    test('toggleOnlyLive without argument toggles the boolean flag', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act & Assert
      notifier.toggleOnlyLive();
      expect(container.read(daznHubNotifierProvider).onlyLive, isTrue);

      notifier.toggleOnlyLive();
      expect(container.read(daznHubNotifierProvider).onlyLive, isFalse);
    });
  });

  group('DaznHubNotifier - Search Query Filtering', () {
    test('filters events by event title case-insensitively and trims whitespace', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('   aRsEnAl   ');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.searchQuery, '   aRsEnAl   ');
      expect(state.filteredEvents.length, 1);
      expect(state.filteredEvents.first.title, contains('Arsenal'));
    });

    test('filters events by competition name', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('Premier League');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.filteredEvents.length, 1);
      expect(state.filteredEvents.first.competition, 'Premier League');
    });

    test('filters events by subtitle', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('Derbi Madrileño');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.filteredEvents.length, 1);
      expect(state.filteredEvents.first.id, 'ev-up-near-laliga');
    });

    test('filters VOD items by title or description', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('Alonso');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.filteredVodItems.length, 1);
      expect(state.filteredVodItems.first.id, 'vod-f1-doc');
    });

    test('returns all items when search query is empty or whitespace only', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('   ');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.filteredEvents.length, 4);
      expect(state.filteredVodItems.length, 3);
    });

    test('returns empty lists when query matches nothing', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act
      notifier.setSearchQuery('xyz_non_existent_event_999');
      final state = container.read(daznHubNotifierProvider);

      // Assert
      expect(state.filteredEvents, isEmpty);
      expect(state.filteredVodItems, isEmpty);
    });
  });

  group('DaznHubNotifier - HeroEvent Selection', () {
    test('prefers live event over upcoming events for hero spotlight', () {
      // Arrange: Catalog has 1 live event and 3 upcoming events
      final container = createContainer();

      // Act
      final state = container.read(daznHubNotifierProvider);
      final hero = state.heroEvent;

      // Assert
      expect(hero, isNotNull);
      expect(hero!.isLive, isTrue);
      expect(hero.id, 'ev-live-f1');
    });

    test('falls back to nearest upcoming event when no live events exist', () {
      // Arrange: Catalog with only upcoming events
      final upcomingEventsOnly = [
        DaznEvent(
          id: 'ev-far',
          title: 'Far Event',
          competition: 'Champions',
          category: DaznCategory.futbol,
          startTime: now.add(const Duration(hours: 10)),
          status: DaznEventStatus.upcoming,
        ),
        DaznEvent(
          id: 'ev-nearest',
          title: 'Nearest Event',
          competition: 'LaLiga',
          category: DaznCategory.futbol,
          startTime: now.add(const Duration(minutes: 15)),
          status: DaznEventStatus.upcoming,
        ),
        DaznEvent(
          id: 'ev-mid',
          title: 'Mid Event',
          competition: 'Premier',
          category: DaznCategory.futbol,
          startTime: now.add(const Duration(hours: 2)),
          status: DaznEventStatus.upcoming,
        ),
      ];
      final container = createContainer(events: upcomingEventsOnly);

      // Act
      final state = container.read(daznHubNotifierProvider);
      final hero = state.heroEvent;

      // Assert
      expect(hero, isNotNull);
      expect(hero!.id, 'ev-nearest');
      expect(hero.title, 'Nearest Event');
    });

    test('returns null when no events are available in the catalog', () {
      // Arrange
      final container = createContainer(events: []);

      // Act
      final state = container.read(daznHubNotifierProvider);
      final hero = state.heroEvent;

      // Assert
      expect(hero, isNull);
    });

    test('respects active category filter when choosing heroEvent', () {
      // Arrange
      final container = createContainer();
      final notifier = container.read(daznHubNotifierProvider.notifier);

      // Act: Filter by fútbol (live event is F1, so fútbol has only upcoming events)
      notifier.setCategory(DaznCategory.futbol);
      final state = container.read(daznHubNotifierProvider);
      final hero = state.heroEvent;

      // Assert: Nearest upcoming fútbol event is selected
      expect(hero, isNotNull);
      expect(hero!.category, DaznCategory.futbol);
      expect(hero.id, 'ev-up-near-laliga');
    });
  });

  group('DaznHubState - Immutability and Value Equality', () {
    test('copyWith creates new copy preserving unaltered fields', () {
      // Arrange
      const state = DaznHubState(
        selectedCategory: DaznCategory.todos,
        onlyLive: false,
        searchQuery: 'Derbi',
      );

      // Act
      final updated = state.copyWith(
        selectedCategory: DaznCategory.futbol,
        onlyLive: true,
      );

      // Assert
      expect(identical(state, updated), isFalse);
      expect(updated.selectedCategory, DaznCategory.futbol);
      expect(updated.onlyLive, isTrue);
      expect(updated.searchQuery, 'Derbi');
      expect(state.selectedCategory, DaznCategory.todos);
    });

    test('value equality and hashCode match for identical state properties', () {
      // Arrange
      const s1 = DaznHubState(
        selectedCategory: DaznCategory.formula1,
        onlyLive: true,
        searchQuery: 'Alonso',
      );
      const s2 = DaznHubState(
        selectedCategory: DaznCategory.formula1,
        onlyLive: true,
        searchQuery: 'Alonso',
      );
      final s3 = s1.copyWith(onlyLive: false);

      // Act & Assert
      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
      expect(s1, isNot(equals(s3)));
    });
  });
}
