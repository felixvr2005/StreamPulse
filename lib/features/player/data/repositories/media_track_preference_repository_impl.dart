import 'package:isar/isar.dart';

import '../../domain/entities/media_track_preference.dart';
import '../../domain/repositories/media_track_preference_repository.dart';
import '../models/media_track_preference_model.dart';

/// Implementación concreta respaldada por Isar para almacenar preferencias de pistas multimedia.
class MediaTrackPreferenceRepositoryImpl implements MediaTrackPreferenceRepository {
  final Isar isar;

  const MediaTrackPreferenceRepositoryImpl(this.isar);

  @override
  Future<MediaTrackPreference?> getPreference(String mediaKey) async {
    final model = await isar.mediaTrackPreferenceModels
        .where()
        .mediaKeyEqualTo(mediaKey)
        .findFirst();
    return model?.toDomain();
  }

  @override
  Future<void> savePreference({
    required String mediaKey,
    String? audioLanguage,
    String? audioTitle,
    String? subtitleLanguage,
    String? subtitleTitle,
    bool isSubtitleEnabled = true,
  }) async {
    await isar.writeTxn(() async {
      final existing = await isar.mediaTrackPreferenceModels
          .where()
          .mediaKeyEqualTo(mediaKey)
          .findFirst();

      final model = existing ?? (MediaTrackPreferenceModel()..mediaKey = mediaKey);
      model
        ..selectedAudioLanguage = audioLanguage
        ..selectedAudioTitle = audioTitle
        ..selectedSubtitleLanguage = subtitleLanguage
        ..selectedSubtitleTitle = subtitleTitle
        ..isSubtitleEnabled = isSubtitleEnabled
        ..updatedAt = DateTime.now();

      await isar.mediaTrackPreferenceModels.put(model);
    });
  }

  @override
  Future<void> deletePreference(String mediaKey) async {
    await isar.writeTxn(() async {
      await isar.mediaTrackPreferenceModels
          .where()
          .mediaKeyEqualTo(mediaKey)
          .deleteAll();
    });
  }
}
