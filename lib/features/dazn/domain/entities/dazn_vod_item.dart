import 'package:flutter/foundation.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import 'dazn_category.dart';

@immutable
class DaznVodItem {
  final String id;
  final String title;
  final String? description;
  final DaznCategory category;
  final Duration? duration;
  final String? thumbnailUrl;
  final String? streamUrl;
  final DateTime? releaseDate;
  final double rating;

  const DaznVodItem({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    this.duration,
    this.thumbnailUrl,
    this.streamUrl,
    this.releaseDate,
    this.rating = 0.0,
  });

  MediaEntity toMediaEntity() {
    return MediaEntity(
      id: id,
      title: title,
      overview: description,
      posterUrl: thumbnailUrl,
      backdropUrl: thumbnailUrl,
      streamUrl: streamUrl,
      genre: category.displayName,
      platform: PlatformBadge.dazn,
      rating: rating,
      releaseYear: releaseDate?.year,
      type: MediaType.movie,
    );
  }

  DaznVodItem copyWith({
    String? id,
    String? title,
    String? description,
    DaznCategory? category,
    Duration? duration,
    String? thumbnailUrl,
    String? streamUrl,
    DateTime? releaseDate,
    double? rating,
  }) {
    return DaznVodItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      duration: duration ?? this.duration,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      releaseDate: releaseDate ?? this.releaseDate,
      rating: rating ?? this.rating,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DaznVodItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          category == other.category &&
          duration == other.duration &&
          thumbnailUrl == other.thumbnailUrl &&
          streamUrl == other.streamUrl &&
          releaseDate == other.releaseDate &&
          rating == other.rating;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        category,
        duration,
        thumbnailUrl,
        streamUrl,
        releaseDate,
        rating,
      );
}
