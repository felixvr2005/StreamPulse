import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/cinema_release_status.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  group('CinemaReleaseStatus Enum', () {
    test('contains exact required values: inTheaters, upcoming, digitalAvailable', () {
      // Assert
      expect(CinemaReleaseStatus.values, containsAll([
        CinemaReleaseStatus.inTheaters,
        CinemaReleaseStatus.upcoming,
        CinemaReleaseStatus.digitalAvailable,
      ]));
      expect(CinemaReleaseStatus.values.length, equals(3));
    });

    test('canStreamImmediately returns true strictly for digitalAvailable', () {
      // Assert
      expect(CinemaReleaseStatus.digitalAvailable.canStreamImmediately, isTrue);
      expect(CinemaReleaseStatus.inTheaters.canStreamImmediately, isFalse);
      expect(CinemaReleaseStatus.upcoming.canStreamImmediately, isFalse);
    });

    test('requiresTrailerOrReminder returns true for inTheaters and upcoming, false for digitalAvailable', () {
      // Assert
      expect(CinemaReleaseStatus.inTheaters.requiresTrailerOrReminder, isTrue);
      expect(CinemaReleaseStatus.upcoming.requiresTrailerOrReminder, isTrue);
      expect(CinemaReleaseStatus.digitalAvailable.requiresTrailerOrReminder, isFalse);
    });
  });

  group('CinemaMovie Entity - Instantiation & Immutability', () {
    final releaseDate = DateTime(2026, 12, 15);
    final movie = CinemaMovie(
      id: 'movie-101',
      tmdbId: 101,
      title: 'Gladiator II',
      overview: 'A thrilling historical epic set in Ancient Rome.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/gladiator2.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/gladiator2_back.jpg',
      releaseDate: releaseDate,
      rating: 8.4,
      genre: 'Acción, Drama',
      status: CinemaReleaseStatus.inTheaters,
      trailerYoutubeKey: '4rgYUipGJNo',
      imdbId: 'tt9603220',
    );

    test('instantiates correctly with all fields initialized', () {
      // Assert
      expect(movie.id, equals('movie-101'));
      expect(movie.tmdbId, equals(101));
      expect(movie.title, equals('Gladiator II'));
      expect(movie.overview, equals('A thrilling historical epic set in Ancient Rome.'));
      expect(movie.posterUrl, equals('https://image.tmdb.org/t/p/w500/gladiator2.jpg'));
      expect(movie.backdropUrl, equals('https://image.tmdb.org/t/p/original/gladiator2_back.jpg'));
      expect(movie.releaseDate, equals(releaseDate));
      expect(movie.rating, equals(8.4));
      expect(movie.genre, equals('Acción, Drama'));
      expect(movie.status, equals(CinemaReleaseStatus.inTheaters));
      expect(movie.trailerYoutubeKey, equals('4rgYUipGJNo'));
      expect(movie.imdbId, equals('tt9603220'));
    });

    test('supports value equality and identical hash codes for equivalent instances', () {
      // Arrange
      final movieClone = CinemaMovie(
        id: 'movie-101',
        tmdbId: 101,
        title: 'Gladiator II',
        overview: 'A thrilling historical epic set in Ancient Rome.',
        posterUrl: 'https://image.tmdb.org/t/p/w500/gladiator2.jpg',
        backdropUrl: 'https://image.tmdb.org/t/p/original/gladiator2_back.jpg',
        releaseDate: releaseDate,
        rating: 8.4,
        genre: 'Acción, Drama',
        status: CinemaReleaseStatus.inTheaters,
        trailerYoutubeKey: '4rgYUipGJNo',
        imdbId: 'tt9603220',
      );

      // Assert
      expect(movie, equals(movieClone));
      expect(movie.hashCode, equals(movieClone.hashCode));
    });

    test('differentiates instances when fields differ', () {
      // Arrange
      final differentMovie = movie.copyWith(id: 'movie-102', title: 'Dune: Part Two');

      // Assert
      expect(movie, isNot(equals(differentMovie)));
    });
  });

  group('CinemaMovie Entity - copyWith', () {
    final movie = CinemaMovie(
      id: 'movie-200',
      tmdbId: 200,
      title: 'Dune: Messiah',
      overview: 'Paul Atreides faces the jihad unleashed in his name.',
      posterUrl: 'https://image.tmdb.org/t/p/w500/dune_messiah.jpg',
      backdropUrl: 'https://image.tmdb.org/t/p/original/dune_messiah_bg.jpg',
      releaseDate: DateTime(2027, 3, 20),
      rating: 9.1,
      genre: 'Ciencia Ficción',
      status: CinemaReleaseStatus.upcoming,
      trailerYoutubeKey: 'trailer_key_xyz',
      imdbId: 'tt1234567',
    );

    test('preserves all properties when copyWith is invoked without arguments', () {
      // Act
      final copy = movie.copyWith();

      // Assert
      expect(copy.id, equals(movie.id));
      expect(copy.tmdbId, equals(movie.tmdbId));
      expect(copy.title, equals(movie.title));
      expect(copy.overview, equals(movie.overview));
      expect(copy.posterUrl, equals(movie.posterUrl));
      expect(copy.backdropUrl, equals(movie.backdropUrl));
      expect(copy.releaseDate, equals(movie.releaseDate));
      expect(copy.rating, equals(movie.rating));
      expect(copy.genre, equals(movie.genre));
      expect(copy.status, equals(movie.status));
      expect(copy.trailerYoutubeKey, equals(movie.trailerYoutubeKey));
      expect(copy.imdbId, equals(movie.imdbId));
    });

    test('replaces only specified properties while retaining the rest', () {
      // Act
      final updated = movie.copyWith(
        title: 'Dune: Messiah (Updated)',
        status: CinemaReleaseStatus.digitalAvailable,
        rating: 9.5,
        trailerYoutubeKey: 'new_trailer_key',
      );

      // Assert
      expect(updated.id, equals('movie-200'));
      expect(updated.title, equals('Dune: Messiah (Updated)'));
      expect(updated.status, equals(CinemaReleaseStatus.digitalAvailable));
      expect(updated.rating, equals(9.5));
      expect(updated.trailerYoutubeKey, equals('new_trailer_key'));
      expect(updated.genre, equals('Ciencia Ficción'));
      expect(updated.releaseDate, equals(DateTime(2027, 3, 20)));
    });
  });

  group('CinemaMovie Entity - daysUntilRelease calculation', () {
    const baseMovie = CinemaMovie(
      id: 'movie-calc',
      title: 'Release Calculation Test',
      genre: 'Drama',
      status: CinemaReleaseStatus.upcoming,
    );

    test('returns positive integer count for future release dates', () {
      // Arrange
      final now = DateTime.now();
      final futureDate = DateTime(now.year, now.month, now.day + 10, 18, 0);
      final movie = baseMovie.copyWith(releaseDate: futureDate);

      // Act
      final days = movie.daysUntilRelease;

      // Assert
      expect(days, equals(10));
    });

    test('returns 0 when release date is today', () {
      // Arrange
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day, 23, 59);
      final movie = baseMovie.copyWith(releaseDate: todayDate);

      // Act
      final days = movie.daysUntilRelease;

      // Assert
      expect(days, equals(0));
    });

    test('returns 0 for release dates in the past', () {
      // Arrange
      final pastDate = DateTime(2020, 1, 15);
      final movie = baseMovie.copyWith(releaseDate: pastDate);

      // Act
      final days = movie.daysUntilRelease;

      // Assert
      expect(days, equals(0));
    });

    test('returns 0 when release date is null', () {
      // Arrange
      final movie = baseMovie.copyWith(releaseDate: null);

      // Act
      final days = movie.daysUntilRelease;

      // Assert
      expect(days, equals(0));
    });
  });

  group('CinemaMovie Entity - toMediaEntity conversion', () {
    test('maps all attributes into standard MediaEntity correctly', () {
      // Arrange
      final releaseDate = DateTime(2025, 7, 11);
      final movie = CinemaMovie(
        id: 'tmdb:300',
        tmdbId: 300,
        title: 'Superman: Legacy',
        overview: 'Clark Kent reconciles his Kryptonian heritage with his human upbringing.',
        posterUrl: 'https://image.tmdb.org/t/p/w500/superman.jpg',
        backdropUrl: 'https://image.tmdb.org/t/p/original/superman_bg.jpg',
        releaseDate: releaseDate,
        rating: 8.8,
        genre: 'Acción, Aventura, Fantasía',
        status: CinemaReleaseStatus.upcoming,
        trailerYoutubeKey: 'superman_teaser_key',
        imdbId: 'tt10638522',
      );

      // Act
      final media = movie.toMediaEntity();

      // Assert
      expect(media, isA<MediaEntity>());
      expect(media.id, equals('tmdb:300'));
      expect(media.title, equals('Superman: Legacy'));
      expect(media.overview, equals('Clark Kent reconciles his Kryptonian heritage with his human upbringing.'));
      expect(media.posterUrl, equals('https://image.tmdb.org/t/p/w500/superman.jpg'));
      expect(media.backdropUrl, equals('https://image.tmdb.org/t/p/original/superman_bg.jpg'));
      expect(media.releaseYear, equals(2025));
      expect(media.rating, equals(8.8));
      expect(media.genre, equals('Acción, Aventura, Fantasía'));
      expect(media.type, equals(MediaType.movie));
      expect(media.platform, equals(PlatformBadge.general));
      expect(media.trailerYoutubeKey, equals('superman_teaser_key'));
    });

    test('handles null optional attributes cleanly during toMediaEntity conversion', () {
      // Arrange
      const movie = CinemaMovie(
        id: 'minimal-movie',
        title: 'Minimal Movie',
        status: CinemaReleaseStatus.inTheaters,
      );

      // Act
      final media = movie.toMediaEntity();

      // Assert
      expect(media.id, equals('minimal-movie'));
      expect(media.title, equals('Minimal Movie'));
      expect(media.overview, isNull);
      expect(media.posterUrl, isNull);
      expect(media.backdropUrl, isNull);
      expect(media.releaseYear, isNull);
      expect(media.trailerYoutubeKey, isNull);
      expect(media.type, equals(MediaType.movie));
    });
  });

  group('CinemaMovie Entity - Serialization (toJson / fromJson)', () {
    test('serializes to JSON Map with expected keys and types', () {
      // Arrange
      final releaseDate = DateTime.utc(2026, 11, 20);
      final movie = CinemaMovie(
        id: 'tmdb:501',
        tmdbId: 501,
        title: 'Avatar: Fire and Ash',
        overview: 'The journey of Jake Sully and Neytiri continues.',
        posterUrl: 'https://image.tmdb.org/t/p/w500/avatar3.jpg',
        backdropUrl: 'https://image.tmdb.org/t/p/original/avatar3_bg.jpg',
        releaseDate: releaseDate,
        rating: 9.0,
        genre: 'Ciencia Ficción, Aventura',
        status: CinemaReleaseStatus.upcoming,
        trailerYoutubeKey: 'avatar3_key',
        imdbId: 'tt1757678',
      );

      // Act
      final json = movie.toJson();

      // Assert
      expect(json['id'], equals('tmdb:501'));
      expect(json['tmdbId'], equals(501));
      expect(json['title'], equals('Avatar: Fire and Ash'));
      expect(json['overview'], equals('The journey of Jake Sully and Neytiri continues.'));
      expect(json['posterUrl'], equals('https://image.tmdb.org/t/p/w500/avatar3.jpg'));
      expect(json['backdropUrl'], equals('https://image.tmdb.org/t/p/original/avatar3_bg.jpg'));
      expect(json['releaseDate'], equals(releaseDate.toIso8601String()));
      expect(json['rating'], equals(9.0));
      expect(json['genre'], equals('Ciencia Ficción, Aventura'));
      expect(json['status'], equals('upcoming'));
      expect(json['trailerYoutubeKey'], equals('avatar3_key'));
      expect(json['imdbId'], equals('tt1757678'));
    });

    test('reconstructs equivalent CinemaMovie from JSON Map', () {
      // Arrange
      final json = {
        'id': 'tmdb:602',
        'tmdbId': 602,
        'title': 'The Batman Part II',
        'overview': 'The Dark Knight descends deeper into the corruption of Gotham.',
        'posterUrl': 'https://image.tmdb.org/t/p/w500/batman2.jpg',
        'backdropUrl': 'https://image.tmdb.org/t/p/original/batman2_bg.jpg',
        'releaseDate': '2026-10-02T00:00:00.000Z',
        'rating': 8.9,
        'genre': 'Crimen, Drama, Acción',
        'status': 'upcoming',
        'trailerYoutubeKey': 'batman2_key',
        'imdbId': 'tt18778302',
      };

      // Act
      final reconstructed = CinemaMovie.fromJson(json);

      // Assert
      expect(reconstructed.id, equals('tmdb:602'));
      expect(reconstructed.tmdbId, equals(602));
      expect(reconstructed.title, equals('The Batman Part II'));
      expect(reconstructed.overview, equals('The Dark Knight descends deeper into the corruption of Gotham.'));
      expect(reconstructed.posterUrl, equals('https://image.tmdb.org/t/p/w500/batman2.jpg'));
      expect(reconstructed.backdropUrl, equals('https://image.tmdb.org/t/p/original/batman2_bg.jpg'));
      expect(reconstructed.releaseDate, equals(DateTime.parse('2026-10-02T00:00:00.000Z')));
      expect(reconstructed.rating, equals(8.9));
      expect(reconstructed.genre, equals('Crimen, Drama, Acción'));
      expect(reconstructed.status, equals(CinemaReleaseStatus.upcoming));
      expect(reconstructed.trailerYoutubeKey, equals('batman2_key'));
      expect(reconstructed.imdbId, equals('tt18778302'));
    });

    test('deserializes JSON with null optional fields safely using defaults', () {
      // Arrange
      final json = {
        'id': 'tmdb:703',
        'title': 'Indie Film',
        'status': 'inTheaters',
      };

      // Act
      final movie = CinemaMovie.fromJson(json);

      // Assert
      expect(movie.id, equals('tmdb:703'));
      expect(movie.title, equals('Indie Film'));
      expect(movie.status, equals(CinemaReleaseStatus.inTheaters));
      expect(movie.overview, isNull);
      expect(movie.posterUrl, isNull);
      expect(movie.backdropUrl, isNull);
      expect(movie.releaseDate, isNull);
      expect(movie.rating, equals(0.0));
      expect(movie.genre, equals('General'));
      expect(movie.trailerYoutubeKey, isNull);
      expect(movie.imdbId, isNull);
    });
  });
}
