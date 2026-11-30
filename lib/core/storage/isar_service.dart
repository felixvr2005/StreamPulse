import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/favorites/data/models/favorite_channel.dart';
import '../../features/favorites/data/models/watch_progress.dart';
import '../../features/iptv/data/models/cached_channel_model.dart';
import '../../features/iptv/data/models/cached_epg_programme_model.dart';
import '../../features/iptv/data/models/channel_health_model.dart';
import '../../features/profiles/data/models/user_profile.dart';
import '../../features/vod/data/models/vod_remote_config_model.dart';
import 'models/swr_cache_entry.dart';
import 'web_isar.dart';

final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError(
    'isarProvider must be initialized in main() and overridden in ProviderScope',
  );
});

class IsarService {
  static const List<CollectionSchema<dynamic>> appSchemas = [
    FavoriteChannelSchema,
    WatchProgressSchema,
    UserProfileSchema,
    CachedChannelModelSchema,
    CachedEpgProgrammeModelSchema,
    VodRemoteConfigModelSchema,
    ChannelHealthModelSchema,
    SwrCacheEntrySchema,
  ];

  static Future<Isar> init() async {
    final existing = Isar.getInstance('iptv_stream_db');
    if (existing != null && existing.isOpen) return existing;

    if (kIsWeb) {
      return WebIsar();
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      try {
        return await Isar.open(
          appSchemas,
          directory: dir.path,
          name: 'iptv_stream_db',
        );
      } catch (_) {
        final safeExisting = Isar.getInstance('iptv_stream_db_safe');
        if (safeExisting != null && safeExisting.isOpen) return safeExisting;

        try {
          return await Isar.open(
            appSchemas,
            directory: dir.path,
            name: 'iptv_stream_db_safe',
          );
        } catch (_) {
          return WebIsar();
        }
      }
    } catch (_) {
      return WebIsar();
    }
  }
}
