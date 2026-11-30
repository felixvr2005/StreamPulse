import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_track_preference.dart';
import 'package:iptv_stream_app/features/player/domain/repositories/media_track_preference_repository.dart';

class MockMediaTrackPreferenceRepository implements MediaTrackPreferenceRepository {
  final Map<String, MediaTrackPreference> store = {};
  int saveCount = 0;

  @override
  Future<MediaTrackPreference?> getPreference(String mediaKey) async {
    return store[mediaKey];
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
    saveCount++;
    final entity = MediaTrackPreference(
      mediaKey: mediaKey,
      selectedAudioLanguage: audioLanguage,
      selectedAudioTitle: audioTitle,
      selectedSubtitleLanguage: subtitleLanguage,
      selectedSubtitleTitle: subtitleTitle,
      isSubtitleEnabled: isSubtitleEnabled,
      updatedAt: DateTime.now(),
    );
    store[mediaKey] = entity;
  }

  @override
  Future<void> deletePreference(String mediaKey) async {
    store.remove(mediaKey);
  }
}

void main() {
  group('VideoPlayerNotifier Track Persistence Integration Tests', () {
    test('MockMediaTrackPreferenceRepository persists and restores track choices', () async {
      final repo = MockMediaTrackPreferenceRepository();
      const mediaKey = 'channel_hbo_hd';

      // 1. Initial lookup is empty
      final initial = await repo.getPreference(mediaKey);
      expect(initial, isNull);

      // 2. User selects Audio track (English) and Subtitle (Spanish)
      await repo.savePreference(
        mediaKey: mediaKey,
        audioLanguage: 'en',
        audioTitle: 'English 5.1',
        subtitleLanguage: 'es',
        subtitleTitle: 'Español',
        isSubtitleEnabled: true,
      );

      expect(repo.saveCount, equals(1));

      // 3. Channel reloaded: preference is restored
      final restored = await repo.getPreference(mediaKey);
      expect(restored, isNotNull);
      expect(restored!.selectedAudioLanguage, equals('en'));
      expect(restored.selectedSubtitleLanguage, equals('es'));
      expect(restored.isSubtitleEnabled, isTrue);

      // 4. User disables subtitles
      await repo.savePreference(
        mediaKey: mediaKey,
        audioLanguage: 'en',
        audioTitle: 'English 5.1',
        subtitleLanguage: null,
        subtitleTitle: null,
        isSubtitleEnabled: false,
      );

      final restoredDisabled = await repo.getPreference(mediaKey);
      expect(restoredDisabled!.isSubtitleEnabled, isFalse);
    });
  });
}
