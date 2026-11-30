import '../entities/media_track_preference.dart';

/// Contrato abstracto para la persistencia de pistas de audio y subtítulos por medio/canal.
abstract class MediaTrackPreferenceRepository {
  /// Obtiene la preferencia guardada para una clave de medio (canal, serie o película).
  Future<MediaTrackPreference?> getPreference(String mediaKey);

  /// Guarda o actualiza la pista de audio y subtítulos seleccionada por el usuario.
  Future<void> savePreference({
    required String mediaKey,
    String? audioLanguage,
    String? audioTitle,
    String? subtitleLanguage,
    String? subtitleTitle,
    bool isSubtitleEnabled = true,
  });

  /// Elimina las preferencias guardadas para la clave indicada.
  Future<void> deletePreference(String mediaKey);
}
