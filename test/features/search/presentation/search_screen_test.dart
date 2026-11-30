import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/epg_providers.dart';
import 'package:iptv_stream_app/features/search/presentation/screens/search_screen.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testChannels = [
    const ChannelEntity(
      id: 'ch_movistar_f1',
      name: 'Movistar F1 HD',
      urlStream: 'https://stream.example.com/f1.m3u8',
      category: 'Deportes',
    ),
  ];

  final testVod = [
    const MediaEntity(
      id: 'vod_f1',
      title: 'F1 Grand Prix 2026',
      platform: PlatformBadge.netflix,
      genre: 'Deportes',
    ),
  ];

  group('Phase 4: SearchScreen Widget Tests', () {
    testWidgets('renders search text field and reacts to query typing with debounced results',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enrichedChannelsProvider.overrideWith((ref) => testChannels),
            allVodMediaProvider.overrideWithValue(testVod),
          ],
          child: const MaterialApp(
            home: SearchScreen(),
          ),
        ),
      );

      // Verify initial placeholder
      expect(find.byType(TextField), findsOneWidget);
      expect(
        find.text('Escribe para buscar en series, películas, fútbol, F1 y canales'),
        findsOneWidget,
      );

      // Enter query 'F1'
      await tester.enterText(find.byType(TextField), 'F1');
      await tester.pump();

      // Debounce period: wait 350ms
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      // Both VOD and Channel sections should appear
      expect(find.text('Resultados encontrados (2)'), findsOneWidget);
      expect(find.text('PELÍCULAS & SERIES (VOD)'), findsOneWidget);
      expect(find.text('F1 Grand Prix 2026'), findsOneWidget);
      expect(find.text('CANALES EN DIRECTO & DEPORTES'), findsOneWidget);
      expect(find.text('Movistar F1 HD'), findsOneWidget);

      // Tap clear button
      final clearButton = find.byIcon(Icons.clear);
      expect(clearButton, findsOneWidget);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // Should be back to empty placeholder
      expect(
        find.text('Escribe para buscar en series, películas, fútbol, F1 y canales'),
        findsOneWidget,
      );
    });
  });
}
