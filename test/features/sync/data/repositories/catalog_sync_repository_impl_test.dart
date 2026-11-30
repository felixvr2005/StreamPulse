import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/architecture/swr/swr_cache_manager.dart';
import 'package:iptv_stream_app/features/sync/data/repositories/catalog_sync_repository_impl.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';

class FakeSwrCacheManager extends Fake implements SwrCacheManager {
  final Map<String, dynamic> storage = {};

  @override
  Future<T?> load<T>({
    required String key,
    required T Function(dynamic json) fromJson,
    bool allowStale = true,
  }) async {
    final raw = storage[key];
    if (raw == null) return null;
    return fromJson(raw);
  }

  @override
  Future<void> save<T>({
    required String key,
    required T data,
    required dynamic Function(T data) toJson,
    Duration? ttl,
  }) async {
    storage[key] = toJson(data);
  }
}

void main() {
  group('CatalogSyncRepositoryImpl - Non-Destructive Pagination Merge', () {
    late FakeSwrCacheManager fakeCache;
    late CatalogSyncRepositoryImpl repository;

    setUp(() {
      fakeCache = FakeSwrCacheManager();
      repository = CatalogSyncRepositoryImpl(cacheManager: fakeCache);
    });

    test('saveItems merges and accumulates items across pages without destructive replacement', () async {
      const page1Items = [
        MediaEntity(id: 'm1', title: 'Movie 1'),
        MediaEntity(id: 'm2', title: 'Movie 2'),
      ];

      // Page 1 arrives and is saved
      await repository.saveItems('netflix', page1Items);
      var cached = await repository.getCachedItems('netflix');
      expect(cached.length, 2);
      expect(cached.map((m) => m.id), containsAll(['m1', 'm2']));

      const page2Items = [
        MediaEntity(id: 'm2', title: 'Movie 2 Updated'), // updated item
        MediaEntity(id: 'm3', title: 'Movie 3'), // new item
      ];

      // Page 2 arrives and is saved
      await repository.saveItems('netflix', page2Items);
      cached = await repository.getCachedItems('netflix');

      // Total items should now be 3 (m1, m2, m3) - NOT just 2 from page 2!
      expect(cached.length, 3);
      expect(cached.map((m) => m.id), containsAll(['m1', 'm2', 'm3']));
      expect(cached.firstWhere((m) => m.id == 'm2').title, 'Movie 2 Updated');
    });
  });
}
