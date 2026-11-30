import 'package:isar/isar.dart';

import '../../domain/entities/media_track_preference.dart';

part 'media_track_preference_model.g.dart';

/// Modelo Isar para persistir preferencias de pistas de audio y subtítulos por canal, serie o película.
@collection
class MediaTrackPreferenceModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String mediaKey;

  String? selectedAudioLanguage;
  String? selectedAudioTitle;
  String? selectedSubtitleLanguage;
  String? selectedSubtitleTitle;
  bool isSubtitleEnabled = true;

  late DateTime updatedAt;

  MediaTrackPreference toDomain() {
    return MediaTrackPreference(
      mediaKey: mediaKey,
      selectedAudioLanguage: selectedAudioLanguage,
      selectedAudioTitle: selectedAudioTitle,
      selectedSubtitleLanguage: selectedSubtitleLanguage,
      selectedSubtitleTitle: selectedSubtitleTitle,
      isSubtitleEnabled: isSubtitleEnabled,
      updatedAt: updatedAt,
    );
  }

  static MediaTrackPreferenceModel fromDomain(MediaTrackPreference entity) {
    return MediaTrackPreferenceModel()
      ..mediaKey = entity.mediaKey
      ..selectedAudioLanguage = entity.selectedAudioLanguage
      ..selectedAudioTitle = entity.selectedAudioTitle
      ..selectedSubtitleLanguage = entity.selectedSubtitleLanguage
      ..selectedSubtitleTitle = entity.selectedSubtitleTitle
      ..isSubtitleEnabled = entity.isSubtitleEnabled
      ..updatedAt = entity.updatedAt;
  }
}
