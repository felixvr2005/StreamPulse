import 'package:flutter/foundation.dart';
import '../services/media_format_extractor.dart';
import 'media_format_info.dart';
import 'platform_badge.dart';
import 'season_entity.dart';

enum MediaType { movie, series }

@immutable
class MediaEntity {
  final String id;
  final String title;
  final String? overview;
  final String? posterUrl;
  final String? backdropUrl;
  final int? releaseYear;
  final double rating;
  final String genre;
  final MediaType type;
  final PlatformBadge platform;
  final String? streamUrl; // Para películas
  final List<SeasonEntity> seasons; // Para series
  final String? trailerYoutubeKey; // ID de YouTube para tráiler oficial (ej. 'b9EkMc79ZSU')
  final String? logoUrl; // Logotipo oficial PNG transparente (ClearLogo)
  final MediaFormatInfo? formatInfo; // Metadatos de resolución y tecnologías

  const MediaEntity({
    required this.id,
    required this.title,
    this.overview,
    this.posterUrl,
    this.backdropUrl,
    this.releaseYear,
    this.rating = 0.0,
    this.genre = 'General',
    this.type = MediaType.movie,
    this.platform = PlatformBadge.general,
    this.streamUrl,
    this.seasons = const [],
    this.trailerYoutubeKey,
    this.logoUrl,
    this.formatInfo,
  });

  bool get isSeries => type == MediaType.series;
  bool get isMovie => type == MediaType.movie;
  String? get trailerUrl => trailerYoutubeKey != null ? 'https://www.youtube.com/watch?v=$trailerYoutubeKey' : null;

  /// Retorna la información de formato explícita o la extrae automáticamente de forma diferida.
  MediaFormatInfo get resolvedFormatInfo =>
      formatInfo ?? MediaFormatExtractor.extractFromMedia(this);

  MediaEntity copyWith({
    String? id,
    String? title,
    String? overview,
    String? posterUrl,
    String? backdropUrl,
    int? releaseYear,
    double? rating,
    String? genre,
    MediaType? type,
    PlatformBadge? platform,
    String? streamUrl,
    List<SeasonEntity>? seasons,
    String? trailerYoutubeKey,
    String? logoUrl,
    MediaFormatInfo? formatInfo,
  }) {
    return MediaEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      releaseYear: releaseYear ?? this.releaseYear,
      rating: rating ?? this.rating,
      genre: genre ?? this.genre,
      type: type ?? this.type,
      platform: platform ?? this.platform,
      streamUrl: streamUrl ?? this.streamUrl,
      seasons: seasons ?? this.seasons,
      trailerYoutubeKey: trailerYoutubeKey ?? this.trailerYoutubeKey,
      logoUrl: logoUrl ?? this.logoUrl,
      formatInfo: formatInfo ?? this.formatInfo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'posterUrl': posterUrl,
        'backdropUrl': backdropUrl,
        'releaseYear': releaseYear,
        'rating': rating,
        'genre': genre,
        'type': type.name,
        'platform': platform.name,
        'streamUrl': streamUrl,
        'seasons': seasons.map((s) => s.toJson()).toList(),
        'trailerYoutubeKey': trailerYoutubeKey,
        'logoUrl': logoUrl,
        if (formatInfo != null) 'formatInfo': formatInfo!.toJson(),
      };

  factory MediaEntity.fromJson(Map<String, dynamic> json) => MediaEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        overview: json['overview'] as String?,
        posterUrl: json['posterUrl'] as String?,
        backdropUrl: json['backdropUrl'] as String?,
        releaseYear: json['releaseYear'] as int?,
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
        genre: json['genre'] as String? ?? 'General',
        type: json['type'] == 'series' ? MediaType.series : MediaType.movie,
        platform: PlatformBadge.values.firstWhere(
          (p) => p.name == json['platform'],
          orElse: () => PlatformBadge.general,
        ),
        streamUrl: json['streamUrl'] as String?,
        seasons: (json['seasons'] as List<dynamic>?)
                ?.map((s) => SeasonEntity.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
        trailerYoutubeKey: json['trailerYoutubeKey'] as String?,
        logoUrl: json['logoUrl'] as String?,
        formatInfo: json['formatInfo'] != null
            ? MediaFormatInfo.fromJson(json['formatInfo'] as Map<String, dynamic>)
            : null,
      );
}
