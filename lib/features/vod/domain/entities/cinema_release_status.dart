import 'package:flutter/material.dart';
import 'media_entity.dart';
import 'platform_badge.dart';

/// Estado oficial de disponibilidad cinematográfica y digital.
enum CinemaReleaseStatus {
  inTheaters(
    label: 'EN CINES',
    badgeColor: Color(0xFFE50914),
    icon: Icons.local_movies_rounded,
  ),
  upcoming(
    label: 'PRÓXIMAMENTE',
    badgeColor: Color(0xFFFF9800),
    icon: Icons.calendar_month_rounded,
  ),
  digitalAvailable(
    label: 'ESTRENO HD',
    badgeColor: Color(0xFF00E676),
    icon: Icons.play_arrow_rounded,
  );

  final String label;
  final Color badgeColor;
  final IconData icon;

  const CinemaReleaseStatus({
    required this.label,
    required this.badgeColor,
    required this.icon,
  });

  bool get canStreamImmediately => this == CinemaReleaseStatus.digitalAvailable;
  bool get requiresTrailerOrReminder => !canStreamImmediately;
}

/// Entidad inmutable de dominio para películas de cartelera, estrenos y VOD digital.
@immutable
class CinemaMovie {
  final String id;
  final int? tmdbId;
  final String title;
  final String? overview;
  final String? posterUrl;
  final String? backdropUrl;
  final DateTime? releaseDate;
  final double rating;
  final String genre;
  final CinemaReleaseStatus status;
  final String? trailerYoutubeKey;
  final String? imdbId;

  const CinemaMovie({
    required this.id,
    this.tmdbId,
    required this.title,
    this.overview,
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    this.rating = 0.0,
    this.genre = 'General',
    required this.status,
    this.trailerYoutubeKey,
    this.imdbId,
  });

  /// Días restantes hasta el estreno oficial (0 si es hoy o fecha pasada).
  int get daysUntilRelease {
    if (releaseDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      releaseDate!.year,
      releaseDate!.month,
      releaseDate!.day,
    );
    final diff = target.difference(today).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Convierte la película de cartelera a la entidad estándar de reproducción MediaEntity.
  MediaEntity toMediaEntity({String? streamUrl}) {
    return MediaEntity(
      id: id,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseYear: releaseDate?.year,
      rating: rating,
      genre: genre,
      type: MediaType.movie,
      platform: PlatformBadge.general,
      streamUrl: streamUrl,
      trailerYoutubeKey: trailerYoutubeKey,
    );
  }

  CinemaMovie copyWith({
    String? id,
    int? tmdbId,
    String? title,
    String? overview,
    String? posterUrl,
    String? backdropUrl,
    DateTime? releaseDate,
    double? rating,
    String? genre,
    CinemaReleaseStatus? status,
    String? trailerYoutubeKey,
    String? imdbId,
  }) {
    return CinemaMovie(
      id: id ?? this.id,
      tmdbId: tmdbId ?? this.tmdbId,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      releaseDate: releaseDate ?? this.releaseDate,
      rating: rating ?? this.rating,
      genre: genre ?? this.genre,
      status: status ?? this.status,
      trailerYoutubeKey: trailerYoutubeKey ?? this.trailerYoutubeKey,
      imdbId: imdbId ?? this.imdbId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tmdbId': tmdbId,
        'title': title,
        'overview': overview,
        'posterUrl': posterUrl,
        'backdropUrl': backdropUrl,
        'releaseDate': releaseDate?.toIso8601String(),
        'rating': rating,
        'genre': genre,
        'status': status.name,
        'trailerYoutubeKey': trailerYoutubeKey,
        'imdbId': imdbId,
      };

  factory CinemaMovie.fromJson(Map<String, dynamic> json) => CinemaMovie(
        id: json['id'] as String,
        tmdbId: json['tmdbId'] as int?,
        title: json['title'] as String,
        overview: json['overview'] as String?,
        posterUrl: json['posterUrl'] as String?,
        backdropUrl: json['backdropUrl'] as String?,
        releaseDate: json['releaseDate'] != null
            ? DateTime.tryParse(json['releaseDate'] as String)
            : null,
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
        genre: json['genre'] as String? ?? 'General',
        status: CinemaReleaseStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => CinemaReleaseStatus.inTheaters,
        ),
        trailerYoutubeKey: json['trailerYoutubeKey'] as String?,
        imdbId: json['imdbId'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CinemaMovie &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          tmdbId == other.tmdbId &&
          title == other.title &&
          overview == other.overview &&
          posterUrl == other.posterUrl &&
          backdropUrl == other.backdropUrl &&
          releaseDate == other.releaseDate &&
          rating == other.rating &&
          genre == other.genre &&
          status == other.status &&
          trailerYoutubeKey == other.trailerYoutubeKey &&
          imdbId == other.imdbId;

  @override
  int get hashCode => Object.hash(
        id,
        tmdbId,
        title,
        overview,
        posterUrl,
        backdropUrl,
        releaseDate,
        rating,
        genre,
        status,
        trailerYoutubeKey,
        imdbId,
      );
}
