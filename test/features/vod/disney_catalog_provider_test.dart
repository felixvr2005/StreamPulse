import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_providers.dart';

void main() {
  group('disneyPlusCatalogProvider - Disney+ Full Ecosystem Unit Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('returns non-empty curated Disney+ catalog with at least 10 verified titles', () {
      // Arrange & Act
      final catalog = container.read(disneyPlusCatalogProvider);

      // Assert
      expect(catalog, isNotEmpty);
      expect(catalog.length, greaterThanOrEqualTo(10));
    });

    test('all items strictly belong to PlatformBadge.disneyPlus and possess unique IDs starting with disney-', () {
      // Arrange & Act
      final catalog = container.read(disneyPlusCatalogProvider);

      // Assert
      final ids = <String>{};
      for (final item in catalog) {
        expect(item.platform, equals(PlatformBadge.disneyPlus),
            reason: 'Item ${item.title} must have platform PlatformBadge.disneyPlus');
        expect(item.id.startsWith('disney-'), isTrue,
            reason: 'Item ${item.id} must follow standard prefix disney-');
        expect(ids.contains(item.id), isFalse,
            reason: 'Item ID ${item.id} must be globally unique across catalog');
        ids.add(item.id);
      }
    });

    test('contains iconic Disney+ series with full metadata, seasons, and playable episodes', () {
      // Arrange & Act
      final catalog = container.read(disneyPlusCatalogProvider);
      final seriesList = catalog.where((item) => item.type == MediaType.series).toList();

      // Assert
      expect(seriesList, isNotEmpty);
      final seriesTitles = seriesList.map((s) => s.title).toList();

      // Must include flagship franchise series
      expect(seriesTitles, anyElement(contains('The Mandalorian')));
      expect(seriesTitles, anyElement(contains('Loki')));
      expect(seriesTitles, anyElement(contains('Andor')));
      expect(seriesTitles, anyElement(contains('WandaVision')));

      for (final series in seriesList) {
        expect(series.isSeries, isTrue);
        expect(series.seasons, isNotEmpty,
            reason: 'Series ${series.title} must include at least one season');

        for (final season in series.seasons) {
          expect(season.seasonNumber, greaterThanOrEqualTo(1));
          expect(season.episodes, isNotEmpty,
              reason: 'Season ${season.seasonNumber} in ${series.title} must contain episodes');

          for (final episode in season.episodes) {
            expect(episode.id, isNotEmpty);
            expect(episode.title, isNotEmpty);
            expect(episode.episodeNumber, greaterThanOrEqualTo(1));
            expect(episode.durationMinutes, greaterThan(0));
            if (episode.streamUrl.isNotEmpty) {
              expect(episode.streamUrl.contains('.m3u8') || episode.streamUrl.contains('.mp4'), isTrue);
            }
          }
        }
      }
    });

    test('contains iconic Disney+ movies with direct HLS streamUrl and official trailer keys', () {
      // Arrange & Act
      final catalog = container.read(disneyPlusCatalogProvider);
      final movieList = catalog.where((item) => item.type == MediaType.movie).toList();

      // Assert
      expect(movieList, isNotEmpty);
      final movieTitles = movieList.map((m) => m.title).toList();

      // Must include hallmark Disney / Pixar / Marvel feature films
      expect(movieTitles, anyElement(contains('Avengers: Endgame')));
      expect(movieTitles, anyElement(contains('The Lion King')));
      expect(movieTitles, anyElement(contains('Frozen 2')));
      expect(movieTitles, anyElement(contains('Encanto')));

      for (final movie in movieList) {
        expect(movie.isMovie, isTrue);
        expect(movie.id, isNotEmpty);
        if (movie.streamUrl != null && movie.streamUrl!.isNotEmpty) {
          expect(movie.streamUrl!.contains('.m3u8') || movie.streamUrl!.contains('.mp4'), isTrue);
        }
        expect(movie.trailerYoutubeKey, isNotNull,
            reason: 'Movie ${movie.title} must include a YouTube trailer key');
        final trailerKey = movie.trailerYoutubeKey ?? '';
        expect(trailerKey, isNotEmpty);
        expect(movie.trailerUrl, startsWith('https://www.youtube.com/watch?v='));
      }
    });

    test('validates boundary values, ratings, release years, and poster backdrops', () {
      // Arrange & Act
      final catalog = container.read(disneyPlusCatalogProvider);

      // Assert
      for (final item in catalog) {
        expect(item.title, isNotEmpty);
        expect(item.overview, isNotNull);
        expect(item.overview ?? '', isNotEmpty);
        expect(item.posterUrl, isNotNull);
        expect(item.posterUrl ?? '', startsWith('http'));
        expect(item.backdropUrl, isNotNull);
        expect(item.backdropUrl ?? '', startsWith('http'));
        expect(item.genre, isNotEmpty);
        expect(item.rating, inInclusiveRange(0.0, 10.0));
        expect(item.releaseYear, isNotNull);
        expect(item.releaseYear ?? 0, greaterThanOrEqualTo(1920));
      }
    });

    test('integrates into allVodMediaProvider with other platforms seamlessly', () {
      // Arrange
      final allVod = container.read(allVodMediaProvider);
      final disneyCatalog = container.read(disneyPlusCatalogProvider);

      // Act
      final disneyIdsInAllVod = allVod
          .where((m) => m.platform == PlatformBadge.disneyPlus)
          .map((m) => m.id)
          .toSet();

      // Assert
      expect(disneyIdsInAllVod, isNotEmpty);
      for (final item in disneyCatalog) {
        expect(disneyIdsInAllVod.contains(item.id), isTrue,
            reason: 'Item ${item.id} from Disney+ must be present in allVodMediaProvider');
      }
    });
  });
}
