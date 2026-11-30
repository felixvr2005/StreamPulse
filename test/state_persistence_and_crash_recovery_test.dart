import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/core/theme/app_theme.dart';
import 'package:iptv_stream_app/features/state_persistence/data/datasources/state_persistence_local_datasource.dart';
import 'package:iptv_stream_app/features/state_persistence/data/repositories/state_persistence_repository_impl.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/entities/playback_recovery_session.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/repositories/state_persistence_repository.dart';
import 'package:iptv_stream_app/features/state_persistence/domain/services/app_lifecycle_persistence_coordinator.dart';
import 'package:iptv_stream_app/features/state_persistence/presentation/providers/recovery_session_providers.dart';
import 'package:iptv_stream_app/features/state_persistence/presentation/widgets/playback_resume_floating_banner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('state_persistence_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  // =========================================================================
  // GRUPO 1: Capa de Dominio - PlaybackRecoverySession Entity & Value Objects
  // =========================================================================
  group('Prompt 82 - Group 1: Domain Entity PlaybackRecoverySession Tests', () {
    final fixedTimestamp = DateTime(2026, 11, 20, 15, 30, 45);

    final sampleSession = PlaybackRecoverySession(
      sessionId: 'session_rec_001',
      streamUrl: 'https://cdn.streampulse.io/live/ch1/index.m3u8',
      title: 'Avatar: El Sentido del Agua',
      currentScreen: 'player_fullscreen',
      positionInSeconds: 3665, // 01:01:05
      durationInSeconds: 7200, // 02:00:00
      savedAt: fixedTimestamp,
      isCleanExit: false,
      channelOrCategory: 'VOD Sci-Fi',
      posterUrl: 'https://cdn.streampulse.io/posters/avatar.jpg',
      audioTrackIndex: 1,
      subtitleTrackIndex: 2,
      playbackRate: 1.0,
    );

    test('instantiates with all fields and validates copyWith immutability', () {
      // Act
      final updated = sampleSession.copyWith(
        positionInSeconds: 3720,
        currentScreen: 'pip_mode',
        isCleanExit: true,
      );

      // Assert: original remains untouched
      expect(sampleSession.positionInSeconds, equals(3665));
      expect(sampleSession.currentScreen, equals('player_fullscreen'));
      expect(sampleSession.isCleanExit, isFalse);

      // Assert: updated has new values and preserves remaining
      expect(updated.positionInSeconds, equals(3720));
      expect(updated.currentScreen, equals('pip_mode'));
      expect(updated.isCleanExit, isTrue);
      expect(updated.sessionId, equals('session_rec_001'));
      expect(updated.title, equals('Avatar: El Sentido del Agua'));
      expect(updated.durationInSeconds, equals(7200));
      expect(updated.channelOrCategory, equals('VOD Sci-Fi'));
      expect(updated.audioTrackIndex, equals(1));
    });

    test('formattedPosition formats seconds across 0s, short minutes, and long hours', () {
      // 0 seconds
      final zeroSession = sampleSession.copyWith(positionInSeconds: 0);
      expect(zeroSession.formattedPosition, equals('00:00'));

      // 45 seconds
      final secondsSession = sampleSession.copyWith(positionInSeconds: 45);
      expect(secondsSession.formattedPosition, equals('00:45'));

      // 1 minute 15 seconds (75s)
      final minSession = sampleSession.copyWith(positionInSeconds: 75);
      expect(minSession.formattedPosition, equals('01:15'));

      // 1 hour 1 minute 5 seconds (3665s)
      final hourSession = sampleSession.copyWith(positionInSeconds: 3665);
      expect(hourSession.formattedPosition, equals('01:01:05'));

      // 2 hours exactly (7200s)
      final twoHourSession = sampleSession.copyWith(positionInSeconds: 7200);
      expect(twoHourSession.formattedPosition, equals('02:00:00'));
    });

    test('formattedDuration formats total video duration across minutes and hours', () {
      final zeroDuration = sampleSession.copyWith(durationInSeconds: 0);
      expect(zeroDuration.formattedDuration, equals('00:00'));

      final thirtyMins = sampleSession.copyWith(durationInSeconds: 1800);
      expect(thirtyMins.formattedDuration, equals('30:00'));

      final hourAndHalf = sampleSession.copyWith(durationInSeconds: 5400);
      expect(hourAndHalf.formattedDuration, equals('01:30:00'));
    });

    test('computes playbackFraction and progressPercentage with safety boundaries', () {
      // 50% progress
      final halfSession = sampleSession.copyWith(
        positionInSeconds: 3600,
        durationInSeconds: 7200,
      );
      expect(halfSession.playbackFraction, closeTo(0.5, 0.001));
      expect(halfSession.progressPercentage, closeTo(50.0, 0.01));
      expect(halfSession.formattedProgress, equals('50%'));

      // Zero duration (live stream without known length)
      final liveSession = sampleSession.copyWith(
        positionInSeconds: 120,
        durationInSeconds: 0,
      );
      expect(liveSession.playbackFraction, equals(0.0));
      expect(liveSession.progressPercentage, equals(0.0));
      expect(liveSession.formattedProgress, equals('0%'));

      // Position exceeding duration clamps to 100%
      final overSession = sampleSession.copyWith(
        positionInSeconds: 8000,
        durationInSeconds: 7200,
      );
      expect(overSession.playbackFraction, equals(1.0));
      expect(overSession.progressPercentage, equals(100.0));

      // Negative position clamps to 0%
      final negativeSession = sampleSession.copyWith(
        positionInSeconds: -10,
        durationInSeconds: 7200,
      );
      expect(negativeSession.playbackFraction, equals(0.0));
      expect(negativeSession.progressPercentage, equals(0.0));
    });

    test('toJson and fromJson serialize and deserialize with complete fidelity', () {
      final jsonMap = sampleSession.toJson();

      expect(jsonMap['sessionId'], equals('session_rec_001'));
      expect(jsonMap['streamUrl'], equals('https://cdn.streampulse.io/live/ch1/index.m3u8'));
      expect(jsonMap['title'], equals('Avatar: El Sentido del Agua'));
      expect(jsonMap['currentScreen'], equals('player_fullscreen'));
      expect(jsonMap['positionInSeconds'], equals(3665));
      expect(jsonMap['durationInSeconds'], equals(7200));
      expect(jsonMap['isCleanExit'], isFalse);
      expect(jsonMap['channelOrCategory'], equals('VOD Sci-Fi'));
      expect(jsonMap['posterUrl'], equals('https://cdn.streampulse.io/posters/avatar.jpg'));
      expect(jsonMap['audioTrackIndex'], equals(1));
      expect(jsonMap['subtitleTrackIndex'], equals(2));
      expect(jsonMap['playbackRate'], equals(1.0));

      final deserialized = PlaybackRecoverySession.fromJson(jsonMap);

      expect(deserialized.sessionId, equals(sampleSession.sessionId));
      expect(deserialized.streamUrl, equals(sampleSession.streamUrl));
      expect(deserialized.title, equals(sampleSession.title));
      expect(deserialized.currentScreen, equals(sampleSession.currentScreen));
      expect(deserialized.positionInSeconds, equals(sampleSession.positionInSeconds));
      expect(deserialized.durationInSeconds, equals(sampleSession.durationInSeconds));
      expect(deserialized.savedAt, equals(sampleSession.savedAt));
      expect(deserialized.isCleanExit, equals(sampleSession.isCleanExit));
      expect(deserialized.channelOrCategory, equals(sampleSession.channelOrCategory));
      expect(deserialized.posterUrl, equals(sampleSession.posterUrl));
      expect(deserialized.audioTrackIndex, equals(sampleSession.audioTrackIndex));
      expect(deserialized.subtitleTrackIndex, equals(sampleSession.subtitleTrackIndex));
      expect(deserialized.playbackRate, equals(sampleSession.playbackRate));
    });

    test('toJson sanitizes credentials embedded in stream URLs (SEC-01)', () {
      final credentialSession = sampleSession.copyWith(
        streamUrl: 'http://user123:secretPass@iptv.server.com:8080/live/ch1.ts',
      );
      final jsonMap = credentialSession.toJson();
      expect(jsonMap['streamUrl'], equals('http://***:***@iptv.server.com:8080/live/ch1.ts'));
    });

    test('fromJson provides robust type resilience against doubles, string numbers, and missing fields', () {
      final flexibleJson = <String, dynamic>{
        'sessionId': 'session_flex_99',
        'streamUrl': 'https://cdn.streampulse.io/movie.mp4',
        'title': 'Test Title Resilient',
        'currentScreen': 'player',
        'positionInSeconds': 125.7, // Double instead of int
        'durationInSeconds': '3600', // String instead of int
        'savedAt': '2026-11-20T12:00:00.000Z',
        'playbackRate': '1.5', // String double
        // isCleanExit missing -> defaults to false
      };

      final parsed = PlaybackRecoverySession.fromJson(flexibleJson);

      expect(parsed.sessionId, equals('session_flex_99'));
      expect(parsed.positionInSeconds, equals(125));
      expect(parsed.durationInSeconds, equals(3600));
      expect(parsed.isCleanExit, isFalse);
      expect(parsed.playbackRate, equals(1.5));
      expect(parsed.savedAt.year, equals(2026));
    });

    test('equality and hashCode verify structural content equality', () {
      final duplicate = PlaybackRecoverySession.fromJson(sampleSession.toJson());
      final different = sampleSession.copyWith(positionInSeconds: 9999);

      expect(sampleSession, equals(duplicate));
      expect(sampleSession.hashCode, equals(duplicate.hashCode));
      expect(sampleSession, isNot(equals(different)));
    });
  });

  // =========================================================================
  // GRUPO 2: Capa de Datos - StatePersistenceLocalDataSource Tests
  // =========================================================================
  group('Prompt 82 - Group 2: Data Source StatePersistenceLocalDataSource Tests', () {
    late StatePersistenceLocalDataSource dataSource;

    setUp(() {
      dataSource = StatePersistenceLocalDataSource(storageDirectory: tempDir);
    });

    test('saves session to persistent storage in target directory', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'session_save_01',
        streamUrl: 'https://test.com/stream.m3u8',
        title: 'Canal Deportes HD',
        currentScreen: 'live_tv',
        positionInSeconds: 350,
        durationInSeconds: 1000,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      // Act
      await dataSource.saveSession(session);

      // Assert
      final hasSession = await dataSource.hasSavedSession();
      expect(hasSession, isTrue);

      final loaded = await dataSource.getSavedSession();
      expect(loaded, isNotNull);
      expect(loaded!.sessionId, equals('session_save_01'));
      expect(loaded.title, equals('Canal Deportes HD'));
      expect(loaded.positionInSeconds, equals(350));
    });

    test('writes session atomically using .tmp file before renaming to prevent partial corruption', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'session_atomic_01',
        streamUrl: 'https://test.com/atomic.m3u8',
        title: 'Inception Atomic Write',
        currentScreen: 'vod_player',
        positionInSeconds: 1820,
        durationInSeconds: 8800,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      await dataSource.saveSession(session);

      final sessionFile = dataSource.getSessionFile();
      expect(await sessionFile.exists(), isTrue);

      // Verify no orphan .tmp file remains in directory
      final filesInDir = tempDir.listSync();
      final tmpFiles = filesInDir.where((f) => f.path.endsWith('.tmp'));
      expect(tmpFiles, isEmpty);

      // Verify written content is valid json
      final rawContent = await sessionFile.readAsString();
      final decoded = jsonDecode(rawContent) as Map<String, dynamic>;
      expect(decoded['sessionId'], equals('session_atomic_01'));
      expect(decoded['positionInSeconds'], equals(1820));
    });

    test('detects corrupt JSON file, recovers without crashing, and returns null while cleaning up', () async {
      final sessionFile = dataSource.getSessionFile();
      await sessionFile.parent.create(recursive: true);
      // Write corrupted garbage data
      await sessionFile.writeAsString('{ "corrupted": true, [syntax_error... }}}');

      expect(await sessionFile.exists(), isTrue);

      // Act: Reading corrupted state should NOT throw exception
      final recovered = await dataSource.getSavedSession();

      // Assert: Returns null safely
      expect(recovered, isNull);

      // Corrupted file should be sanitized or removed to prevent subsequent crashes
      final existsAfterCleanup = await dataSource.hasSavedSession();
      expect(existsAfterCleanup, isFalse);
    });

    test('clearSession removes the persisted file cleanly', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'session_clear_01',
        streamUrl: 'https://test.com/clear.m3u8',
        title: 'Clear Session Test',
        currentScreen: 'player',
        positionInSeconds: 60,
        durationInSeconds: 300,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      await dataSource.saveSession(session);
      expect(await dataSource.hasSavedSession(), isTrue);

      // Act
      await dataSource.clearSession();

      // Assert
      expect(await dataSource.hasSavedSession(), isFalse);
      expect(await dataSource.getSavedSession(), isNull);
    });

    test('getSavedSession returns null when storage is initially empty', () async {
      final result = await dataSource.getSavedSession();
      expect(result, isNull);

      final hasSession = await dataSource.hasSavedSession();
      expect(hasSession, isFalse);
    });
  });

  // =========================================================================
  // GRUPO 3: Capa de Repositorio - StatePersistenceRepositoryImpl Tests
  // =========================================================================
  group('Prompt 82 - Group 3: Repository StatePersistenceRepositoryImpl Tests', () {
    late StatePersistenceLocalDataSource localDataSource;
    late StatePersistenceRepository repository;

    setUp(() {
      localDataSource = StatePersistenceLocalDataSource(storageDirectory: tempDir);
      repository = StatePersistenceRepositoryImpl(localDataSource: localDataSource);
    });

    test('saves snapshot and retrieves unfinished session when isCleanExit is false', () async {
      final crashSession = PlaybackRecoverySession(
        sessionId: 'session_crash_01',
        streamUrl: 'https://test.com/crash.m3u8',
        title: 'Matrix Reloaded',
        currentScreen: 'player_screen',
        positionInSeconds: 2450,
        durationInSeconds: 7800,
        savedAt: DateTime.now(),
        isCleanExit: false, // Unexpected closure / crash
      );

      // Act
      await repository.saveSnapshot(crashSession);

      // Assert
      final unfinished = await repository.getLastUnfinishedSession();
      expect(unfinished, isNotNull);
      expect(unfinished!.sessionId, equals('session_crash_01'));
      expect(unfinished.positionInSeconds, equals(2450));
      expect(unfinished.isCleanExit, isFalse);

      final hasUnfinished = await repository.hasUnfinishedSession();
      expect(hasUnfinished, isTrue);
    });

    test('getLastUnfinishedSession returns null when isCleanExit is true (normal user exit)', () async {
      final cleanSession = PlaybackRecoverySession(
        sessionId: 'session_clean_01',
        streamUrl: 'https://test.com/clean.m3u8',
        title: 'Matrix Revolutions',
        currentScreen: 'player_screen',
        positionInSeconds: 5000,
        durationInSeconds: 7800,
        savedAt: DateTime.now(),
        isCleanExit: true, // Normal exit
      );

      // Act
      await repository.saveSnapshot(cleanSession);

      // Assert
      final unfinished = await repository.getLastUnfinishedSession();
      expect(unfinished, isNull);

      final hasUnfinished = await repository.hasUnfinishedSession();
      expect(hasUnfinished, isFalse);
    });

    test('markSessionCompleted updates persisted session with isCleanExit true', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'session_complete_01',
        streamUrl: 'https://test.com/comp.m3u8',
        title: 'Interstellar Odyssey',
        currentScreen: 'player_screen',
        positionInSeconds: 4200,
        durationInSeconds: 9000,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      await repository.saveSnapshot(session);
      expect(await repository.hasUnfinishedSession(), isTrue);

      // Act: User finishes or cleanly pauses and exits
      await repository.markSessionCompleted();

      // Assert: No longer reported as unfinished session
      final unfinished = await repository.getLastUnfinishedSession();
      expect(unfinished, isNull);
      expect(await repository.hasUnfinishedSession(), isFalse);

      // Underlying data source still stores session with isCleanExit == true
      final rawSession = await localDataSource.getSavedSession();
      expect(rawSession, isNotNull);
      expect(rawSession!.isCleanExit, isTrue);
    });

    test('clearSession deletes the session permanently from repository', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'session_del_01',
        streamUrl: 'https://test.com/del.m3u8',
        title: 'Delete Target',
        currentScreen: 'player',
        positionInSeconds: 100,
        durationInSeconds: 500,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      await repository.saveSnapshot(session);
      expect(await repository.hasUnfinishedSession(), isTrue);

      // Act
      await repository.clearSession();

      // Assert
      expect(await repository.hasUnfinishedSession(), isFalse);
      expect(await repository.getLastUnfinishedSession(), isNull);
      expect(await localDataSource.hasSavedSession(), isFalse);
    });
  });

  // =========================================================================
  // GRUPO 4: Coordinador de Ciclo de Vida - AppLifecyclePersistenceCoordinator
  // =========================================================================
  group('Prompt 82 - Group 4: Coordinator AppLifecyclePersistenceCoordinator Tests', () {
    late StatePersistenceLocalDataSource localDataSource;
    late StatePersistenceRepository repository;
    late AppLifecyclePersistenceCoordinator coordinator;

    setUp(() {
      localDataSource = StatePersistenceLocalDataSource(storageDirectory: tempDir);
      repository = StatePersistenceRepositoryImpl(localDataSource: localDataSource);
      coordinator = AppLifecyclePersistenceCoordinator(
        repository: repository,
        interval: const Duration(seconds: 2),
      );
    });

    tearDown(() {
      coordinator.stopTracking();
    });

    test('starts tracking, registers active session, and enables tracking flag', () {
      final initialSession = PlaybackRecoverySession(
        sessionId: 'coord_session_01',
        streamUrl: 'https://cdn.streampulse.io/live.m3u8',
        title: 'Champions League Final',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 1200,
        durationInSeconds: 5400,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      // Act
      coordinator.startTracking(initialSession);

      // Assert
      expect(coordinator.isTracking, isTrue);
      expect(coordinator.currentSession, isNotNull);
      expect(coordinator.currentSession!.sessionId, equals('coord_session_01'));
      expect(coordinator.currentSession!.positionInSeconds, equals(1200));
    });

    test('updates position and screen dynamically during playback', () async {
      final initialSession = PlaybackRecoverySession(
        sessionId: 'coord_session_02',
        streamUrl: 'https://cdn.streampulse.io/movie.m3u8',
        title: 'Blade Runner 2049',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 300,
        durationInSeconds: 9600,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      coordinator.startTracking(initialSession);

      // Act: video advances
      coordinator.updatePosition(345);
      expect(coordinator.currentSession!.positionInSeconds, equals(345));

      coordinator.updateScreen('pip_mode');
      expect(coordinator.currentSession!.currentScreen, equals('pip_mode'));

      // Flush to disk
      await coordinator.flushSnapshot();

      // Assert persisted
      final persisted = await repository.getLastUnfinishedSession();
      expect(persisted, isNotNull);
      expect(persisted!.positionInSeconds, equals(345));
      expect(persisted.currentScreen, equals('pip_mode'));
    });

    test('markCleanExit stops tracking and marks exit clean in repository', () async {
      final initialSession = PlaybackRecoverySession(
        sessionId: 'coord_session_03',
        streamUrl: 'https://cdn.streampulse.io/live2.m3u8',
        title: 'Formula 1 Grand Prix',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 4500,
        durationInSeconds: 7200,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      coordinator.startTracking(initialSession);
      expect(coordinator.isTracking, isTrue);

      // Act: User stops player cleanly
      await coordinator.markCleanExit();

      // Assert
      expect(coordinator.isTracking, isFalse);
      expect(await repository.getLastUnfinishedSession(), isNull);
    });

    test('flushes state immediately on AppLifecycleState.paused or detached', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'coord_session_04',
        streamUrl: 'https://cdn.streampulse.io/stream4.m3u8',
        title: 'Dune: Part Two',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 6120,
        durationInSeconds: 10000,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      coordinator.startTracking(session);
      coordinator.updatePosition(6200);

      // Act: Simulate system minimizing app (pause)
      coordinator.didChangeAppLifecycleState(AppLifecycleState.paused);
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Assert: Snapshot is saved without waiting for periodic timer tick
      final persisted = await repository.getLastUnfinishedSession();
      expect(persisted, isNotNull);
      expect(persisted!.positionInSeconds, equals(6200));
    });

    test('stopTracking cancels tracking without marking clean exit (simulating unexpected kill)', () async {
      final session = PlaybackRecoverySession(
        sessionId: 'coord_session_05',
        streamUrl: 'https://cdn.streampulse.io/stream5.m3u8',
        title: 'Oppenheimer',
        currentScreen: 'player',
        positionInSeconds: 4800,
        durationInSeconds: 10800,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );

      coordinator.startTracking(session);
      await coordinator.flushSnapshot();

      // Act: App terminates abruptly without clean exit
      coordinator.stopTracking();

      // Assert: Session remains marked as unfinished (recovery candidate on next launch)
      final candidate = await repository.getLastUnfinishedSession();
      expect(candidate, isNotNull);
      expect(candidate!.title, equals('Oppenheimer'));
      expect(candidate.isCleanExit, isFalse);
    });
  });

  // =========================================================================
  // GRUPO 5: Capa de Estado (Riverpod) - RecoverySessionNotifier Tests
  // =========================================================================
  group('Prompt 82 - Group 5: Riverpod State Management RecoverySessionNotifier Tests', () {
    late StatePersistenceLocalDataSource localDataSource;
    late StatePersistenceRepository repository;

    setUp(() {
      localDataSource = StatePersistenceLocalDataSource(storageDirectory: tempDir);
      repository = StatePersistenceRepositoryImpl(localDataSource: localDataSource);
    });

    test('loads unfinished session into state on startup when previous run crashed', () async {
      // Arrange: Persist unfinished session
      final crashSession = PlaybackRecoverySession(
        sessionId: 'riverpod_session_01',
        streamUrl: 'https://cdn.streampulse.io/vod/movie1.m3u8',
        title: 'Mad Max: Fury Road',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 1540,
        durationInSeconds: 7200,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );
      await repository.saveSnapshot(crashSession);

      final container = ProviderContainer(
        overrides: [
          statePersistenceRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      // Act: Initialize notifier
      final notifier = container.read(recoverySessionNotifierProvider.notifier);
      await notifier.loadUnfinishedSession();

      // Assert
      final state = container.read(recoverySessionNotifierProvider);
      expect(state.hasRecoverySession, isTrue);
      expect(state.session, isNotNull);
      expect(state.session!.title, equals('Mad Max: Fury Road'));
      expect(state.session!.positionInSeconds, equals(1540));
      expect(state.isDismissed, isFalse);
    });

    test('does not load session into state when previous run was a clean exit', () async {
      // Arrange: Persist session with isCleanExit == true
      final cleanSession = PlaybackRecoverySession(
        sessionId: 'riverpod_clean_01',
        streamUrl: 'https://cdn.streampulse.io/vod/clean.m3u8',
        title: 'Clean Movie Exit',
        currentScreen: 'player',
        positionInSeconds: 3000,
        durationInSeconds: 6000,
        savedAt: DateTime.now(),
        isCleanExit: true,
      );
      await repository.saveSnapshot(cleanSession);

      final container = ProviderContainer(
        overrides: [
          statePersistenceRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(recoverySessionNotifierProvider.notifier);
      await notifier.loadUnfinishedSession();

      final state = container.read(recoverySessionNotifierProvider);
      expect(state.hasRecoverySession, isFalse);
      expect(state.session, isNull);
    });

    test('dismissRecovery clears state and permanently deletes the stored session', () async {
      final crashSession = PlaybackRecoverySession(
        sessionId: 'riverpod_dismiss_01',
        streamUrl: 'https://cdn.streampulse.io/vod/movie2.m3u8',
        title: 'Gladiator II',
        currentScreen: 'player',
        positionInSeconds: 2100,
        durationInSeconds: 8400,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );
      await repository.saveSnapshot(crashSession);

      final container = ProviderContainer(
        overrides: [
          statePersistenceRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(recoverySessionNotifierProvider.notifier);
      await notifier.loadUnfinishedSession();
      expect(container.read(recoverySessionNotifierProvider).hasRecoverySession, isTrue);

      // Act: User dismisses banner
      await notifier.dismissRecovery();

      // Assert
      final stateAfter = container.read(recoverySessionNotifierProvider);
      expect(stateAfter.hasRecoverySession, isFalse);
      expect(stateAfter.isDismissed, isTrue);
      expect(await repository.getLastUnfinishedSession(), isNull);
    });

    test('consumeRecovery returns session to resume and clears state immediately', () async {
      final crashSession = PlaybackRecoverySession(
        sessionId: 'riverpod_consume_01',
        streamUrl: 'https://cdn.streampulse.io/vod/movie3.m3u8',
        title: 'Top Gun: Maverick',
        currentScreen: 'player_fullscreen',
        positionInSeconds: 4321,
        durationInSeconds: 7800,
        savedAt: DateTime.now(),
        isCleanExit: false,
      );
      await repository.saveSnapshot(crashSession);

      final container = ProviderContainer(
        overrides: [
          statePersistenceRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(recoverySessionNotifierProvider.notifier);
      await notifier.loadUnfinishedSession();

      // Act: User accepts resuming playback
      final resumedSession = await notifier.consumeRecovery();

      // Assert: Returns target session with exact second
      expect(resumedSession, isNotNull);
      expect(resumedSession!.title, equals('Top Gun: Maverick'));
      expect(resumedSession.positionInSeconds, equals(4321));

      // State is consumed and cleared
      final stateAfter = container.read(recoverySessionNotifierProvider);
      expect(stateAfter.hasRecoverySession, isFalse);
      expect(await repository.hasUnfinishedSession(), isFalse);
    });
  });

  // =========================================================================
  // GRUPO 6: Capa de Presentación - PlaybackResumeFloatingBanner UI Tests
  // =========================================================================
  group('Prompt 82 - Group 6: Presentation PlaybackResumeFloatingBanner UI Tests', () {
    final sampleRecovery = PlaybackRecoverySession(
      sessionId: 'banner_session_01',
      streamUrl: 'https://cdn.streampulse.io/movie.mp4',
      title: 'Interstellar IMAX',
      currentScreen: 'player_fullscreen',
      positionInSeconds: 3665, // 01:01:05
      durationInSeconds: 10140, // 02:49:00
      savedAt: DateTime.now(),
      isCleanExit: false,
      channelOrCategory: 'Sci-Fi VOD',
    );

    testWidgets('renders floating banner with title, second exacto / timestamp badge, and neon styling', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Stack(
              children: [
                PlaybackResumeFloatingBanner(
                  session: sampleRecovery,
                  onResume: () {},
                  onDismiss: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert title is displayed
      expect(find.text('Interstellar IMAX'), findsOneWidget);

      // Assert timestamp badge / second exacto is displayed
      expect(find.textContaining('01:01:05'), findsOneWidget);

      // Assert action buttons exist
      expect(find.text('Retomar'), findsOneWidget);
      expect(find.text('Descartar'), findsOneWidget);

      // Assert neon styling / icon elements exist
      expect(find.byIcon(Icons.play_arrow_rounded), findsWidgets);
      expect(find.byType(PlaybackResumeFloatingBanner), findsOneWidget);
    });

    testWidgets('tap "Retomar" triggers resume callback with exact playback point', (tester) async {
      bool resumeClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: PlaybackResumeFloatingBanner(
              session: sampleRecovery,
              onResume: () {
                resumeClicked = true;
              },
              onDismiss: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act: Tap "Retomar" button
      final resumeBtn = find.text('Retomar');
      expect(resumeBtn, findsOneWidget);
      await tester.tap(resumeBtn);
      await tester.pump();

      // Assert
      expect(resumeClicked, isTrue);
    });

    testWidgets('tap "Descartar" triggers dismiss callback', (tester) async {
      bool dismissClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: PlaybackResumeFloatingBanner(
              session: sampleRecovery,
              onResume: () {},
              onDismiss: () {
                dismissClicked = true;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act: Tap "Descartar"
      final dismissBtn = find.text('Descartar');
      expect(dismissBtn, findsOneWidget);
      await tester.tap(dismissBtn);
      await tester.pump();

      // Assert
      expect(dismissClicked, isTrue);
    });
  });

  // =========================================================================
  // GRUPO 7: Responsive Multi-Viewport Tests (Zero RenderFlex Overflows)
  // =========================================================================
  group('Prompt 82 - Group 7: Multi-Viewport Responsive Tests', () {
    final session = PlaybackRecoverySession(
      sessionId: 'viewport_session_01',
      streamUrl: 'https://cdn.streampulse.io/responsive.mp4',
      title: 'Cyberpunk 2077: Edgerunners Episodio 1 - Extendido Especial',
      currentScreen: 'player_fullscreen',
      positionInSeconds: 1420, // 23:40
      durationInSeconds: 1800,
      savedAt: DateTime.now(),
      isCleanExit: false,
      channelOrCategory: 'Anime HD Plus',
    );

    final viewports = <String, Size>{
      'Small Mobile (320 x 568)': const Size(320, 568),
      'Standard Mobile (360 x 780)': const Size(360, 780),
      'Tablet (1024 x 768)': const Size(1024, 768),
      'Smart TV (1920 x 1080)': const Size(1920, 1080),
    };

    for (final entry in viewports.entries) {
      final name = entry.key;
      final size = entry.value;

      testWidgets('renders cleanly without overflow on $name', (tester) async {
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.binding.setSurfaceSize(size);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SizedBox(
                width: size.width,
                height: size.height,
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: PlaybackResumeFloatingBanner(
                        session: session,
                        onResume: () {},
                        onDismiss: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Assert: No overflow exceptions
        expect(tester.takeException(), isNull);
        expect(find.byType(PlaybackResumeFloatingBanner), findsOneWidget);
        expect(find.textContaining('Cyberpunk'), findsOneWidget);
        expect(find.text('Retomar'), findsOneWidget);
      });
    }
  });
}
