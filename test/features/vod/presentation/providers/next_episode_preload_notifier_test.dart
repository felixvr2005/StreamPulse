import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/episode_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/season_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/vod_orchestration_result.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_source_orchestrator.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/next_episode_preload_notifier.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/next_episode_preload_state.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_orchestrator_providers.dart';

class MockVodSourceOrchestrator extends Mock implements VodSourceOrchestrator {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const Duration(milliseconds: 1950));
  });

  late MockVodSourceOrchestrator mockOrchestrator;
  late ProviderContainer container;

  // Build Season 1 (10 episodes) and Season 2 (8 episodes)
  final season1Episodes = List.generate(
    10,
    (index) => EpisodeEntity(
      id: 's1_ep_${index + 1}',
      episodeNumber: index + 1,
      seasonNumber: 1,
      title: 'Episode S01E${index + 1}',
      streamUrl: 'https://cdn.example.com/s1_e${index + 1}.mp4',
    ),
  );

  final season2Episodes = List.generate(
    8,
    (index) => EpisodeEntity(
      id: 's2_ep_${index + 1}',
      episodeNumber: index + 1,
      seasonNumber: 2,
      title: 'Episode S02E${index + 1}',
      streamUrl: 'https://cdn.example.com/s2_e${index + 1}.mp4',
    ),
  );

  final testSeasons = [
    SeasonEntity(
      seasonNumber: 1,
      name: 'Season 1',
      episodes: season1Episodes,
    ),
    SeasonEntity(
      seasonNumber: 2,
      name: 'Season 2',
      episodes: season2Episodes,
    ),
  ];

  const mockOrchestrationResult = VodOrchestrationResult(
    selectedSource: StreamSource(
      label: 'VidLink Fast',
      url: 'https://vidlink.pro/stream/preloaded_ep.m3u8',
    ),
    isDirectStream: true,
    resolutionTimeMs: 120,
  );

  setUp(() {
    mockOrchestrator = MockVodSourceOrchestrator();

    when(
      () => mockOrchestrator.resolveStreams(
        imdbId: any(named: 'imdbId'),
        season: any(named: 'season'),
        episode: any(named: 'episode'),
        title: any(named: 'title'),
        deadline: any(named: 'deadline'),
      ),
    ).thenAnswer((_) async => mockOrchestrationResult);

    container = ProviderContainer(
      overrides: [
        vodSourceOrchestratorProvider.overrideWithValue(mockOrchestrator),
      ],
    );
    container.listen(nextEpisodePreloadNotifierProvider, (_, _) {});
  });

  tearDown(() {
    container.dispose();
  });

  group('NextEpisodePreloadNotifier - Threshold Trigger Logic (<= 180s)', () {
    const totalDuration = Duration(minutes: 50); // 3000 seconds

    test('does NOT trigger preloading when remaining time is greater than 180s', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0]; // S1E1

      // Act: Position at 40 mins (remaining = 10 mins = 600s > 180s)
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: const Duration(minutes: 40),
        duration: totalDuration,
      );

      // Assert: Status remains idle and orchestrator is not called
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.idle));
      expect(state.hasPreloaded, isFalse);
      expect(state.nextEpisode, isNull);

      verifyNever(
        () => mockOrchestrator.resolveStreams(
          imdbId: any(named: 'imdbId'),
          season: any(named: 'season'),
          episode: any(named: 'episode'),
          title: any(named: 'title'),
        ),
      );
    });

    test('does NOT trigger at 181 seconds remaining (boundary check)', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0];

      // Act: Remaining = 181s
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 181),
        duration: totalDuration,
      );

      // Assert
      expect(container.read(nextEpisodePreloadNotifierProvider).status, equals(NextEpisodePreloadStatus.idle));
      verifyNever(() => mockOrchestrator.resolveStreams(
            imdbId: any(named: 'imdbId'),
            season: any(named: 'season'),
            episode: any(named: 'episode'),
          ));
    });

    test('triggers preloading when remaining time is exactly 180s (boundary check)', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0]; // S1E1

      // Act: Remaining exactly 180 seconds
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 180),
        duration: totalDuration,
      );

      // Wait for async resolution
      await Future.delayed(const Duration(milliseconds: 50));

      // Assert: Preload completed successfully
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.ready));
      expect(state.hasPreloaded, isTrue);
      expect(state.nextEpisode?.episodeNumber, equals(2)); // S1E2

      verify(
        () => mockOrchestrator.resolveStreams(
          imdbId: 'tt1234567',
          season: 1,
          episode: 2,
          title: 'Episode S01E2',
        ),
      ).called(1);
    });

    test('triggers preloading when remaining time is under 180s (e.g. 120s remaining)', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0];

      // Act: Remaining = 120s
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 120),
        duration: totalDuration,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Assert
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.ready));
      expect(state.hasPreloaded, isTrue);
      expect(state.preloadedResult, equals(mockOrchestrationResult));
    });

    test('idempotency: subsequent position ticks while remaining <= 180s do NOT trigger multiple calls', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0];

      // Act: 4 ticks in remaining window
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 175),
        duration: totalDuration,
      );

      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 170),
        duration: totalDuration,
      );

      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: totalDuration - const Duration(seconds: 165),
        duration: totalDuration,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Assert: resolveStreams was called exactly ONCE
      verify(
        () => mockOrchestrator.resolveStreams(
          imdbId: 'tt1234567',
          season: 1,
          episode: 2,
          title: any(named: 'title'),
        ),
      ).called(1);
    });
  });

  group('NextEpisodePreloadNotifier - Next Episode Resolution Logic', () {
    test('resolves S1E2 when current episode is S1E1', () {
      // Arrange
      final currentEp = season1Episodes[0]; // S1E1

      // Act
      final nextEp = NextEpisodePreloadNotifier.resolveNextEpisode(
        current: currentEp,
        seasons: testSeasons,
      );

      // Assert
      expect(nextEp, isNotNull);
      expect(nextEp!.seasonNumber, equals(1));
      expect(nextEp.episodeNumber, equals(2));
      expect(nextEp.title, equals('Episode S01E2'));
    });

    test('resolves S2E1 when current episode is final episode of season 1 (S1E10)', () {
      // Arrange: S1E10 is the last episode of Season 1
      final currentEp = season1Episodes[9]; // S1E10

      // Act
      final nextEp = NextEpisodePreloadNotifier.resolveNextEpisode(
        current: currentEp,
        seasons: testSeasons,
      );

      // Assert: Crosses season boundary to Season 2 Episode 1
      expect(nextEp, isNotNull);
      expect(nextEp!.seasonNumber, equals(2));
      expect(nextEp.episodeNumber, equals(1));
      expect(nextEp.title, equals('Episode S02E1'));
    });

    test('resolves null when current episode is the final episode of the final season (series finale)', () {
      // Arrange: S2E8 is the last episode of the last season
      final currentEp = season2Episodes[7]; // S2E8

      // Act
      final nextEp = NextEpisodePreloadNotifier.resolveNextEpisode(
        current: currentEp,
        seasons: testSeasons,
      );

      // Assert: Series has ended, no next episode
      expect(nextEp, isNull);
    });

    test('handles finale gracefully during playback: sets status = none and does not call orchestrator', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final finalEp = season2Episodes[7]; // S2E8 (series finale)

      // Act: Playback reaches <= 180s on series finale
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: finalEp,
        seasons: testSeasons,
        position: const Duration(minutes: 48),
        duration: const Duration(minutes: 50),
      );

      await Future.delayed(const Duration(milliseconds: 30));

      // Assert: Status is none, no crash, no orchestrator call
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.none));
      expect(state.nextEpisode, isNull);
      expect(state.hasPreloaded, isFalse);

      verifyNever(
        () => mockOrchestrator.resolveStreams(
          imdbId: any(named: 'imdbId'),
          season: any(named: 'season'),
          episode: any(named: 'episode'),
        ),
      );
    });

    test('handles empty seasons list or invalid current episode gracefully', () {
      // Arrange
      const phantomEp = EpisodeEntity(
        id: 'phantom',
        episodeNumber: 99,
        seasonNumber: 99,
        title: 'Non-existent',
        streamUrl: 'https://example.com',
      );

      // Act & Assert
      expect(
        NextEpisodePreloadNotifier.resolveNextEpisode(current: phantomEp, seasons: const []),
        isNull,
      );
      expect(
        NextEpisodePreloadNotifier.resolveNextEpisode(current: phantomEp, seasons: testSeasons),
        isNull,
      );
    });
  });

  group('NextEpisodePreloadNotifier - Error Handling and Reset', () {
    test('handles background orchestrator failure gracefully by capturing error without throwing', () async {
      // Arrange
      final orchestratorError = Exception('All VOD providers failed pre-flight verification');
      when(
        () => mockOrchestrator.resolveStreams(
          imdbId: any(named: 'imdbId'),
          season: any(named: 'season'),
          episode: any(named: 'episode'),
          title: any(named: 'title'),
          deadline: any(named: 'deadline'),
        ),
      ).thenThrow(orchestratorError);

      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0];

      // Act
      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: const Duration(minutes: 48),
        duration: const Duration(minutes: 50),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Assert: State moves to error, player is not disrupted
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.error));
      expect(state.hasPreloaded, isFalse);
      expect(state.errorMessage, isNotNull);
    });

    test('reset clears preloaded state back to idle', () async {
      // Arrange
      final notifier = container.read(nextEpisodePreloadNotifierProvider.notifier);
      final currentEp = season1Episodes[0];

      notifier.onPlaybackPositionChanged(
        imdbId: 'tt1234567',
        currentEpisode: currentEp,
        seasons: testSeasons,
        position: const Duration(minutes: 48),
        duration: const Duration(minutes: 50),
      );
      await Future.delayed(const Duration(milliseconds: 50));
      expect(container.read(nextEpisodePreloadNotifierProvider).hasPreloaded, isTrue);

      // Act
      notifier.reset();

      // Assert
      final state = container.read(nextEpisodePreloadNotifierProvider);
      expect(state.status, equals(NextEpisodePreloadStatus.idle));
      expect(state.hasPreloaded, isFalse);
      expect(state.nextEpisode, isNull);
      expect(state.preloadedResult, isNull);
    });
  });
}
