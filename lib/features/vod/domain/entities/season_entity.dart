import 'package:flutter/foundation.dart';
import 'episode_entity.dart';

@immutable
class SeasonEntity {
  final int seasonNumber;
  final String name;
  final String? posterUrl;
  final List<EpisodeEntity> episodes;

  const SeasonEntity({
    required this.seasonNumber,
    required this.name,
    this.posterUrl,
    required this.episodes,
  });

  Map<String, dynamic> toJson() => {
        'seasonNumber': seasonNumber,
        'name': name,
        'posterUrl': posterUrl,
        'episodes': episodes.map((e) => e.toJson()).toList(),
      };

  factory SeasonEntity.fromJson(Map<String, dynamic> json) => SeasonEntity(
        seasonNumber: json['seasonNumber'] as int? ?? 1,
        name: json['name'] as String? ?? 'Temporada 1',
        posterUrl: json['posterUrl'] as String?,
        episodes: (json['episodes'] as List<dynamic>?)
                ?.map((e) => EpisodeEntity.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
