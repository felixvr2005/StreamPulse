import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/sync/data/isolates/catalog_normalization_isolate.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  group('CatalogNormalizationIsolate', () {
    test('normalizes TMDB raw json format into MediaEntity', () async {
      final rawList = [
        {
          'id': 101,
          'title': 'Dune: Part Two',
          'overview': 'Paul Atreides unites with Chani...',
          'poster_path': '/8b8RnxnyHu972apagw.jpg',
          'backdrop_path': '/xOMo8BRK7PfcJv9.jpg',
          'release_date': '2024-03-01',
          'vote_average': 8.5,
          'media_type': 'movie',
          'platform': 'hboMax',
        }
      ];

      final result = await CatalogNormalizationIsolate.process(rawList);

      expect(result.length, 1);
      final item = result.first;
      expect(item.id, '101');
      expect(item.title, 'Dune: Part Two');
      expect(item.releaseYear, 2024);
      expect(item.rating, 8.5);
      expect(item.posterUrl, contains('/8b8RnxnyHu972apagw.jpg'));
      expect(item.type, MediaType.movie);
      expect(item.platform, PlatformBadge.hboMax);
    });

    test('deduplicates by tmdbId / id', () async {
      final rawList = [
        {
          'id': 500,
          'tmdbId': 500,
          'title': 'Inception',
          'release_date': '2010-07-16',
          'vote_average': 8.8,
        },
        {
          'id': 500,
          'tmdbId': 500,
          'title': 'Inception Duplicate',
          'release_date': '2010-07-16',
          'vote_average': 8.8,
        },
      ];

      final result = await CatalogNormalizationIsolate.process(rawList);
      expect(result.length, 1);
      expect(result.first.title, 'Inception');
    });

    test('deduplicates by imdbId', () async {
      final rawList = [
        {
          'id': 'tt0137523',
          'imdbId': 'tt0137523',
          'title': 'Fight Club',
          'release_date': '1999-10-15',
        },
        {
          'id': 'alt_999',
          'imdbId': 'tt0137523',
          'title': 'El Club de la Lucha',
          'release_date': '1999-10-15',
        },
      ];

      final result = await CatalogNormalizationIsolate.process(rawList);
      expect(result.length, 1);
      expect(result.first.id, 'tt0137523');
    });

    test('deduplicates by title and year signature', () async {
      final rawList = [
        {
          'id': 'item_1',
          'title': 'The Matrix',
          'release_year': 1999,
        },
        {
          'id': 'item_2',
          'title': '  the matrix  ',
          'release_date': '1999-03-31',
        },
      ];

      final result = await CatalogNormalizationIsolate.process(rawList);
      expect(result.length, 1);
    });

    test('handles empty, null and malformed elements without throwing', () async {
      final rawList = <Map<String, dynamic>>[
        {},
        {'title': ''},
        {
          'id': 'valid_1',
          'title': 'Valid Title',
          'rating': 'invalid_num',
        },
      ];

      final result = await CatalogNormalizationIsolate.process(rawList);
      expect(result.length, 1);
      expect(result.first.id, 'valid_1');
      expect(result.first.rating, 0.0);
    });
  });
}
