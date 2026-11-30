import '../../domain/entities/playback_recovery_session.dart';
import '../../domain/repositories/state_persistence_repository.dart';
import '../datasources/state_persistence_local_datasource.dart';

class StatePersistenceRepositoryImpl implements StatePersistenceRepository {
  final StatePersistenceLocalDataSource localDataSource;

  StatePersistenceRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<void> saveSnapshot(PlaybackRecoverySession session) async {
    await localDataSource.saveSession(session);
  }

  @override
  Future<PlaybackRecoverySession?> getLastUnfinishedSession() async {
    final session = await localDataSource.getSavedSession();
    if (session == null || session.isCleanExit || session.positionInSeconds <= 5) {
      return null;
    }
    return session;
  }

  @override
  Future<bool> hasUnfinishedSession() async {
    final unfinished = await getLastUnfinishedSession();
    return unfinished != null;
  }

  @override
  Future<void> markSessionCompleted() async {
    final session = await localDataSource.getSavedSession();
    if (session != null) {
      final updated = session.copyWith(
        isCleanExit: true,
        savedAt: DateTime.now(),
      );
      await localDataSource.saveSession(updated);
    }
  }

  @override
  Future<void> clearSession() async {
    await localDataSource.clearSession();
  }
}
