import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/services/background_sync_service.dart';
import 'package:iptv_stream_app/features/cast/data/services/cast_service.dart';
import 'package:iptv_stream_app/features/cast/domain/entities/cast_device_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/repositories/iptv_repository.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/iptv_providers.dart';

class MockIptvRepository implements IptvRepository {
  @override
  Future<List<ChannelEntity>> loadFromUrl(
    String url, {
    bool forceRefresh = false,
  }) async {
    return [
      const ChannelEntity(
        id: 'c1',
        name: 'Sync Channel 1',
        urlStream: 'https://test.com/stream.m3u8',
        category: 'Test',
      ),
    ];
  }

  @override
  Future<List<ChannelEntity>> loadFromFile(String filePath) async {
    return [];
  }

  @override
  List<ChannelEntity> parseContent(String content) {
    return [];
  }

  @override
  Future<List<ChannelEntity>> getChannelsPaginated({
    required List<ChannelEntity> allChannels,
    int offset = 0,
    int limit = 50,
    String? category,
    String? query,
  }) async {
    return allChannels;
  }
}

class MockM3uSourceNotifier extends CurrentM3uSourceNotifier {
  @override
  String build() => 'https://test.com/playlist.m3u';
}

void main() {
  group('Prompt 19: Background Sync Service Tests', () {
    test('BackgroundSyncService schedules and executes synchronization', () async {
      final container = ProviderContainer(
        overrides: [
          iptvRepositoryProvider.overrideWithValue(MockIptvRepository()),
          currentM3uSourceProvider.overrideWith(MockM3uSourceNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(backgroundSyncProvider.notifier);
      final initialState = container.read(backgroundSyncProvider);

      expect(initialState.isSyncing, isFalse);
      expect(initialState.autoSyncEnabled, isTrue);

      // Cambiar intervalo y toggle
      notifier.setSyncInterval(const Duration(hours: 6));
      expect(container.read(backgroundSyncProvider).interval, const Duration(hours: 6));

      notifier.setAutoSyncEnabled(false);
      expect(container.read(backgroundSyncProvider).autoSyncEnabled, isFalse);

      // Ejecutar sincronización manual inmediata
      final syncResult = await notifier.syncNow();

      expect(syncResult.success, isTrue);
      expect(syncResult.channelsCount, 1);
      expect(container.read(backgroundSyncProvider).lastResult?.success, isTrue);
    });
  });

  group('Prompt 21: Cast Service & Protocol Tests', () {
    test('CastService discovers, connects, casts media, and disconnects', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final castNotifier = container.read(castServiceProvider.notifier);

      expect(container.read(castServiceProvider).availableDevices, isEmpty);

      // 1. Descubrimiento mDNS / SSDP
      await castNotifier.startDiscovery();
      final discovered = container.read(castServiceProvider).availableDevices;
      expect(discovered, isNotEmpty);
      expect(discovered.any((d) => d.protocol == CastProtocol.chromecast), isTrue);
      expect(discovered.any((d) => d.protocol == CastProtocol.dlna), isTrue);

      // 2. Conectar a un dispositivo
      final target = discovered.first;
      final connectedSuccess = await castNotifier.connect(target);
      expect(connectedSuccess, isTrue);
      expect(container.read(castServiceProvider).connectedDevice?.id, target.id);

      // 3. Transmitir video al televisor
      final castMediaResult = await castNotifier.castMedia(
        url: 'https://test.com/stream.m3u8',
        title: 'Fórmula 1 GP Mónaco',
      );
      expect(castMediaResult, isTrue);
      expect(container.read(castServiceProvider).isCasting, isTrue);
      expect(container.read(castServiceProvider).currentMediaTitle, 'Fórmula 1 GP Mónaco');

      // 4. Detener transmisión y desconectar
      await castNotifier.stopCasting();
      expect(container.read(castServiceProvider).isCasting, isFalse);

      await castNotifier.disconnect();
      expect(container.read(castServiceProvider).connectedDevice, isNull);
    });
  });
}
