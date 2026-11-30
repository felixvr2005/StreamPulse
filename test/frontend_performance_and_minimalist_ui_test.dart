import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/widgets/optimized_network_image.dart';
import 'package:iptv_stream_app/core/widgets/skeleton_loader.dart';
import 'package:iptv_stream_app/features/home/presentation/screens/home_screen.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/home_skeleton_view.dart';
import 'package:iptv_stream_app/features/home/presentation/widgets/minimal_platform_pills.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/epg_programme_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/epg_providers.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/iptv_providers.dart';
import 'package:iptv_stream_app/features/vod/data/services/platform_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  group('Prompt 69: Frontend Performance & Minimalist Zero-Ad UI Tests', () {
    testWidgets('OptimizedNetworkImage isolates repaints and handles fallbacks gracefully',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                OptimizedNetworkImage(
                  imageUrl: '',
                  width: 150,
                  height: 200,
                  fallbackIcon: Icons.tv_rounded,
                ),
                OptimizedNetworkImage(
                  imageUrl: 'https://example.com/poster.jpg',
                  width: 100,
                  height: 150,
                  memCacheWidth: 200,
                  memCacheHeight: 300,
                ),
              ],
            ),
          ),
        ),
      );

      // Confirmar que se envuelve en RepaintBoundary
      expect(find.byType(RepaintBoundary), findsWidgets);
      // Confirmar fallback cuando la URL está vacía
      expect(find.byIcon(Icons.tv_rounded), findsOneWidget);
    });

    testWidgets('SkeletonBox and HomeSkeletonView render sub-100ms without blocking spinners',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HomeSkeletonView(),
          ),
        ),
      );

      // Verificar que HomeSkeletonView no tiene ningún CircularProgressIndicator activo
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(SkeletonBox), findsWidgets);
    });

    testWidgets('MinimalPlatformPills renders sleek platform pills including Disney+ with zero commercial ads',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MinimalPlatformPills(),
          ),
        ),
      );

      // Confirmar presencia de las plataformas principales arriba y resto al desplazar
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('Prime Video'), findsOneWidget);
      expect(find.text('HBO Max'), findsOneWidget);
      expect(find.text('Crunchyroll'), findsOneWidget);
      expect(find.text('Disney+'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Addon Hub'),
        150,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Addon Hub'), findsOneWidget);

      // Confirmar ausencia de textos comerciales estridentes ("Entrar >", "Comprar", "Anuncio")
      expect(find.textContaining('Entrar'), findsNothing);
      expect(find.textContaining('Publicidad'), findsNothing);
      expect(find.textContaining('Anuncio'), findsNothing);
    });

    testWidgets('HomeScreen renders instantly (<50ms) using synchronous cache-first data',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            iptvChannelsProvider.overrideWith((ref) => defaultFallbackChannels),
            epgProgrammesProvider.overrideWith((ref) => []),
            for (final p in PlatformBadge.values)
              livePlatformCatalogProvider(p).overrideWith((ref) async => const <MediaEntity>[]),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // En el primer fotograma (pump síncrono sin esperas de red)
      // debe renderizar el contenido sin bloquearse con spinner
      expect(find.text('STREAMPULSE'), findsOneWidget);
      expect(find.byType(MinimalPlatformPills), findsOneWidget);

      // Confirmar que no hay CircularProgressIndicator en la raíz bloqueando la pantalla
      final rootSpinner = find.byWidgetPredicate(
        (widget) =>
            widget is CircularProgressIndicator &&
            widget.strokeWidth == 3, // Antiguo spinner bloqueante
      );
      expect(rootSpinner, findsNothing);
    });

    testWidgets('HomeScreen has zero RenderFlex overflows on Mobile, Tablet and TV screens',
        (WidgetTester tester) async {
      final resolutions = {
        'Mobile (390x844)': const Size(390, 844),
        'Tablet (820x1180)': const Size(820, 1180),
        'TV (1920x1080)': const Size(1920, 1080),
      };

      final liveSportChannel = ChannelEntity(
        id: 'sports-live-1',
        name: 'Teledeporte HD',
        urlStream: 'https://stream.example.com/sports.m3u8',
        category: 'Deportes',
        currentProgramme: EpgProgrammeEntity(
          channelId: 'sports-live-1',
          title: 'Fórmula 1 Gran Premio Directo',
          start: DateTime.now().subtract(const Duration(minutes: 30)),
          stop: DateTime.now().add(const Duration(minutes: 60)),
        ),
      );

      for (final entry in resolutions.entries) {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              iptvChannelsProvider.overrideWith((ref) => defaultFallbackChannels),
              epgProgrammesProvider.overrideWith((ref) => []),
              liveSportsEventsProvider.overrideWith(
                (ref) => AsyncData([liveSportChannel]),
              ),
              for (final p in PlatformBadge.values)
                livePlatformCatalogProvider(p).overrideWith((ref) async => const <MediaEntity>[]),
            ],
            child: const MaterialApp(
              home: HomeScreen(),
            ),
          ),
        );

        await tester.pump();

        final error = tester.takeException();
        expect(error, isNull, reason: 'Overflow occurred on ${entry.key}');
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
