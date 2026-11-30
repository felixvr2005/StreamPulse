import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/data/services/playback_progress_buffer.dart';
import 'package:iptv_stream_app/features/favorites/domain/entities/continue_watching_item.dart';
import 'package:iptv_stream_app/features/favorites/presentation/providers/continue_watching_provider.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/playback_sync_item.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/sync_event.dart';

void main() {
  group('Prompt 86: Real-Time Remote Episode Sync & Feedback-Loop Prevention', () {
    const localDeviceId = 'local-device-phone';
    const remoteDeviceId = 'remote-device-tv';
    const streamUrl = 'https://stream.provider.com/episodes/shogun_s1_e5.m3u8';
    final baseTimeEpoch = DateTime(2026, 11, 20, 14, 0).millisecondsSinceEpoch;

    test('incoming remote SyncEvent updates local buffer and persistence', () async {
      final buffer = PlaybackProgressBuffer();
      addTearDown(buffer.dispose);

      final remotePayload = PlaybackSyncItem(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 1500, // 25 mins
        durationInSeconds: 3600, // 60 mins (41.6%)
        profileId: 'profile-user-1',
        updatedAtEpochMs: baseTimeEpoch + 10000,
        deviceId: remoteDeviceId,
        deviceName: 'Living Room TV',
      ).toJson();

      final remoteEvent = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: remoteDeviceId,
        senderDeviceName: 'Living Room TV',
        timestampEpochMs: baseTimeEpoch + 10000,
        profileId: 'profile-user-1',
        payload: remotePayload,
      );

      // Buffer receives remote event ingestion
      await buffer.applyRemoteSyncEvent(remoteEvent, localDeviceId: localDeviceId);

      final item = buffer.getItem(streamUrl);
      expect(item, isNotNull);
      expect(item!.streamUrl, streamUrl);
      expect(item.positionInSeconds, 1500);
      expect(item.durationInSeconds, 3600);
      expect(item.isCompleted, isFalse);
    });

    test('watchProgressItemForUrlProvider emits updated progress immediately upon remote sync', () async {
      final buffer = PlaybackProgressBuffer();
      addTearDown(buffer.dispose);

      // Initial state: user had watched only 300s (5m)
      final initialItem = ContinueWatchingItem(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 300,
        durationInSeconds: 3600,
        profileId: 'profile-user-1',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(baseTimeEpoch),
      );

      final container = ProviderContainer(
        overrides: [
          playbackProgressBufferProvider.overrideWithValue(buffer),
          continueWatchingRawItemsProvider.overrideWith((ref) => [initialItem]),
        ],
      );
      addTearDown(container.dispose);

      // Initial read: 300s, not completed
      final beforeSync = await container.read(watchProgressItemForUrlProvider(streamUrl).future);
      expect(beforeSync?.positionInSeconds, 300);
      expect(beforeSync?.isCompleted, isFalse);

      // Remote event arrives: finished up to 3550s out of 3600s (98.6% -> completed)
      final completionPayload = PlaybackSyncItem(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 3550,
        durationInSeconds: 3600,
        profileId: 'profile-user-1',
        updatedAtEpochMs: baseTimeEpoch + 30000,
        deviceId: remoteDeviceId,
        deviceName: 'Living Room TV',
      ).toJson();

      final completionEvent = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: remoteDeviceId,
        senderDeviceName: 'Living Room TV',
        timestampEpochMs: baseTimeEpoch + 30000,
        profileId: 'profile-user-1',
        payload: completionPayload,
      );

      await buffer.applyRemoteSyncEvent(completionEvent, localDeviceId: localDeviceId);

      // Read reactive provider again: updated immediately to 3550s and marked as completed
      final afterSync = await container.read(watchProgressItemForUrlProvider(streamUrl).future);
      expect(afterSync?.positionInSeconds, 3550);
      expect(afterSync?.progressFraction, closeTo(0.986, 0.001));
      expect(afterSync?.isCompleted, isTrue);
      expect(afterSync?.formattedRemaining, 'Completado');
    });

    test('discards echo events originating from the local device to prevent feedback loops', () async {
      final buffer = PlaybackProgressBuffer();
      addTearDown(buffer.dispose);

      buffer.recordProgress(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 500,
        durationInSeconds: 3600,
        profileId: 'profile-user-1',
      );

      // Echo message received with senderDeviceId == localDeviceId
      final echoEvent = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: localDeviceId, // Same device!
        senderDeviceName: 'Local Phone',
        timestampEpochMs: baseTimeEpoch + 50000,
        payload: {
          'streamUrl': streamUrl,
          'title': 'Shōgun T1:E5',
          'positionInSeconds': 100, // Stale echo payload
          'durationInSeconds': 3600,
        },
      );

      final applied = await buffer.applyRemoteSyncEvent(echoEvent, localDeviceId: localDeviceId);
      expect(applied, isFalse, reason: 'Echoes from local device must be rejected');

      // Local state is preserved at 500s
      final item = buffer.getItem(streamUrl);
      expect(item?.positionInSeconds, 500);
    });

    test('ignores stale remote sync events when local progress has newer timestamp', () async {
      final buffer = PlaybackProgressBuffer();
      addTearDown(buffer.dispose);

      // Local progress is newer (baseTime + 20000ms)
      buffer.recordProgress(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 2000,
        durationInSeconds: 3600,
        profileId: 'profile-user-1',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(baseTimeEpoch + 20000),
      );

      // Stale remote progress from earlier (baseTime + 5000ms)
      final staleEvent = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: remoteDeviceId,
        senderDeviceName: 'Living Room TV',
        timestampEpochMs: baseTimeEpoch + 5000,
        payload: {
          'streamUrl': streamUrl,
          'title': 'Shōgun T1:E5',
          'positionInSeconds': 1200,
          'durationInSeconds': 3600,
          'updatedAtEpochMs': baseTimeEpoch + 5000,
        },
      );

      final applied = await buffer.applyRemoteSyncEvent(staleEvent, localDeviceId: localDeviceId);
      expect(applied, isFalse);

      // Local progress is retained
      final item = buffer.getItem(streamUrl);
      expect(item?.positionInSeconds, 2000);
    });

    test('applying remote sync does not trigger an outgoing broadcast (prevents infinite ping-pong)', () async {
      int broadcastCount = 0;
      final buffer = PlaybackProgressBuffer(
        onBroadcastProgress: (item) {
          broadcastCount++;
        },
      );
      addTearDown(buffer.dispose);

      final remotePayload = PlaybackSyncItem(
        streamUrl: streamUrl,
        title: 'Shōgun T1:E5',
        positionInSeconds: 1800,
        durationInSeconds: 3600,
        profileId: 'profile-user-1',
        updatedAtEpochMs: baseTimeEpoch + 10000,
        deviceId: remoteDeviceId,
        deviceName: 'Living Room TV',
      ).toJson();

      final remoteEvent = SyncEvent(
        type: SyncEventType.playbackUpdate,
        senderDeviceId: remoteDeviceId,
        senderDeviceName: 'Living Room TV',
        timestampEpochMs: baseTimeEpoch + 10000,
        profileId: 'profile-user-1',
        payload: remotePayload,
      );

      // Ingest remote event
      await buffer.applyRemoteSyncEvent(remoteEvent, localDeviceId: localDeviceId);

      // Local progress buffer is updated
      expect(buffer.getItem(streamUrl)?.positionInSeconds, 1800);

      // Outgoing broadcast was NOT fired because this update originated from remote sync
      expect(broadcastCount, 0, reason: 'Remote ingestion must never re-broadcast to avoid infinite ping-pong loops');
    });
  });
}
