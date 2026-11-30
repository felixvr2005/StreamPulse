import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_sync_cursor.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_sync_result.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_remote_config.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';

void main() {
  group('CatalogSyncCursor', () {
    test('instantiates with defaults and supports value equality', () {
      final now = DateTime.utc(2026, 1, 1, 12, 0);
      final cursor1 = CatalogSyncCursor(
        platformId: 'netflix',
        category: 'movies',
        currentPage: 1,
        totalPages: 10,
        lastSyncedAt: now,
        etag: 'etag-123',
        hasMore: true,
        totalItemsSynced: 50,
      );

      final cursor2 = CatalogSyncCursor(
        platformId: 'netflix',
        category: 'movies',
        currentPage: 1,
        totalPages: 10,
        lastSyncedAt: now,
        etag: 'etag-123',
        hasMore: true,
        totalItemsSynced: 50,
      );

      expect(cursor1, equals(cursor2));
      expect(cursor1.hashCode, equals(cursor2.hashCode));
    });

    test('advancePage increments currentPage and updates totalItemsSynced and hasMore', () {
      const cursor = CatalogSyncCursor(
        platformId: 'netflix',
        category: 'movies',
        currentPage: 1,
        totalPages: 3,
        totalItemsSynced: 20,
      );

      final advanced = cursor.advancePage(addedItems: 20, newTotalPages: 3);
      expect(advanced.currentPage, 2);
      expect(advanced.totalItemsSynced, 40);
      expect(advanced.hasMore, isTrue);

      final lastPage = advanced.advancePage(addedItems: 10, newTotalPages: 3);
      expect(lastPage.currentPage, 3);
      expect(lastPage.totalItemsSynced, 50);
      expect(lastPage.hasMore, isFalse);
    });

    test('markDeltaSynced updates etag, lastSyncedAt, and totalItemsSynced', () {
      final baseDate = DateTime.utc(2026, 1, 1);
      final cursor = CatalogSyncCursor(
        platformId: 'prime_video',
        category: 'all',
        lastSyncedAt: baseDate,
        etag: 'v1',
        totalItemsSynced: 100,
      );

      final updated = cursor.markDeltaSynced(newEtag: 'v2', addedItems: 15);
      expect(updated.etag, 'v2');
      expect(updated.totalItemsSynced, 115);
      expect(updated.lastSyncedAt?.isAfter(baseDate) ?? false, isTrue);
    });

    test('toJson and fromJson preserves all fields', () {
      final now = DateTime.utc(2026, 11, 22, 10, 30);
      final cursor = CatalogSyncCursor(
        platformId: 'disney_plus',
        category: 'series',
        currentPage: 4,
        totalPages: 8,
        lastSyncedAt: now,
        etag: 'etag-xyz',
        hasMore: true,
        totalItemsSynced: 160,
      );

      final json = cursor.toJson();
      final recovered = CatalogSyncCursor.fromJson(json);

      expect(recovered, equals(cursor));
    });
  });

  group('CatalogSyncResult', () {
    test('success factory sets proper flags and creates unmodifiable items', () {
      const media = MediaEntity(id: 'm-1', title: 'Test Movie');
      final items = [media];
      const cursor = CatalogSyncCursor(platformId: 'netflix');

      final result = CatalogSyncResult.success(
        platformId: 'netflix',
        items: items,
        updatedCursor: cursor,
      );

      expect(result.platformId, 'netflix');
      expect(result.isSuccess, isTrue);
      expect(result.isNotModified, isFalse);
      expect(result.items.length, 1);
      expect(result.errorMessage, isNull);
      expect(result.updatedCursor, cursor);

      // Verify immutability
      expect(() => (result.items as dynamic).add(media), throwsUnsupportedError);
    });

    test('notModified factory sets isNotModified true and empty items', () {
      const cursor = CatalogSyncCursor(platformId: 'hbo');
      final result = CatalogSyncResult.notModified(
        platformId: 'hbo',
        updatedCursor: cursor,
      );

      expect(result.isSuccess, isTrue);
      expect(result.isNotModified, isTrue);
      expect(result.items, isEmpty);
      expect(result.errorMessage, isNull);
    });

    test('failure factory sets isSuccess false with error message', () {
      final result = CatalogSyncResult.failure(
        platformId: 'cinema',
        errorMessage: 'Network timeout',
      );

      expect(result.isSuccess, isFalse);
      expect(result.isNotModified, isFalse);
      expect(result.errorMessage, 'Network timeout');
      expect(result.items, isEmpty);
    });
  });

  group('CatalogRemoteConfig', () {
    test('defaults factory provides safe baseline config', () {
      const config = CatalogRemoteConfig.defaults();
      expect(config.enabledPlatforms, contains('netflix'));
      expect(config.intervalMinutes, greaterThan(0));
      expect(config.deepExpansionWifiOnly, isTrue);
      expect(config.maxDatabaseMb, 256);
      expect(config.maxItemsPerPlatform, greaterThanOrEqualTo(500));
    });

    test('toJson and fromJson preserves configuration', () {
      const config = CatalogRemoteConfig(
        enabledPlatforms: ['vod', 'cinema'],
        intervalMinutes: 45,
        deepExpansionWifiOnly: false,
        maxDatabaseMb: 512,
        maxItemsPerPlatform: 2000,
      );

      final json = config.toJson();
      final from = CatalogRemoteConfig.fromJson(json);

      expect(from, equals(config));
    });
  });
}
