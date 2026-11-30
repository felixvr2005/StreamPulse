import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/localization/iso_639_normalizer.dart';
import '../../../../core/storage/isar_service.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../sync/data/services/cloud_sync_service.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../data/models/watch_progress.dart';
import '../../data/services/playback_progress_buffer.dart';
import '../../domain/entities/continue_watching_item.dart';

/// Proveedor del singleton del búfer de progreso en memoria.
/// Se conecta con Isar para volcados atómicos y con CloudSyncService para difusión instantánea.
final playbackProgressBufferProvider = Provider<PlaybackProgressBuffer>((ref) {
  Isar? isar;
  try {
    isar = ref.watch(isarProvider);
  } catch (_) {
    isar = null;
  }

  CloudSyncService? syncService;
  try {
    syncService = ref.watch(cloudSyncServiceProvider);
  } catch (_) {
    syncService = null;
  }

  final buffer = PlaybackProgressBuffer(
    onPersistItem: (item) async {
      final db = isar;
      if (db == null) return;
      await db.writeTxn(() async {
        final existing = await db.watchProgress
            .filter()
            .streamUrlEqualTo(item.streamUrl)
            .findFirst();

        final record = existing ?? WatchProgress()
          ..streamUrl = item.streamUrl
          ..profileId = item.profileId;

        record
          ..title = item.title
          ..positionInSeconds = item.positionInSeconds
          ..durationInSeconds = item.durationInSeconds
          ..updatedAt = item.updatedAt;

        await db.watchProgress.put(record);
      });
    },
    onPersistBatch: (items) async {
      final db = isar;
      if (db == null) return;
      await db.writeTxn(() async {
        for (final item in items) {
          final existing = await db.watchProgress
              .filter()
              .streamUrlEqualTo(item.streamUrl)
              .findFirst();

          final record = existing ?? WatchProgress()
            ..streamUrl = item.streamUrl
            ..profileId = item.profileId;

          record
            ..title = item.title
            ..positionInSeconds = item.positionInSeconds
            ..durationInSeconds = item.durationInSeconds
            ..updatedAt = item.updatedAt;

          await db.watchProgress.put(record);
        }
      });
    },
    onBroadcastProgress: (item) {
      final sync = syncService;
      if (sync == null) return;
      try {
        sync.broadcastProgressUpdate(
          streamUrl: item.streamUrl,
          title: item.title,
          positionInSeconds: item.positionInSeconds,
          durationInSeconds: item.durationInSeconds,
          posterUrl: item.posterUrl,
          mediaType: item.mediaType,
          seasonNumber: item.seasonNumber,
          episodeNumber: item.episodeNumber,
          isPlayingNow: true,
        );
      } catch (_) {}
    },
  );

  ref.onDispose(() {
    buffer.dispose();
  });

  return buffer;
});

/// Modo de filtrado activo para contenidos completados (>= 98%).
final continueWatchingFilterProvider = Provider<ContinueWatchingFilter>((ref) {
  return ContinueWatchingFilter.moveToEnd;
});

/// Proveedor base de ítems crudos leídos desde la base de datos persistente.
final continueWatchingRawItemsProvider =
    FutureProvider<List<ContinueWatchingItem>>((ref) async {
  final isar = ref.watch(isarProvider);
  final currentProfile = ref.watch(currentProfileProvider);
  final profileId = currentProfile?.profileId;

  List<WatchProgress> progressList;
  if (profileId != null) {
    progressList = await isar.watchProgress
        .filter()
        .profileIdEqualTo(profileId)
        .sortByUpdatedAtDesc()
        .findAll();
  } else {
    progressList =
        await isar.watchProgress.where().sortByUpdatedAtDesc().findAll();
  }

  return progressList.map(ContinueWatchingItem.fromWatchProgress).toList();
});

/// Notificador reactivo de la lista de "Continuar Viendo".
/// Aplica descarte <= 5s, ordenación updatedAt DESC, aislamiento por perfil
/// y reubicación automática o filtrado de contenidos completados (>= 98%).
class ContinueWatchingNotifier
    extends AsyncNotifier<List<ContinueWatchingItem>> {
  StreamSubscription? _bufferSub;

  @override
  Future<List<ContinueWatchingItem>> build() async {
    final buffer = ref.watch(playbackProgressBufferProvider);
    _bufferSub?.cancel();
    _bufferSub = buffer.onProgressUpdated.listen((_) {
      ref.invalidateSelf();
    });
    ref.onDispose(() => _bufferSub?.cancel());

    final currentProfile = ref.watch(currentProfileProvider);
    final activeProfileId = currentProfile?.profileId;
    final filter = ref.watch(continueWatchingFilterProvider);
    final rawItems = await ref.watch(continueWatchingRawItemsProvider.future);

    bool isValidForProfile(ContinueWatchingItem item) {
      if (item.positionInSeconds <= kMinActivePositionSeconds) return false;
      if (activeProfileId != null && item.profileId != null && item.profileId != activeProfileId) {
        return false;
      }
      return true;
    }

    // Fusionar ítems válidos del perfil deduplicando por clave canónica normalizada
    final itemMap = <String, ContinueWatchingItem>{};
    void addOrUpdate(ContinueWatchingItem item) {
      if (!isValidForProfile(item)) return;
      final cleanUrl = item.streamUrl.split('?').first.trim().toLowerCase();
      final normTitle = Iso639LanguageNormalizer.cleanDiacritics(item.title)
          .replaceAll(RegExp(r'\s*[\(\[].*?[\)\]]'), '')
          .replaceAll(RegExp(r'[^a-z0-9]+'), '')
          .toLowerCase();
      final key = normTitle.isNotEmpty ? normTitle : cleanUrl;
      final existing = itemMap[key];
      if (existing == null || item.updatedAt.isAfter(existing.updatedAt)) {
        itemMap[key] = item;
      }
    }

    for (final raw in rawItems) {
      addOrUpdate(raw);
    }
    for (final inMem in buffer.getAllItems()) {
      addOrUpdate(inMem);
    }

    final filtered = itemMap.values.toList();

    // 3. Separar en contenidos en curso y completados
    final activeItems = filtered.where((item) => !item.isCompleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final completedItems = filtered.where((item) => item.isCompleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    // 4. Aplicar política del 98% (mover al final u ocultar)
    if (filter == ContinueWatchingFilter.hideCompleted) {
      return activeItems;
    } else {
      return [...activeItems, ...completedItems];
    }
  }
}

final continueWatchingProvider =
    AsyncNotifierProvider<ContinueWatchingNotifier, List<ContinueWatchingItem>>(
  ContinueWatchingNotifier.new,
);

/// Notificador reactivo para consultar el progreso milimétrico de un episodio o URL específica.
class WatchProgressItemNotifier extends AsyncNotifier<ContinueWatchingItem?> {
  final String streamUrl;
  WatchProgressItemNotifier(this.streamUrl);

  StreamSubscription? _sub;

  @override
  Future<ContinueWatchingItem?> build() async {
    final buffer = ref.watch(playbackProgressBufferProvider);
    _sub?.cancel();
    _sub = buffer.onProgressUpdated.listen((item) {
      if (item.streamUrl == streamUrl) {
        state = AsyncData(item);
        ref.invalidateSelf();
      }
    });
    ref.onDispose(() => _sub?.cancel());

    final inMemory = buffer.getItem(streamUrl);
    if (inMemory != null) return inMemory;

    final rawItems = await ref.watch(continueWatchingRawItemsProvider.future);
    final matching = rawItems.where((e) => e.streamUrl == streamUrl).toList();
    return matching.isNotEmpty ? matching.first : null;
  }
}

/// Proveedor para obtener de forma reactiva instantánea el progreso de un episodio o streamUrl.
final watchProgressItemForUrlProvider = AsyncNotifierProvider.family<
    WatchProgressItemNotifier, ContinueWatchingItem?, String>(
  WatchProgressItemNotifier.new,
);
