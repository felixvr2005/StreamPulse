import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/data/models/media_track_preference_model.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_track_preference.dart';
import 'package:iptv_stream_app/features/player/domain/repositories/media_track_preference_repository.dart';

class InMemoryMediaTrackPreferenceRepository implements MediaTrackPreferenceRepository {
  final Map<String, MediaTrackPreference> _storage = {};

  @override
  Future<MediaTrackPreference?> getPreference(String mediaKey) async {
    return _storage[mediaKey];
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
    final entity = MediaTrackPreference(
      mediaKey: mediaKey,
      selectedAudioLanguage: audioLanguage,
      selectedAudioTitle: audioTitle,
      selectedSubtitleLanguage: subtitleLanguage,
      selectedSubtitleTitle: subtitleTitle,
      isSubtitleEnabled: isSubtitleEnabled,
      updatedAt: DateTime.now(),
    );
    _storage[mediaKey] = entity;
  }

  @override
  Future<void> deletePreference(String mediaKey) async {
    _storage.remove(mediaKey);
  }
}

void main() {
  group('MediaTrackPreferenceModel & Repository Tests', () {
    test('MediaTrackPreferenceModel converts to and from domain entity', () {
      final model = MediaTrackPreferenceModel()
        ..mediaKey = 'channel_movistar_la_liga'
        ..selectedAudioLanguage = 'es'
        ..selectedAudioTitle = 'Audio 1 - Español (Cadena SER)'
        ..selectedSubtitleLanguage = 'es'
        ..selectedSubtitleTitle = 'Español'
        ..isSubtitleEnabled = true
        ..updatedAt = DateTime(2026, 11, 22);

      final domain = model.toDomain();
      expect(domain.mediaKey, equals('channel_movistar_la_liga'));
      expect(domain.selectedAudioLanguage, equals('es'));
      expect(domain.selectedAudioTitle, contains('Cadena SER'));
      expect(domain.selectedSubtitleLanguage, equals('es'));
      expect(domain.isSubtitleEnabled, isTrue);

      final reconverted = MediaTrackPreferenceModel.fromDomain(domain);
      expect(reconverted.mediaKey, equals(model.mediaKey));
      expect(reconverted.selectedAudioLanguage, equals(model.selectedAudioLanguage));
    });

    test('Repository saves, retrieves and updates track preferences per media', () async {
      final repository = InMemoryMediaTrackPreferenceRepository();

      // Verify null on first query
      final initial = await repository.getPreference('movie_avatar_2');
      expect(initial, isNull);

      // Save preference for movie
      await repository.savePreference(
        mediaKey: 'movie_avatar_2',
        audioLanguage: 'en',
        audioTitle: 'English Dolby Atmos',
        subtitleLanguage: 'es',
        subtitleTitle: 'Español (Forzado)',
        isSubtitleEnabled: true,
      );

      final loaded = await repository.getPreference('movie_avatar_2');
      expect(loaded, isNotNull);
      expect(loaded!.mediaKey, equals('movie_avatar_2'));
      expect(loaded.selectedAudioLanguage, equals('en'));
      expect(loaded.selectedSubtitleLanguage, equals('es'));

      // Update preference
      await repository.savePreference(
        mediaKey: 'movie_avatar_2',
        audioLanguage: 'es',
        audioTitle: 'Español Latino',
        subtitleLanguage: null,
        subtitleTitle: null,
        isSubtitleEnabled: false,
      );

      final updated = await repository.getPreference('movie_avatar_2');
      expect(updated!.selectedAudioLanguage, equals('es'));
      expect(updated.isSubtitleEnabled, isFalse);

      // Delete preference
      await repository.deletePreference('movie_avatar_2');
      final deleted = await repository.getPreference('movie_avatar_2');
      expect(deleted, isNull);
    });
  });
}
