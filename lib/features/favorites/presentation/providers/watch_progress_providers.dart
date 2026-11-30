import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/storage/isar_service.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../data/models/watch_progress.dart';

class WatchProgressNotifier extends AsyncNotifier<List<WatchProgress>> {
  late final Isar _isar;

  @override
  Future<List<WatchProgress>> build() async {
    _isar = ref.watch(isarProvider);
    final currentProfile = ref.watch(currentProfileProvider);
    final profileId = currentProfile?.profileId;

    if (profileId != null) {
      return await _isar.watchProgress
          .filter()
          .profileIdEqualTo(profileId)
          .sortByUpdatedAtDesc()
          .findAll();
    } else {
      return await _isar.watchProgress.where().sortByUpdatedAtDesc().findAll();
    }
  }

  Future<void> saveProgress({
    required String streamUrl,
    required String title,
    required int positionInSeconds,
    required int durationInSeconds,
  }) async {
    if (positionInSeconds <= 5) return; // Ignorar si apenas se abrió

    final currentProfile = ref.read(currentProfileProvider);
    final profileId = currentProfile?.profileId;

    await _isar.writeTxn(() async {
      final existing = await _isar.watchProgress
          .filter()
          .streamUrlEqualTo(streamUrl)
          .findFirst();

      final record = existing ?? WatchProgress()
        ..streamUrl = streamUrl
        ..profileId = profileId;

      record
        ..title = title
        ..positionInSeconds = positionInSeconds
        ..durationInSeconds = durationInSeconds
        ..updatedAt = DateTime.now();

      await _isar.watchProgress.put(record);
    });

    ref.invalidateSelf();

    // Sincronizar en tiempo real vía WebSocket con otros dispositivos
    try {
      ref.read(cloudSyncServiceProvider).broadcastProgressUpdate(
            streamUrl: streamUrl,
            title: title,
            positionInSeconds: positionInSeconds,
            durationInSeconds: durationInSeconds,
            isPlayingNow: true,
          );
    } catch (_) {}
  }

  Future<WatchProgress?> getProgress(String streamUrl) async {
    return await _isar.watchProgress
        .filter()
        .streamUrlEqualTo(streamUrl)
        .findFirst();
  }

  Future<void> clearProgress(String streamUrl) async {
    await _isar.writeTxn(() async {
      final existing = await _isar.watchProgress
          .filter()
          .streamUrlEqualTo(streamUrl)
          .findFirst();
      if (existing != null) {
        await _isar.watchProgress.delete(existing.id);
      }
    });

    ref.invalidateSelf();
  }
}

final watchProgressProvider =
    AsyncNotifierProvider<WatchProgressNotifier, List<WatchProgress>>(
  WatchProgressNotifier.new,
);

/// Proveedor para obtener el punto de reanudación exacto de una URL
final savedPositionForUrlProvider =
    FutureProvider.autoDispose.family<int, String>((ref, streamUrl) async {
  final isar = ref.watch(isarProvider);
  final progress = await isar.watchProgress
      .filter()
      .streamUrlEqualTo(streamUrl)
      .findFirst();

  return progress?.positionInSeconds ?? 0;
});
