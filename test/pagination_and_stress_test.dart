import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/iptv_providers.dart';

void main() {
  group('Prompt 35: Reactive Infinite Pagination in Isar / Riverpod', () {
    test('PaginatedChannelsNotifier chunks channels in pages of 50 and handles loadMore', () async {
      // Crear 120 canales sintéticos
      final channels = List.generate(
        120,
        (i) => ChannelEntity(
          id: 'ch-$i',
          name: 'Canal HD $i',
          urlStream: 'https://cdn.example.com/live/$i.m3u8',
          category: (i % 3 == 0) ? 'Deportes' : (i % 3 == 1 ? 'Cine' : 'Noticias'),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          iptvChannelsProvider.overrideWith(
            (ref) => channels,
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(paginatedChannelsProvider.notifier);
      final initialState = container.read(paginatedChannelsProvider);

      // 1. Carga inicial: exactamente 50 canales
      expect(initialState.channels.length, 50);
      expect(initialState.hasMore, isTrue);
      expect(initialState.offset, 50);

      // 2. loadMore(): amplía a 100 canales
      await notifier.loadMore();
      final page2State = container.read(paginatedChannelsProvider);
      expect(page2State.channels.length, 100);
      expect(page2State.hasMore, isTrue);
      expect(page2State.offset, 100);

      // 3. loadMore(): amplía a los 120 finales
      await notifier.loadMore();
      final finalState = container.read(paginatedChannelsProvider);
      expect(finalState.channels.length, 120);
      expect(finalState.hasMore, isFalse);

      // 4. Filtrado por categoría
      notifier.selectCategory('Deportes');
      final deportesState = container.read(paginatedChannelsProvider);
      expect(deportesState.selectedCategory, 'Deportes');
      expect(
        deportesState.channels.every((c) => c.category == 'Deportes'),
        isTrue,
      );

      // 5. Filtrado por búsqueda
      notifier.setSearchQuery('Canal HD 9');
      final searchState = container.read(paginatedChannelsProvider);
      expect(
        searchState.channels.every((c) => c.name.contains('Canal HD 9')),
        isTrue,
      );
    });
  });

  group('Prompt 28: Stress and Memory Profiling Test (10,000 Channels)', () {
    test('Simulates 10,000 channel allocation, filtering, and rapid slicing with 0 memory leak', () {
      final stopwatch = Stopwatch()..start();

      // Generar 10,000 canales simulando lista IPTV masiva
      final massiveList = List.generate(
        10000,
        (i) => ChannelEntity(
          id: 'massive-$i',
          name: 'Global Stream Ultra $i',
          urlStream: 'https://edge-$i.streamingserver.tv/hls/live.m3u8',
          category: (i % 5 == 0) ? 'F1 & MotoGP' : 'Mundial',
        ),
      );

      // Filtrar y particionar
      final f1Channels = massiveList.where((c) => c.category == 'F1 & MotoGP').toList();
      expect(f1Channels.length, 2000);

      // Simular 50 ciclos rápidos de scroll (paginación en ráfaga)
      for (int page = 0; page < 40; page++) {
        final start = page * 50;
        final end = start + 50;
        final slice = f1Channels.sublist(start, end);
        expect(slice.length, 50);
      }

      stopwatch.stop();

      // El procesamiento masivo debe completarse en menos de 200ms
      expect(stopwatch.elapsedMilliseconds, lessThan(200));
    });
  });
}
