import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/data/models/favorite_channel.dart';
import 'package:iptv_stream_app/features/favorites/data/models/watch_progress.dart';
import 'package:iptv_stream_app/features/iptv/data/models/cached_channel_model.dart';
import 'package:iptv_stream_app/features/vod/data/models/cached_tmdb_metadata_model.dart';

void main() {
  group('Phase 1: Isar Composite Indices Schema Tests', () {
    test('WatchProgressSchema defines profileId_updatedAt composite index', () {
      final indexes = WatchProgressSchema.indexes;
      final profileIdIndex = indexes['profileId_updatedAt'];

      expect(profileIdIndex, isNotNull);
      expect(profileIdIndex!.properties.length, equals(2));
      expect(profileIdIndex.properties[0].name, equals('profileId'));
      expect(profileIdIndex.properties[1].name, equals('updatedAt'));
    });

    test('FavoriteChannelSchema defines composite indexes for addedAt and category', () {
      final indexes = FavoriteChannelSchema.indexes;

      final addedAtIndex = indexes['profileId_addedAt'];
      expect(addedAtIndex, isNotNull);
      expect(addedAtIndex!.properties[0].name, equals('profileId'));
      expect(addedAtIndex.properties[1].name, equals('addedAt'));

      final categoryIndex = indexes['profileId_category'];
      expect(categoryIndex, isNotNull);
      expect(categoryIndex!.properties[0].name, equals('profileId'));
      expect(categoryIndex.properties[1].name, equals('category'));
    });

    test('CachedChannelModelSchema defines sourceUrl_category composite index', () {
      final indexes = CachedChannelModelSchema.indexes;
      final sourceUrlIndex = indexes['sourceUrl_category'];

      expect(sourceUrlIndex, isNotNull);
      expect(sourceUrlIndex!.properties.length, equals(2));
      expect(sourceUrlIndex.properties[0].name, equals('sourceUrl'));
      expect(sourceUrlIndex.properties[1].name, equals('category'));
    });

    test('CachedTmdbMetadataModelSchema defines tmdbId_languageCode composite index', () {
      final indexes = CachedTmdbMetadataModelSchema.indexes;
      final tmdbIdIndex = indexes['tmdbId_languageCode'];

      expect(tmdbIdIndex, isNotNull);
      expect(tmdbIdIndex!.properties.length, equals(2));
      expect(tmdbIdIndex.properties[0].name, equals('tmdbId'));
      expect(tmdbIdIndex.properties[1].name, equals('languageCode'));
    });
  });
}
