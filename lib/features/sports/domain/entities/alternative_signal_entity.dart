import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';
import 'signal_quality_tier.dart';

@immutable
class AlternativeSignalEntity implements Comparable<AlternativeSignalEntity> {
  final String id;
  final String name;
  final StreamSource streamSource;
  final SignalQualityTier tier;
  final int latencyMs;
  final double qualityScore;
  final String? broadcaster;
  final String? resolution;
  final int? bitrateKbps;

  const AlternativeSignalEntity({
    required this.id,
    required this.name,
    required this.streamSource,
    required this.tier,
    this.latencyMs = 150,
    this.qualityScore = 50.0,
    this.broadcaster,
    this.resolution,
    this.bitrateKbps,
  });

  static double calculateQualityScore({
    required SignalQualityTier tier,
    int latencyMs = 150,
    bool isOfficialBroadcaster = false,
  }) {
    final baseTierScore = tier.priorityWeight * 0.8;
    final officialBonus = isOfficialBroadcaster ? 15.0 : 0.0;
    final latencyBonus = (1000 - latencyMs.clamp(0, 1000)) / 100.0;
    return baseTierScore + officialBonus + latencyBonus;
  }

  @override
  int compareTo(AlternativeSignalEntity other) {
    return other.qualityScore.compareTo(qualityScore);
  }

  AlternativeSignalEntity copyWith({
    String? id,
    String? name,
    StreamSource? streamSource,
    SignalQualityTier? tier,
    int? latencyMs,
    double? qualityScore,
    String? broadcaster,
    String? resolution,
    int? bitrateKbps,
  }) {
    return AlternativeSignalEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      streamSource: streamSource ?? this.streamSource,
      tier: tier ?? this.tier,
      latencyMs: latencyMs ?? this.latencyMs,
      qualityScore: qualityScore ?? this.qualityScore,
      broadcaster: broadcaster ?? this.broadcaster,
      resolution: resolution ?? this.resolution,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlternativeSignalEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          streamSource == other.streamSource &&
          tier == other.tier &&
          latencyMs == other.latencyMs &&
          qualityScore == other.qualityScore &&
          broadcaster == other.broadcaster &&
          resolution == other.resolution &&
          bitrateKbps == other.bitrateKbps;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        streamSource,
        tier,
        latencyMs,
        qualityScore,
        broadcaster,
        resolution,
        bitrateKbps,
      );
}
