import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/playback_sync_item.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/sync_device.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/sync_event.dart';
import 'package:iptv_stream_app/features/sync/domain/services/sync_conflict_resolver.dart';

void main() {
  group('Prompt 68: Cloud Sync & Real-Time State Management Tests', () {
    test('PlaybackSyncItem computes playback fraction and formats timestamps accurately', () {
      const item = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/movie.m3u8',
        title: 'Interestelar',
        positionInSeconds: 3665, // 1h 1m 5s
        durationInSeconds: 7200, // 2h
        updatedAtEpochMs: 1700000000000,
        deviceId: 'macbook-pro',
        deviceName: 'MacBook Pro de Felix',
      );

      expect(item.formattedPosition, '01:01:05');
      expect(item.playbackFraction, closeTo(0.509, 0.001));

      final shortItem = item.copyWith(positionInSeconds: 75); // 01:15
      expect(shortItem.formattedPosition, '01:15');
    });

    test('SyncConflictResolver resolves conflicts with Last-Write-Wins (Remote newer)', () {
      final now = 1700000000000;
      final local = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/series.m3u8',
        title: 'Stranger Things T1:E1',
        positionInSeconds: 600, // 10 mins
        durationInSeconds: 3000,
        updatedAtEpochMs: now - 60000, // 1 minuto antes
        deviceId: 'phone-local',
        deviceName: 'iPhone',
        posterUrl: 'https://img.com/poster.jpg',
      );

      final remote = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/series.m3u8',
        title: 'Stranger Things T1:E1',
        positionInSeconds: 1200, // 20 mins
        durationInSeconds: 3000,
        updatedAtEpochMs: now, // Más reciente
        deviceId: 'tv-livingroom',
        deviceName: 'Smart TV Salón',
      );

      final result = SyncConflictResolver.resolvePlayback(
        local: local,
        remote: remote,
        currentDeviceId: 'phone-local',
        currentWallTimeMs: now,
      );

      expect(result.decision, ConflictDecision.useRemote);
      expect(result.resolvedItem.positionInSeconds, 1200);
      expect(result.resolvedItem.deviceName, 'Smart TV Salón');
      // Preserva metadatos locales si el remoto no los traía
      expect(result.resolvedItem.posterUrl, 'https://img.com/poster.jpg');
    });

    test('SyncConflictResolver retains local state when local timestamp is newer', () {
      final now = 1700000000000;
      final local = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/film.m3u8',
        title: 'Dune: Parte 2',
        positionInSeconds: 2400,
        durationInSeconds: 7000,
        updatedAtEpochMs: now,
        deviceId: 'phone-local',
        deviceName: 'iPhone',
      );

      final remote = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/film.m3u8',
        title: 'Dune: Parte 2',
        positionInSeconds: 1800,
        durationInSeconds: 7000,
        updatedAtEpochMs: now - 120000, // 2 minutos antes
        deviceId: 'firestick-room',
        deviceName: 'Fire TV Cuarto',
      );

      final result = SyncConflictResolver.resolvePlayback(
        local: local,
        remote: remote,
        currentDeviceId: 'phone-local',
        currentWallTimeMs: now,
      );

      expect(result.decision, ConflictDecision.keepLocal);
      expect(result.resolvedItem.positionInSeconds, 2400);
    });

    test('SyncConflictResolver detects active playback handoff from other devices', () {
      final now = 1700000000000;
      final local = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/anime.m3u8',
        title: 'Jujutsu Kaisen',
        positionInSeconds: 300,
        durationInSeconds: 1400,
        updatedAtEpochMs: now - 50000,
        deviceId: 'phone-local',
        deviceName: 'iPhone',
      );

      final remotePlaying = PlaybackSyncItem(
        streamUrl: 'https://cdn.example.com/anime.m3u8',
        title: 'Jujutsu Kaisen',
        positionInSeconds: 750,
        durationInSeconds: 1400,
        updatedAtEpochMs: now - 5000, // Hace 5 segundos
        deviceId: 'mac-desktop',
        deviceName: 'MacBook Air',
        isPlayingNow: true, // Reproduciendo activamente
      );

      final result = SyncConflictResolver.resolvePlayback(
        local: local,
        remote: remotePlaying,
        currentDeviceId: 'phone-local',
        currentWallTimeMs: now,
      );

      expect(result.decision, ConflictDecision.useRemote);
      expect(result.isHandoffDetected, isTrue);
      expect(result.activeDeviceName, 'MacBook Air');
    });

    test('SyncConflictResolver merges full progress list and sorts descending by timestamp', () {
      const item1 = PlaybackSyncItem(
        streamUrl: 'url1',
        title: 'Episodio 1',
        positionInSeconds: 500,
        durationInSeconds: 2000,
        updatedAtEpochMs: 1000,
        deviceId: 'dev1',
        deviceName: 'Dev 1',
      );

      const item2 = PlaybackSyncItem(
        streamUrl: 'url2',
        title: 'Episodio 2',
        positionInSeconds: 100,
        durationInSeconds: 2000,
        updatedAtEpochMs: 3000, // Más reciente
        deviceId: 'dev1',
        deviceName: 'Dev 1',
      );

      final remoteUpdateForItem1 = item1.copyWith(
        positionInSeconds: 800,
        updatedAtEpochMs: 2000, // Actualizado después de 1000
      );

      final merged = SyncConflictResolver.mergeFullProgressList(
        localList: [item1, item2],
        remoteList: [remoteUpdateForItem1],
        currentDeviceId: 'dev1',
      );

      expect(merged.length, 2);
      expect(merged.first.streamUrl, 'url2'); // 3000 ms
      expect(merged.last.streamUrl, 'url1'); // 2000 ms
      expect(merged.last.positionInSeconds, 800);
    });

    test('SyncEvent and SyncDevice serialize and deserialize flawlessly', () {
      const event = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: 'dev-123',
        senderDeviceName: 'Google TV',
        timestampEpochMs: 1700000000000,
        profileId: 'profile-main',
        payload: {
          'streamUrl': 'https://test.com/stream.m3u8',
          'position': 450,
        },
      );

      final json = event.toJson();
      final parsed = SyncEvent.fromJson(json);

      expect(parsed.type, SyncEventType.playbackUpdate);
      expect(parsed.senderDeviceId, 'dev-123');
      expect(parsed.senderDeviceName, 'Google TV');
      expect(parsed.profileId, 'profile-main');
      expect(parsed.payload['position'], 450);

      final device = SyncDevice(
        id: 'tv-456',
        name: 'Fire Stick Salón',
        type: DeviceType.tv,
        platform: 'android',
        lastSeen: DateTime(2025, 1, 1),
      );

      final devJson = device.toJson();
      final parsedDev = SyncDevice.fromJson(devJson);

      expect(parsedDev.id, 'tv-456');
      expect(parsedDev.name, 'Fire Stick Salón');
      expect(parsedDev.type, DeviceType.tv);
    });
  });
}
