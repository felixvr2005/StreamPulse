import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_category.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_channel.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event_status.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_vod_item.dart';
import 'package:iptv_stream_app/features/dazn/presentation/providers/dazn_hub_notifier.dart';
import 'package:iptv_stream_app/features/dazn/presentation/screens/dazn_hub_screen.dart';
import 'package:iptv_stream_app/features/dazn/presentation/widgets/dazn_channel_card.dart';
import 'package:iptv_stream_app/features/dazn/presentation/widgets/dazn_event_card.dart';
import 'package:iptv_stream_app/features/dazn/presentation/widgets/dazn_hero_banner.dart';
import 'package:iptv_stream_app/features/dazn/presentation/widgets/dazn_vod_card.dart';

void main() {
  final now = DateTime.now();

  final testChannels = [
    const DaznChannel(
      id: 'ch-f1',
      name: 'DAZN F1 4K UHD',
      callsign: 'DAZN F1',
      category: DaznCategory.formula1,
    ),
    const DaznChannel(
      id: 'ch-laliga',
      name: 'DAZN LaLiga 1080p FHD',
      callsign: 'DAZN LaLiga',
      category: DaznCategory.futbol,
    ),
    const DaznChannel(
      id: 'ch-dazn1',
      name: 'DAZN 1 HD',
      callsign: 'DAZN 1',
      category: DaznCategory.futbol,
    ),
  ];

  final testEvents = [
    DaznEvent(
      id: 'ev-f1-live',
      title: 'Gran Premio de España - Carrera',
      competition: 'Fórmula 1',
      subtitle: 'Circuito de Barcelona-Catalunya',
      category: DaznCategory.formula1,
      startTime: now.subtract(const Duration(minutes: 30)),
      status: DaznEventStatus.live,
      channelCallsign: 'DAZN F1',
    ),
    DaznEvent(
      id: 'ev-laliga-derbi',
      title: 'Real Madrid vs Atlético de Madrid',
      competition: 'LaLiga EA Sports',
      subtitle: 'Derbi Madrileño',
      category: DaznCategory.futbol,
      startTime: now.add(const Duration(hours: 2)),
      status: DaznEventStatus.upcoming,
      channelCallsign: 'DAZN LaLiga',
    ),
  ];

  final testVodItems = const [
    DaznVodItem(
      id: 'vod-alonso',
      title: 'Fernando Alonso: El Retorno',
      description: 'Documental original de DAZN sobre Alonso.',
      category: DaznCategory.formula1,
      duration: Duration(minutes: 80),
      rating: 9.2,
    ),
    DaznVodItem(
      id: 'vod-clasico',
      title: 'El Clásico Centenario',
      description: 'Historia de los derbis.',
      category: DaznCategory.futbol,
      duration: Duration(minutes: 55),
      rating: 8.8,
    ),
  ];

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        daznHubNotifierProvider.overrideWith(
          () => DaznHubNotifier(
            initialChannels: testChannels,
            initialEvents: testEvents,
            initialVodItems: testVodItems,
          ),
        ),
      ],
      child: const MaterialApp(
        home: DaznHubScreen(),
      ),
    );
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('renders DAZN Hub screen with branding, hero, channels, and events', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify AppBar branding
    expect(find.text('DAZN'), findsWidgets);
    expect(find.text('SPORTS HUB'), findsOneWidget);

    // Verify Hero Banner
    expect(find.byType(DaznHeroBanner), findsOneWidget);
    expect(find.text('Gran Premio de España - Carrera'), findsWidgets);
    expect(find.text('VER EN DIRECTO'), findsOneWidget);

    // Verify Linear channels
    expect(find.text('Canales Lineales DAZN'), findsOneWidget);
    expect(find.byType(DaznChannelCard), findsWidgets);
    expect(find.text('DAZN F1'), findsWidgets);
    expect(find.text('4K UHD'), findsWidgets);

    // Verify Events Section
    expect(find.text('Directos y Próximos Eventos'), findsOneWidget);
    expect(find.byType(DaznEventCard), findsWidgets);
    expect(find.text('Real Madrid vs Atlético de Madrid'), findsWidgets);

    // Verify VOD Section
    expect(find.text('Documentales y Repeticiones VOD'), findsOneWidget);
    expect(find.byType(DaznVodCard), findsWidgets);
    expect(find.text('Fernando Alonso: El Retorno'), findsOneWidget);
  });

  testWidgets('category chip selection filters events and updates UI', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Select Fútbol category chip
    final futbolChip = find.widgetWithText(FilterChip, 'Fútbol');
    expect(futbolChip, findsOneWidget);
    await tester.tap(futbolChip);
    await tester.pumpAndSettle();

    // Should only show fútbol events and VOD
    expect(find.text('Real Madrid vs Atlético de Madrid'), findsWidgets);
    expect(find.text('El Clásico Centenario'), findsOneWidget);
    expect(find.text('Fernando Alonso: El Retorno'), findsNothing);
  });

  testWidgets('search toggling displays text field and filters results', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Tap search icon in AppBar
    final searchButton = find.byIcon(Icons.search_rounded);
    expect(searchButton, findsOneWidget);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    // Enter search query
    await tester.enterText(find.byType(TextField), 'Alonso');
    await tester.pumpAndSettle();

    // VOD item matching Alonso should appear
    expect(find.text('Fernando Alonso: El Retorno'), findsOneWidget);
    expect(find.text('El Clásico Centenario'), findsNothing);
  });
}
