import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';
import 'media_format_info.dart';

/// Candidato crudo con latencia para ser clasificado por el ranking de fuentes VOD.
@immutable
class RankedCandidate {
  final StreamSource source;
  final int ttfbMs;
  final String? language;

  const RankedCandidate({
    required this.source,
    required this.ttfbMs,
    this.language,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankedCandidate &&
          runtimeType == other.runtimeType &&
          source == other.source &&
          ttfbMs == other.ttfbMs &&
          language == other.language;

  @override
  int get hashCode => Object.hash(source, ttfbMs, language);
}

/// Tier de preferencia lingüística para clasificación de fuentes VOD.
enum VodLanguageTier {
  castellano,
  latino,
  vose,
  matchedOther,
  none,
}

/// Fuente VOD clasificada y ponderada con metadatos técnicos y puntuación total.
@immutable
class RankedVodSource {
  final StreamSource source;
  final ResolutionBadge resolution;
  final VideoCodecBadge? codec;
  final bool isIosNativeCodec;
  final bool matchesPreferredLanguage;
  final VodLanguageTier languageTier;
  final int ttfbMs;
  final int score;

  const RankedVodSource({
    required this.source,
    required this.resolution,
    this.codec,
    required this.isIosNativeCodec,
    required this.matchesPreferredLanguage,
    this.languageTier = VodLanguageTier.none,
    required this.ttfbMs,
    required this.score,
  });

  RankedVodSource copyWith({
    StreamSource? source,
    ResolutionBadge? resolution,
    VideoCodecBadge? codec,
    bool? isIosNativeCodec,
    bool? matchesPreferredLanguage,
    VodLanguageTier? languageTier,
    int? ttfbMs,
    int? score,
  }) {
    return RankedVodSource(
      source: source ?? this.source,
      resolution: resolution ?? this.resolution,
      codec: codec ?? this.codec,
      isIosNativeCodec: isIosNativeCodec ?? this.isIosNativeCodec,
      matchesPreferredLanguage:
          matchesPreferredLanguage ?? this.matchesPreferredLanguage,
      languageTier: languageTier ?? this.languageTier,
      ttfbMs: ttfbMs ?? this.ttfbMs,
      score: score ?? this.score,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankedVodSource &&
          runtimeType == other.runtimeType &&
          source == other.source &&
          resolution == other.resolution &&
          codec == other.codec &&
          isIosNativeCodec == other.isIosNativeCodec &&
          matchesPreferredLanguage == other.matchesPreferredLanguage &&
          languageTier == other.languageTier &&
          ttfbMs == other.ttfbMs &&
          score == other.score;

  @override
  int get hashCode => Object.hash(
        source,
        resolution,
        codec,
        isIosNativeCodec,
        matchesPreferredLanguage,
        languageTier,
        ttfbMs,
        score,
      );
}
