import 'package:flutter/foundation.dart';
import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/vod_orchestration_result.dart';

enum NextEpisodePreloadStatus { idle, preloading, ready, error, none }

@immutable
class NextEpisodePreloadState {
  final NextEpisodePreloadStatus status;
  final String? currentImdbId;
  final EpisodeEntity? currentEpisode;
  final EpisodeEntity? nextEpisode;
  final VodOrchestrationResult? preloadedResult;
  final String? errorMessage;

  const NextEpisodePreloadState({
    this.status = NextEpisodePreloadStatus.idle,
    this.currentImdbId,
    this.currentEpisode,
    this.nextEpisode,
    this.preloadedResult,
    this.errorMessage,
  });

  bool get isPreloading => status == NextEpisodePreloadStatus.preloading;
  bool get isReady => status == NextEpisodePreloadStatus.ready && preloadedResult != null;
  bool get hasPreloaded => preloadedResult != null;

  NextEpisodePreloadState copyWith({
    NextEpisodePreloadStatus? status,
    String? currentImdbId,
    EpisodeEntity? currentEpisode,
    EpisodeEntity? nextEpisode,
    VodOrchestrationResult? preloadedResult,
    String? errorMessage,
  }) {
    return NextEpisodePreloadState(
      status: status ?? this.status,
      currentImdbId: currentImdbId ?? this.currentImdbId,
      currentEpisode: currentEpisode ?? this.currentEpisode,
      nextEpisode: nextEpisode ?? this.nextEpisode,
      preloadedResult: preloadedResult ?? this.preloadedResult,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NextEpisodePreloadState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          currentImdbId == other.currentImdbId &&
          currentEpisode == other.currentEpisode &&
          nextEpisode == other.nextEpisode &&
          preloadedResult == other.preloadedResult &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
        status,
        currentImdbId,
        currentEpisode,
        nextEpisode,
        preloadedResult,
        errorMessage,
      );
}
