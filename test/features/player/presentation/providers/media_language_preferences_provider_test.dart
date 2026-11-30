import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/data/datasources/media_language_preferences_local_datasource.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/media_language_preferences_provider.dart';

class FakeMediaLanguagePreferencesLocalDataSource extends MediaLanguagePreferencesLocalDataSource {
  MediaLanguagePreferences? storedPreferences;
  int loadCallCount = 0;
  int saveCallCount = 0;
  bool shouldThrowOnLoad = false;
  bool shouldThrowOnSave = false;
  Duration simulatedLoadDelay = Duration.zero;

  FakeMediaLanguagePreferencesLocalDataSource({this.storedPreferences});

  @override
  Future<MediaLanguagePreferences> loadPreferences() async {
    loadCallCount++;
    if (simulatedLoadDelay > Duration.zero) {
      await Future<void>.delayed(simulatedLoadDelay);
    }
    if (shouldThrowOnLoad) {
      throw const FileSystemException('Simulated disk read error');
    }
    return storedPreferences ?? const MediaLanguagePreferences();
  }

  @override
  Future<void> savePreferences(MediaLanguagePreferences preferences) async {
    saveCallCount++;
    if (shouldThrowOnSave) {
      throw const FileSystemException('Simulated disk write error');
    }
    storedPreferences = preferences;
  }

  @override
  Future<void> clearPreferences() async {
    storedPreferences = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeMediaLanguagePreferencesLocalDataSource fakeDataSource;
  late ProviderContainer container;

  setUp(() {
    fakeDataSource = FakeMediaLanguagePreferencesLocalDataSource();
    container = ProviderContainer(
      overrides: [
        mediaLanguagePreferencesLocalDataSourceProvider.overrideWithValue(fakeDataSource),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('MediaLanguagePreferencesNotifier Provider Tests', () {
    test('initializes with preferences loaded from local data source', () async {
      // Arrange: Pre-populate fake data source with custom preferences
      const savedPreferences = MediaLanguagePreferences(
        preferredAudioLanguages: ['ja', 'en'],
        preferredSubtitleLanguages: ['es', 'en'],
        subtitlePolicy: SubtitleActivationPolicy.always,
        preferHearingImpaired: true,
        preferForcedSubtitles: false,
      );
      fakeDataSource.storedPreferences = savedPreferences;

      // Act
      container.read(mediaLanguagePreferencesProvider.notifier);
      // Wait for async load to finish
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(fakeDataSource.loadCallCount, greaterThanOrEqualTo(1));
      expect(state, equals(savedPreferences));
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.always));
      expect(state.preferHearingImpaired, isTrue);
    });

    test('falls back to default preferences if local data source throws an error', () async {
      // Arrange
      fakeDataSource.shouldThrowOnLoad = true;

      // Act
      container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert: Graceful fallback without throwing uncaught exceptions
      expect(state, equals(const MediaLanguagePreferences()));
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.whenAudioMismatch));
    });

    test('setSubtitlePolicy updates state and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final initialSaveCount = fakeDataSource.saveCallCount;

      // Act
      notifier.setSubtitlePolicy(SubtitleActivationPolicy.always);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.always));
      expect(fakeDataSource.saveCallCount, greaterThan(initialSaveCount));
      expect(fakeDataSource.storedPreferences?.subtitlePolicy, equals(SubtitleActivationPolicy.always));
    });

    test('toggleHearingImpaired updates state and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Act: Explicit true
      notifier.toggleHearingImpaired(true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      var state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.preferHearingImpaired, isTrue);
      expect(fakeDataSource.storedPreferences?.preferHearingImpaired, isTrue);

      // Act: Toggle without argument
      notifier.toggleHearingImpaired();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.preferHearingImpaired, isFalse);
      expect(fakeDataSource.storedPreferences?.preferHearingImpaired, isFalse);
    });

    test('toggleForcedSubtitles updates state and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Act: toggle to false
      notifier.toggleForcedSubtitles(false);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.preferForcedSubtitles, isFalse);
      expect(fakeDataSource.storedPreferences?.preferForcedSubtitles, isFalse);
    });

    test('setPreferredAudioLanguages updates state and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      const targetLanguages = ['ja', 'jpn', 'en', 'es'];

      // Act
      notifier.setPreferredAudioLanguages(targetLanguages);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.preferredAudioLanguages, equals(targetLanguages));
      expect(fakeDataSource.storedPreferences?.preferredAudioLanguages, equals(targetLanguages));
    });

    test('setPreferredSubtitleLanguages updates state and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      const targetLanguages = ['es-419', 'spa', 'en'];

      // Act
      notifier.setPreferredSubtitleLanguages(targetLanguages);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state.preferredSubtitleLanguages, equals(targetLanguages));
      expect(fakeDataSource.storedPreferences?.preferredSubtitleLanguages, equals(targetLanguages));
    });

    test('resetToDefaults restores initial defaults and saves to local data source', () async {
      // Arrange
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      notifier.setSubtitlePolicy(SubtitleActivationPolicy.manual);
      notifier.toggleHearingImpaired(true);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Act
      await notifier.resetToDefaults();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert
      expect(state, equals(const MediaLanguagePreferences()));
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.whenAudioMismatch));
      expect(state.preferHearingImpaired, isFalse);
      expect(fakeDataSource.storedPreferences, equals(const MediaLanguagePreferences()));
    });

    test('user modification immediately after build takes precedence over delayed async load', () async {
      // Arrange: Configure slow disk load with 50ms latency
      fakeDataSource.simulatedLoadDelay = const Duration(milliseconds: 50);
      fakeDataSource.storedPreferences = const MediaLanguagePreferences(
        subtitlePolicy: SubtitleActivationPolicy.always,
      );

      // Act: User immediately chooses manual before disk finishes
      final notifier = container.read(mediaLanguagePreferencesProvider.notifier);
      notifier.setSubtitlePolicy(SubtitleActivationPolicy.manual);

      // Wait 100ms for simulated load to complete
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final state = container.read(mediaLanguagePreferencesProvider);

      // Assert: User selection is not overwritten by stale disk load
      expect(state.subtitlePolicy, equals(SubtitleActivationPolicy.manual));
    });
  });
}
