import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_update_severity.dart';
import 'package:iptv_stream_app/features/extensions/domain/services/addon_update_classifier.dart';

void main() {
  group('Prompt 87: AddonUpdateClassifier Unit Tests', () {
    late AddonUpdateClassifier classifier;

    setUp(() {
      classifier = const AddonUpdateClassifier();
    });

    AddonEntity createTestAddon({
      String id = 'org.stremio.subtitles',
      String version = '1.0.0',
      Set<AddonPermission> permissions = const {
        AddonPermission.subtitlesRead,
        AddonPermission.networkExternal,
      },
    }) {
      return AddonEntity(
        id: id,
        manifest: AddonManifest(
          id: id,
          name: 'OpenSubtitles v3',
          version: version,
          description: 'Subtítulos oficiales',
          resources: const ['subtitles'],
          types: const ['movie', 'series'],
          transportUrl: 'https://opensubtitles.strem.io/manifest.json',
          requestedPermissions: permissions,
        ),
        isEnabled: true,
        grantedPermissions: permissions,
        installedAt: DateTime(2026, 1, 1),
      );
    }

    AddonManifest createCandidateManifest({
      String id = 'org.stremio.subtitles',
      String version = '1.0.1',
      Set<AddonPermission> permissions = const {
        AddonPermission.subtitlesRead,
        AddonPermission.networkExternal,
      },
    }) {
      return AddonManifest(
        id: id,
        name: 'OpenSubtitles v3',
        version: version,
        description: 'Subtítulos oficiales actualizados',
        resources: const ['subtitles'],
        types: const ['movie', 'series'],
        transportUrl: 'https://opensubtitles.strem.io/manifest.json',
        requestedPermissions: permissions,
      );
    }

    group('Classification as AddonUpdateSeverity.none', () {
      test('classifies identical version as none', () {
        // Arrange
        final current = createTestAddon(version: '1.2.0');
        final candidate = createCandidateManifest(version: '1.2.0');

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.none));
      });

      test('classifies older patch/minor/major versions as none (no downgrade)', () {
        // Arrange
        final current = createTestAddon(version: '2.5.3');
        final olderPatch = createCandidateManifest(version: '2.5.2');
        final olderMinor = createCandidateManifest(version: '2.4.9');
        final olderMajor = createCandidateManifest(version: '1.9.9');

        // Act & Assert
        expect(classifier.classify(current, olderPatch), equals(AddonUpdateSeverity.none));
        expect(classifier.classify(current, olderMinor), equals(AddonUpdateSeverity.none));
        expect(classifier.classify(current, olderMajor), equals(AddonUpdateSeverity.none));
      });

      test('classifyDetailed provides isNone=true and hasUpdate=false for equal versions', () {
        // Arrange
        final current = createTestAddon(version: '1.0.0');
        final candidate = createCandidateManifest(version: '1.0.0');

        // Act
        final detail = classifier.classifyDetailed(current, candidate);

        // Assert
        expect(detail.severity, equals(AddonUpdateSeverity.none));
        expect(detail.isNone, isTrue);
        expect(detail.hasUpdate, isFalse);
        expect(detail.escalatedPermissions, isEmpty);
      });
    });

    group('Classification as AddonUpdateSeverity.silent', () {
      test('classifies patch bump with same permissions as silent', () {
        // Arrange
        final current = createTestAddon(
          version: '1.0.0',
          permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        );
        final candidate = createCandidateManifest(
          version: '1.0.1',
          permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.silent));
      });

      test('classifies minor bump with same permissions as silent', () {
        // Arrange
        final current = createTestAddon(
          version: '1.2.0',
          permissions: {AddonPermission.catalogRead, AddonPermission.networkExternal},
        );
        final candidate = createCandidateManifest(
          version: '1.3.0',
          permissions: {AddonPermission.catalogRead, AddonPermission.networkExternal},
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.silent));
      });

      test('classifies patch or minor bump with subset (fewer) permissions as silent', () {
        // Arrange
        final current = createTestAddon(
          version: '1.0.0',
          permissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.catalogRead,
            AddonPermission.networkExternal,
          },
        );
        // Candidate drops catalogRead
        final candidate = createCandidateManifest(
          version: '1.1.0',
          permissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.networkExternal,
          },
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.silent));
      });

      test('classifyDetailed provides isSilent=true and hasUpdate=true for silent updates', () {
        // Arrange
        final current = createTestAddon(version: '1.0.0');
        final candidate = createCandidateManifest(version: '1.0.2');

        // Act
        final detail = classifier.classifyDetailed(current, candidate);

        // Assert
        expect(detail.severity, equals(AddonUpdateSeverity.silent));
        expect(detail.isSilent, isTrue);
        expect(detail.hasUpdate, isTrue);
        expect(detail.escalatedPermissions, isEmpty);
      });
    });

    group('Classification as AddonUpdateSeverity.critical (Major Bumps)', () {
      test('classifies major bump as critical even if permissions are identical', () {
        // Arrange
        final current = createTestAddon(
          version: '1.5.0',
          permissions: {AddonPermission.subtitlesRead},
        );
        final candidate = createCandidateManifest(
          version: '2.0.0',
          permissions: {AddonPermission.subtitlesRead},
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });

      test('classifies major jump from 0.x to 1.x as critical', () {
        // Arrange
        final current = createTestAddon(version: '0.9.5');
        final candidate = createCandidateManifest(version: '1.0.0');

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });

      test('classifies major bump with fewer permissions as critical', () {
        // Major architectural change takes precedence
        // Arrange
        final current = createTestAddon(
          version: '1.9.9',
          permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        );
        final candidate = createCandidateManifest(
          version: '2.0.0',
          permissions: {AddonPermission.subtitlesRead},
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });
    });

    group('Classification as AddonUpdateSeverity.critical (Permission Escalation)', () {
      test('classifies patch bump as critical when requesting new permissions', () {
        // Arrange
        final current = createTestAddon(
          version: '1.0.0',
          permissions: {AddonPermission.subtitlesRead},
        );
        // Candidate requests streamsRead (not in granted permissions)
        final candidate = createCandidateManifest(
          version: '1.0.1',
          permissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.streamsRead,
          },
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });

      test('classifies minor bump as critical when requesting multiple new permissions', () {
        // Arrange
        final current = createTestAddon(
          version: '1.0.0',
          permissions: {AddonPermission.subtitlesRead},
        );
        final candidate = createCandidateManifest(
          version: '1.1.0',
          permissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.streamsRead,
            AddonPermission.networkExternal,
          },
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });

      test('identifies exact escalated permissions in classifyDetailed', () {
        // Arrange
        final current = createTestAddon(
          version: '1.2.0',
          permissions: {AddonPermission.catalogRead},
        );
        final candidate = createCandidateManifest(
          version: '1.2.1',
          permissions: {
            AddonPermission.catalogRead,
            AddonPermission.streamsRead,
            AddonPermission.metadataRead,
          },
        );

        // Act
        final detail = classifier.classifyDetailed(current, candidate);

        // Assert
        expect(detail.severity, equals(AddonUpdateSeverity.critical));
        expect(detail.isCritical, isTrue);
        expect(detail.hasUpdate, isTrue);
        expect(detail.escalatedPermissions, contains(AddonPermission.streamsRead));
        expect(detail.escalatedPermissions, contains(AddonPermission.metadataRead));
        expect(detail.escalatedPermissions.length, equals(2));
      });

      test('escalation is critical even when addon originally had empty granted permissions', () {
        // Arrange
        final current = createTestAddon(
          version: '1.0.0',
          permissions: {},
        );
        final candidate = createCandidateManifest(
          version: '1.0.1',
          permissions: {AddonPermission.networkExternal},
        );

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.critical));
      });
    });

    group('Classification as AddonUpdateSeverity.incompatible', () {
      test('classifies null candidate manifest as incompatible', () {
        // Arrange
        final current = createTestAddon(version: '1.0.0');

        // Act
        final severity = classifier.classify(current, null);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.incompatible));
      });

      test('classifies candidate with mismatched addon id as incompatible', () {
        // Arrange
        final current = createTestAddon(id: 'org.stremio.subtitles');
        final candidate = createCandidateManifest(id: 'com.malicious.fakeaddon');

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.incompatible));
      });

      test('classifies candidate with invalid semver string as incompatible', () {
        // Arrange
        final current = createTestAddon(version: '1.0.0');
        final candidate = createCandidateManifest(version: 'not-a-valid-semver');

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.incompatible));
      });

      test('classifies as incompatible when current addon version is corrupted', () {
        // Arrange
        final current = createTestAddon(version: 'corrupted-version');
        final candidate = createCandidateManifest(version: '1.0.1');

        // Act
        final severity = classifier.classify(current, candidate);

        // Assert
        expect(severity, equals(AddonUpdateSeverity.incompatible));
      });

      test('classifyDetailed provides isIncompatible=true and hasUpdate=false', () {
        // Arrange
        final current = createTestAddon(version: '1.0.0');

        // Act
        final detail = classifier.classifyDetailed(current, null);

        // Assert
        expect(detail.severity, equals(AddonUpdateSeverity.incompatible));
        expect(detail.isIncompatible, isTrue);
        expect(detail.hasUpdate, isFalse);
      });
    });
  });
}
