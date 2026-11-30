/// Contrato para la persistencia local de recordatorios de estrenos de cine.
abstract class CinemaReminderRepository {
  Future<Set<String>> getActiveReminderIds();
  Future<void> saveReminder(String movieId);
  Future<void> removeReminder(String movieId);
}
