import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/storage/isar_service.dart';
import '../../data/datasources/state_persistence_local_datasource.dart';
import '../../data/repositories/state_persistence_repository_impl.dart';
import '../../domain/entities/playback_recovery_session.dart';
import '../../domain/repositories/state_persistence_repository.dart';
import '../../domain/services/app_lifecycle_persistence_coordinator.dart';

class RecoverySessionState {
  final PlaybackRecoverySession? session;
  final bool isDismissed;
  final bool isLoading;

  const RecoverySessionState({
    this.session,
    this.isDismissed = false,
    this.isLoading = false,
  });

  bool get hasRecoverySession =>
      session != null && !isDismissed && (session!.positionInSeconds > 5);

  RecoverySessionState copyWith({
    PlaybackRecoverySession? session,
    bool clearSession = false,
    bool? isDismissed,
    bool? isLoading,
  }) {
    return RecoverySessionState(
      session: clearSession ? null : (session ?? this.session),
      isDismissed: isDismissed ?? this.isDismissed,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecoverySessionState &&
          runtimeType == other.runtimeType &&
          session == other.session &&
          isDismissed == other.isDismissed &&
          isLoading == other.isLoading;

  @override
  int get hashCode => Object.hash(session, isDismissed, isLoading);
}

class RecoverySessionNotifier extends Notifier<RecoverySessionState> {
  StatePersistenceRepository get _repository =>
      ref.read(statePersistenceRepositoryProvider);

  @override
  RecoverySessionState build() {
    return const RecoverySessionState();
  }

  Future<void> loadUnfinishedSession() async {
    state = state.copyWith(isLoading: true);
    try {
      final session = await _repository.getLastUnfinishedSession();
      state = state.copyWith(
        session: session,
        clearSession: session == null,
        isDismissed: false,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        clearSession: true,
        isDismissed: false,
        isLoading: false,
      );
    }
  }

  Future<void> dismissRecovery() async {
    state = state.copyWith(
      clearSession: true,
      isDismissed: true,
      isLoading: false,
    );
    try {
      await _repository.clearSession();
    } catch (_) {}
  }

  Future<PlaybackRecoverySession?> consumeRecovery() async {
    final sessionToResume = state.session;
    state = state.copyWith(
      clearSession: true,
      isDismissed: false,
      isLoading: false,
    );
    try {
      await _repository.clearSession();
    } catch (_) {}
    return sessionToResume;
  }
}

final statePersistenceLocalDataSourceProvider =
    Provider<StatePersistenceLocalDataSource>((ref) {
  return StatePersistenceLocalDataSource();
});

final statePersistenceRepositoryProvider =
    Provider<StatePersistenceRepository>((ref) {
  final dataSource = ref.watch(statePersistenceLocalDataSourceProvider);
  return StatePersistenceRepositoryImpl(localDataSource: dataSource);
});

final appLifecyclePersistenceCoordinatorProvider =
    Provider<AppLifecyclePersistenceCoordinator>((ref) {
  final repository = ref.watch(statePersistenceRepositoryProvider);
  Isar? isar;
  try {
    isar = ref.watch(isarProvider);
  } catch (_) {
    isar = null;
  }
  final coordinator = AppLifecyclePersistenceCoordinator(
    repository: repository,
    isar: isar,
    interval: const Duration(seconds: 10),
  );
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

final recoverySessionNotifierProvider =
    NotifierProvider<RecoverySessionNotifier, RecoverySessionState>(
  RecoverySessionNotifier.new,
);
