import '../entities/playback_recovery_session.dart';

abstract class StatePersistenceRepository {
  Future<void> saveSnapshot(PlaybackRecoverySession session);
  Future<PlaybackRecoverySession?> getLastUnfinishedSession();
  Future<bool> hasUnfinishedSession();
  Future<void> markSessionCompleted();
  Future<void> clearSession();
}
