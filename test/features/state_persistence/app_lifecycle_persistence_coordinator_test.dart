import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/features/favorites/data/models/watch_progress.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/entities/playback_recovery_session.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/repositories/state_persistence_repository.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/services/app_lifecycle_persistence_coordinator.dart';

class MockStatePersistenceRepository extends Mock
    implements StatePersistenceRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppLifecyclePersistenceCoordinator TDD Tests', () {
    late MockStatePersistenceRepository mockRepository;
    late List<WatchProgress> persistedProgressList;

    setUp(() {
      mockRepository = MockStatePersistenceRepository();
      persistedProgressList = [];
      registerFallbackValue(
        PlaybackRecoverySession(
          sessionId: 'fallback',
          streamUrl: 'https://test.com/stream.m3u8',
          title: 'Fallback',
          currentScreen: 'player',
          positionInSeconds: 0,
          durationInSeconds: 100,
          savedAt: DateTime.now(),
        ),
      );
      when(() => mockRepository.saveSnapshot(any()))
          .thenAnswer((_) async {});
      when(() => mockRepository.markSessionCompleted())
          .thenAnswer((_) async {});
    });

    test('default interval is 10 seconds for session persistence', () {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
      );
      expect(coordinator.interval, equals(const Duration(seconds: 10)));
    });

    test('persists mediaId, audioTrackIndex, subtitleTrackIndex, and activeServer to WatchProgress', () async {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
        onPersistWatchProgress: (progress) async {
          persistedProgressList.add(progress);
        },
      );

      final initialSession = PlaybackRecoverySession(
        sessionId: 'session_01',
        streamUrl: 'https://cdn.example.com/movie.m3u8',
        title: 'Interstellar',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 3600,
        durationInSeconds: 10800,
        savedAt: DateTime.now(),
        mediaId: 'tmdb_157336',
        audioTrackIndex: 2,
        subtitleTrackIndex: 1,
        activeServer: 'https://primary.server.cdn',
      );

      coordinator.startTracking(initialSession);
      await coordinator.flushSnapshot();

      expect(persistedProgressList, hasLength(1));
      final saved = persistedProgressList.first;
      expect(saved.streamUrl, equals('https://cdn.example.com/movie.m3u8'));
      expect(saved.title, equals('Interstellar'));
      expect(saved.positionInSeconds, equals(3600));
      expect(saved.durationInSeconds, equals(10800));
      expect(saved.mediaId, equals('tmdb_157336'));
      expect(saved.audioTrackIndex, equals(2));
      expect(saved.subtitleTrackIndex, equals(1));
      expect(saved.activeServer, equals('https://primary.server.cdn'));

      coordinator.stopTracking();
    });

    test('updates tracks and activeServer dynamically and persists updated values', () async {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
        onPersistWatchProgress: (progress) async {
          persistedProgressList.add(progress);
        },
      );

      final initialSession = PlaybackRecoverySession(
        sessionId: 'session_02',
        streamUrl: 'https://cdn.example.com/series.m3u8',
        title: 'Breaking Bad S01E01',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 120,
        durationInSeconds: 3000,
        savedAt: DateTime.now(),
        mediaId: 'series_bb_01',
        audioTrackIndex: 0,
        subtitleTrackIndex: null,
        activeServer: 'server_a',
      );

      coordinator.startTracking(initialSession);

      // User switches audio track, subtitles, and server fails over to server_b
      coordinator.updateTracksAndServer(
        audioTrackIndex: 3,
        subtitleTrackIndex: 2,
        activeServer: 'server_b',
      );
      coordinator.updatePosition(240);

      await coordinator.flushSnapshot();

      expect(persistedProgressList, isNotEmpty);
      final latest = persistedProgressList.last;
      expect(latest.positionInSeconds, equals(240));
      expect(latest.audioTrackIndex, equals(3));
      expect(latest.subtitleTrackIndex, equals(2));
      expect(latest.activeServer, equals('server_b'));

      coordinator.stopTracking();
    });

    test('flushes immediately on AppLifecycleState.paused without waiting for 10s timer', () async {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
        interval: const Duration(seconds: 10),
        onPersistWatchProgress: (progress) async {
          persistedProgressList.add(progress);
        },
      );

      final session = PlaybackRecoverySession(
        sessionId: 'session_03',
        streamUrl: 'https://cdn.example.com/live.m3u8',
        title: 'Live Sports',
        currentScreen: 'player',
        positionInSeconds: 500,
        durationInSeconds: 7200,
        savedAt: DateTime.now(),
        mediaId: 'match_01',
        audioTrackIndex: 1,
        subtitleTrackIndex: null,
        activeServer: 'live_node_1',
      );

      coordinator.startTracking(session);
      expect(persistedProgressList, isEmpty);

      // Simulate app paused (minimized / incoming call)
      coordinator.didChangeAppLifecycleState(AppLifecycleState.paused);
      await pumpEventQueue();

      verify(() => mockRepository.saveSnapshot(any())).called(1);
      expect(persistedProgressList, hasLength(1));
      expect(persistedProgressList.first.mediaId, equals('match_01'));

      coordinator.stopTracking();
    });

    test('flushes immediately on AppLifecycleState.inactive', () async {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
        interval: const Duration(seconds: 10),
        onPersistWatchProgress: (progress) async {
          persistedProgressList.add(progress);
        },
      );

      final session = PlaybackRecoverySession(
        sessionId: 'session_04',
        streamUrl: 'https://cdn.example.com/movie2.m3u8',
        title: 'Movie 2',
        currentScreen: 'player',
        positionInSeconds: 900,
        durationInSeconds: 7200,
        savedAt: DateTime.now(),
        mediaId: 'movie_02',
      );

      coordinator.startTracking(session);
      coordinator.didChangeAppLifecycleState(AppLifecycleState.inactive);
      await pumpEventQueue();

      verify(() => mockRepository.saveSnapshot(any())).called(1);
      expect(persistedProgressList, hasLength(1));

      coordinator.stopTracking();
    });

    test('periodic 10s timer triggers periodic snapshots during playback', () async {
      final coordinator = AppLifecyclePersistenceCoordinator(
        repository: mockRepository,
        interval: const Duration(milliseconds: 50), // fast tick for testing
        onPersistWatchProgress: (progress) async {
          persistedProgressList.add(progress);
        },
      );

      final session = PlaybackRecoverySession(
        sessionId: 'session_05',
        streamUrl: 'https://cdn.example.com/timer.m3u8',
        title: 'Timer Test',
        currentScreen: 'player',
        positionInSeconds: 10,
        durationInSeconds: 1000,
        savedAt: DateTime.now(),
      );

      coordinator.startTracking(session);
      await Future<void>.delayed(const Duration(milliseconds: 160));

      expect(persistedProgressList.length, greaterThanOrEqualTo(2));
      coordinator.stopTracking();
    });
  });
}
