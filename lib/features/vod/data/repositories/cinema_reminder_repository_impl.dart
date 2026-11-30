import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/architecture/swr/swr_cache_manager.dart';
import '../../domain/repositories/cinema_reminder_repository.dart';

/// Implementación local de recordatorios de cine respaldada por Isar / SwrCacheManager.
class CinemaReminderRepositoryImpl implements CinemaReminderRepository {
  final SwrCacheManager cacheManager;
  static const String _remindersKey = 'cinema_active_reminders_set';

  CinemaReminderRepositoryImpl({required this.cacheManager});

  @override
  Future<Set<String>> getActiveReminderIds() async {
    final list = await cacheManager.load<List<String>>(
      key: _remindersKey,
      fromJson: (json) => (json as List<dynamic>).cast<String>(),
      allowStale: true,
    );
    return list != null ? list.toSet() : <String>{};
  }

  @override
  Future<void> saveReminder(String movieId) async {
    final current = await getActiveReminderIds();
    current.add(movieId);
    await cacheManager.save<List<String>>(
      key: _remindersKey,
      data: current.toList(),
      toJson: (data) => data,
    );
  }

  @override
  Future<void> removeReminder(String movieId) async {
    final current = await getActiveReminderIds();
    current.remove(movieId);
    await cacheManager.save<List<String>>(
      key: _remindersKey,
      data: current.toList(),
      toJson: (data) => data,
    );
  }
}

final cinemaReminderRepositoryProvider = Provider<CinemaReminderRepository>((ref) {
  final cacheManager = ref.watch(swrCacheManagerProvider);
  return CinemaReminderRepositoryImpl(cacheManager: cacheManager);
});
