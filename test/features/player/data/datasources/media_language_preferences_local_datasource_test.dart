import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/data/datasources/media_language_preferences_local_datasource.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late MediaLanguagePreferencesLocalDataSource dataSource;

  setUp(() async {
    // Arrange: Create an isolated temporary directory for each test run
    tempDir = await Directory.systemTemp.createTemp('streampulse_prefs_test_');
    dataSource = MediaLanguagePreferencesLocalDataSource(
      directoryProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('MediaLanguagePreferencesLocalDataSource Tests', () {
    test('loadPreferences returns default preferences when storage file does not exist', () async {
      // Arrange: Ensure directory is empty
      final files = await tempDir.list().toList();
      expect(files, isEmpty);

      // Act
      final result = await dataSource.loadPreferences();

      // Assert
      expect(result, equals(const MediaLanguagePreferences()));
      expect(result.subtitlePolicy, equals(SubtitleActivationPolicy.whenAudioMismatch));
      expect(result.preferForcedSubtitles, isTrue);
      expect(result.preferHearingImpaired, isFalse);
      expect(result.preferredAudioLanguages, contains('es'));
      expect(result.preferredSubtitleLanguages, contains('es'));
    });

    test('savePreferences persists preferences atomically and loadPreferences restores them faithfully', () async {
      // Arrange
      const customPreferences = MediaLanguagePreferences(
        preferredAudioLanguages: ['ja', 'jpn', 'en'],
        preferredSubtitleLanguages: ['es', 'spa', 'lat'],
        subtitlePolicy: SubtitleActivationPolicy.always,
        preferHearingImpaired: true,
        preferForcedSubtitles: false,
      );

      // Act
      await dataSource.savePreferences(customPreferences);
      final restored = await dataSource.loadPreferences();

      // Assert
      expect(restored, equals(customPreferences));
      expect(restored.subtitlePolicy, equals(SubtitleActivationPolicy.always));
      expect(restored.preferHearingImpaired, isTrue);
      expect(restored.preferForcedSubtitles, isFalse);
      expect(restored.preferredAudioLanguages, equals(['ja', 'jpn', 'en']));
      expect(restored.preferredSubtitleLanguages, equals(['es', 'spa', 'lat']));

      // Assert atomic file cleanup: no .tmp files left over
      final tempFiles = tempDir.listSync().where((f) => f.path.endsWith('.tmp')).toList();
      expect(tempFiles, isEmpty);
    });

    test('savePreferences creates nested directory recursively if it does not exist', () async {
      // Arrange: Deep non-existent nested directory
      final deepDir = Directory('${tempDir.path}/nested/sub/folder');
      final deepDataSource = MediaLanguagePreferencesLocalDataSource(
        directoryProvider: () async => deepDir,
      );
      const preferences = MediaLanguagePreferences(
        subtitlePolicy: SubtitleActivationPolicy.forcedOnly,
      );

      // Act
      await deepDataSource.savePreferences(preferences);
      final restored = await deepDataSource.loadPreferences();

      // Assert
      expect(await deepDir.exists(), isTrue);
      expect(restored.subtitlePolicy, equals(SubtitleActivationPolicy.forcedOnly));
    });

    test('loadPreferences gracefully falls back to default preferences when file contains corrupted json', () async {
      // Arrange: Write malformed, unparseable JSON into the preferences file
      final targetFile = File('${tempDir.path}/streampulse_media_language_preferences.json');
      await targetFile.writeAsString('{ "corrupted": true, broken_syntax::: ');

      // Act
      final result = await dataSource.loadPreferences();

      // Assert: Should not throw; should return defaults
      expect(result, equals(const MediaLanguagePreferences()));
      expect(result.subtitlePolicy, equals(SubtitleActivationPolicy.whenAudioMismatch));
    });

    test('loadPreferences handles empty file gracefully without throwing', () async {
      // Arrange: Write 0 bytes into target file
      final targetFile = File('${tempDir.path}/streampulse_media_language_preferences.json');
      await targetFile.writeAsString('');

      // Act
      final result = await dataSource.loadPreferences();

      // Assert
      expect(result, equals(const MediaLanguagePreferences()));
    });

    test('clearPreferences removes storage file so subsequent load returns default preferences', () async {
      // Arrange
      const customPreferences = MediaLanguagePreferences(
        subtitlePolicy: SubtitleActivationPolicy.manual,
        preferHearingImpaired: true,
      );
      await dataSource.savePreferences(customPreferences);
      final savedPrefs = await dataSource.loadPreferences();
      expect(savedPrefs.subtitlePolicy, equals(SubtitleActivationPolicy.manual));

      // Act
      await dataSource.clearPreferences();
      final afterClear = await dataSource.loadPreferences();

      // Assert
      expect(afterClear, equals(const MediaLanguagePreferences()));
      expect(afterClear.subtitlePolicy, equals(SubtitleActivationPolicy.whenAudioMismatch));
    });

    test('savePreferences overwrites existing preferences on subsequent updates', () async {
      // Arrange
      const initial = MediaLanguagePreferences(
        subtitlePolicy: SubtitleActivationPolicy.manual,
      );
      const updated = MediaLanguagePreferences(
        subtitlePolicy: SubtitleActivationPolicy.always,
        preferHearingImpaired: true,
      );

      // Act
      await dataSource.savePreferences(initial);
      await dataSource.savePreferences(updated);
      final restored = await dataSource.loadPreferences();

      // Assert
      expect(restored.subtitlePolicy, equals(SubtitleActivationPolicy.always));
      expect(restored.preferHearingImpaired, isTrue);
    });
  });
}
