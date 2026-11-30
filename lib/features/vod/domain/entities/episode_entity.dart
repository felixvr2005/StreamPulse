import 'package:flutter/foundation.dart';

@immutable
class EpisodeEntity {
  final String id;
  final int episodeNumber;
  final int seasonNumber;
  final String title;
  final String? overview;
  final String? thumbnailUrl;
  final int durationMinutes;
  final String streamUrl;

  const EpisodeEntity({
    required this.id,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.title,
    this.overview,
    this.thumbnailUrl,
    this.durationMinutes = 45,
    required this.streamUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'episodeNumber': episodeNumber,
        'seasonNumber': seasonNumber,
        'title': title,
        'overview': overview,
        'thumbnailUrl': thumbnailUrl,
        'durationMinutes': durationMinutes,
        'streamUrl': streamUrl,
      };

  factory EpisodeEntity.fromJson(Map<String, dynamic> json) => EpisodeEntity(
        id: json['id'] as String,
        episodeNumber: json['episodeNumber'] as int? ?? 1,
        seasonNumber: json['seasonNumber'] as int? ?? 1,
        title: json['title'] as String,
        overview: json['overview'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        durationMinutes: json['durationMinutes'] as int? ?? 45,
        streamUrl: json['streamUrl'] as String,
      );
}
