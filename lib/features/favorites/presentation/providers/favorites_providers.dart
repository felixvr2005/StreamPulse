import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/storage/isar_service.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../data/models/favorite_channel.dart';

class FavoritesNotifier extends AsyncNotifier<List<FavoriteChannel>> {
  late final Isar _isar;

  @override
  Future<List<FavoriteChannel>> build() async {
    _isar = ref.watch(isarProvider);
    final currentProfile = ref.watch(currentProfileProvider);
    final profileId = currentProfile?.profileId;

    if (profileId != null) {
      return await _isar.favoriteChannels
          .filter()
          .profileIdEqualTo(profileId)
          .sortByAddedAtDesc()
          .findAll();
    } else {
      return await _isar.favoriteChannels.where().sortByAddedAtDesc().findAll();
    }
  }

  Future<void> toggleFavorite(ChannelEntity channel) async {
    final currentProfile = ref.read(currentProfileProvider);
    final profileId = currentProfile?.profileId;

    final existing = await _isar.favoriteChannels
        .filter()
        .channelIdEqualTo(channel.id)
        .findFirst();

    await _isar.writeTxn(() async {
      if (existing != null) {
        await _isar.favoriteChannels.delete(existing.id);
      } else {
        final newFav = FavoriteChannel()
          ..channelId = channel.id
          ..name = channel.name
          ..logoUrl = channel.urlLogo
          ..category = channel.category
          ..streamUrl = channel.urlStream
          ..profileId = profileId
          ..addedAt = DateTime.now();

        await _isar.favoriteChannels.put(newFav);
      }
    });

    ref.invalidateSelf();

    // Sincronizar favorito en tiempo real
    try {
      final isNowFav = existing == null;
      final fav = FavoriteChannel()
        ..channelId = channel.id
        ..name = channel.name
        ..logoUrl = channel.urlLogo
        ..category = channel.category
        ..streamUrl = channel.urlStream
        ..profileId = profileId
        ..addedAt = DateTime.now();

      ref.read(cloudSyncServiceProvider).broadcastFavoriteToggle(fav, isNowFav);
    } catch (_) {}
  }

  Future<bool> isFavorite(String channelId) async {
    final count = await _isar.favoriteChannels
        .filter()
        .channelIdEqualTo(channelId)
        .count();
    return count > 0;
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<FavoriteChannel>>(
  FavoritesNotifier.new,
);

/// Provider reactivo para saber si un canal específico es favorito
final isChannelFavoriteProvider =
    Provider.autoDispose.family<bool, String>((ref, channelId) {
  final favoritesAsync = ref.watch(favoritesProvider);
  final favorites = favoritesAsync.asData?.value ?? [];
  return favorites.any((fav) => fav.channelId == channelId);
});
