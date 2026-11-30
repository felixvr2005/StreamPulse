import 'package:flutter/foundation.dart';

/// Candidato inmutable para resolver un episodio en proveedores VOD y Stremio.
@immutable
class VodEpisodeCandidate {
  final int season;
  final int episode;
  final int? secondaryEpisode;
  final bool isSpecial;
  final bool isDoubleEpisode;
  final String? alternateQuery;
  final String? label;

  const VodEpisodeCandidate({
    required this.season,
    required this.episode,
    this.secondaryEpisode,
    this.isSpecial = false,
    this.isDoubleEpisode = false,
    this.alternateQuery,
    this.label,
  });

  /// Código de episodio estándar SxxExx (ej. S01E05, S00E01).
  String get formattedCode {
    final sStr = season.toString().padLeft(2, '0');
    final eStr = episode.toString().padLeft(2, '0');
    if (isDoubleEpisode && secondaryEpisode != null) {
      final secStr = secondaryEpisode!.toString().padLeft(2, '0');
      return 'S${sStr}E$eStr-E$secStr';
    }
    return 'S${sStr}E$eStr';
  }

  VodEpisodeCandidate copyWith({
    int? season,
    int? episode,
    int? secondaryEpisode,
    bool? isSpecial,
    bool? isDoubleEpisode,
    String? alternateQuery,
    String? label,
  }) {
    return VodEpisodeCandidate(
      season: season ?? this.season,
      episode: episode ?? this.episode,
      secondaryEpisode: secondaryEpisode ?? this.secondaryEpisode,
      isSpecial: isSpecial ?? this.isSpecial,
      isDoubleEpisode: isDoubleEpisode ?? this.isDoubleEpisode,
      alternateQuery: alternateQuery ?? this.alternateQuery,
      label: label ?? this.label,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VodEpisodeCandidate &&
          runtimeType == other.runtimeType &&
          season == other.season &&
          episode == other.episode &&
          secondaryEpisode == other.secondaryEpisode &&
          isSpecial == other.isSpecial &&
          isDoubleEpisode == other.isDoubleEpisode &&
          alternateQuery == other.alternateQuery &&
          label == other.label;

  @override
  int get hashCode => Object.hash(
        season,
        episode,
        secondaryEpisode,
        isSpecial,
        isDoubleEpisode,
        alternateQuery,
        label,
      );
}
