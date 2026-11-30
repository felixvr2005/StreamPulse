import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/season_entity.dart';
import 'next_episode_preload_state.dart';
import 'vod_orchestrator_providers.dart';

/// Notifier encargado de la precarga inteligente del siguiente episodio en series VOD.
/// Detecta cuando el tiempo restante es <= 180s (3 minutos) y dispara
/// en background la resolución anticipada de fuentes en VodSourceOrchestrator.
class NextEpisodePreloadNotifier extends Notifier<NextEpisodePreloadState> {
  static const int preloadThresholdSeconds = 180;

  @override
  NextEpisodePreloadState build() {
    return const NextEpisodePreloadState();
  }

  void onPlaybackPositionChanged({
    required String imdbId,
    required EpisodeEntity currentEpisode,
    required List<SeasonEntity> seasons,
    required Duration position,
    required Duration duration,
  }) {
    if (duration <= Duration.zero || position < Duration.zero) return;

    final remainingSeconds = duration.inSeconds - position.inSeconds;
    if (remainingSeconds > preloadThresholdSeconds) return;

    if (state.status != NextEpisodePreloadStatus.idle) return;

    final next = resolveNextEpisode(
      current: currentEpisode,
      seasons: seasons,
    );

    if (next == null) {
      state = state.copyWith(
        status: NextEpisodePreloadStatus.none,
        currentImdbId: imdbId,
        currentEpisode: currentEpisode,
      );
      return;
    }

    state = state.copyWith(
      status: NextEpisodePreloadStatus.preloading,
      currentImdbId: imdbId,
      currentEpisode: currentEpisode,
      nextEpisode: next,
    );

    _preloadNextEpisodeStreams(imdbId, next);
  }

  Future<void> _preloadNextEpisodeStreams(
    String imdbId,
    EpisodeEntity next,
  ) async {
    try {
      final orchestrator = ref.read(vodSourceOrchestratorProvider);
      final result = await orchestrator.resolveStreams(
        imdbId: imdbId,
        season: next.seasonNumber,
        episode: next.episodeNumber,
        title: next.title,
      );

      state = state.copyWith(
        status: NextEpisodePreloadStatus.ready,
        preloadedResult: result,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: NextEpisodePreloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const NextEpisodePreloadState();
  }

  static EpisodeEntity? resolveNextEpisode({
    required EpisodeEntity current,
    required List<SeasonEntity> seasons,
  }) {
    SeasonEntity? currentSeason;
    for (final s in seasons) {
      if (s.seasonNumber == current.seasonNumber) {
        currentSeason = s;
        break;
      }
    }
    if (currentSeason == null) return null;

    for (final ep in currentSeason.episodes) {
      if (ep.episodeNumber == current.episodeNumber + 1) {
        return ep;
      }
    }

    for (final s in seasons) {
      if (s.seasonNumber == current.seasonNumber + 1) {
        for (final ep in s.episodes) {
          if (ep.episodeNumber == 1) {
            return ep;
          }
        }
        if (s.episodes.isNotEmpty) {
          return s.episodes.first;
        }
      }
    }

    return null;
  }
}

final nextEpisodePreloadNotifierProvider =
    NotifierProvider<NextEpisodePreloadNotifier, NextEpisodePreloadState>(
  NextEpisodePreloadNotifier.new,
);
