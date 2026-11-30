import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';
import 'ranked_vod_source.dart';

/// Resultado completo de la orquestación y carrera de fuentes VOD.
@immutable
class VodOrchestrationResult {
  final StreamSource selectedSource;
  final List<RankedVodSource> verifiedDirectStreams;
  final List<StreamSource> fallbackEmbedServers;
  final bool isDirectStream;
  final int resolutionTimeMs;

  const VodOrchestrationResult({
    required this.selectedSource,
    this.verifiedDirectStreams = const [],
    this.fallbackEmbedServers = const [],
    required this.isDirectStream,
    required this.resolutionTimeMs,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VodOrchestrationResult &&
          runtimeType == other.runtimeType &&
          selectedSource == other.selectedSource &&
          listEquals(verifiedDirectStreams, other.verifiedDirectStreams) &&
          listEquals(fallbackEmbedServers, other.fallbackEmbedServers) &&
          isDirectStream == other.isDirectStream &&
          resolutionTimeMs == other.resolutionTimeMs;

  @override
  int get hashCode => Object.hash(
        selectedSource,
        Object.hashAll(verifiedDirectStreams),
        Object.hashAll(fallbackEmbedServers),
        isDirectStream,
        resolutionTimeMs,
      );
}
