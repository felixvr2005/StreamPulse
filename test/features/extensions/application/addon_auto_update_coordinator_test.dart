import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/extensions/application/addon_auto_update_coordinator.dart';
import 'package:iptv_stream_app/features/extensions/data/repositories/addon_repository_impl.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_update_severity.dart';
import 'package:iptv_stream_app/features/extensions/domain/services/addon_update_classifier.dart';

class MockAddonRepository extends Mock implements AddonRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AddonManifest(
        id: 'fallback.id',
        name: 'Fallback',
        version: '1.0.0',
        description: 'Fallback',
        transportUrl: 'https://fallback.com/manifest.json',
        requestedPermissions: {},
      ),
    );
  });

  group('Prompt 87: AddonAutoUpdateCoordinator Unit & Orchestration Tests', () {
    late MockAddonRepository mockRepository;
    late AddonUpdateClassifier classifier;
    late AddonAutoUpdateCoordinator coordinator;
    late int reloadCallbacksCount;

    final baseDate = DateTime(2026, 11, 20, 10, 0, 0);

    AddonEntity buildEntity({
      required String id,
      required String name,
      required String version,
      Set<AddonPermission> permissions = const {
        AddonPermission.subtitlesRead,
        AddonPermission.networkExternal,
      },
      String? transportUrl,
    }) {
      final url = transportUrl ?? 'https://$id.com/manifest.json';
      return AddonEntity(
        id: id,
        manifest: AddonManifest(
          id: id,
          name: name,
          version: version,
          description: '$name description',
          transportUrl: url,
          requestedPermissions: permissions,
        ),
        isEnabled: true,
        grantedPermissions: permissions,
        installedAt: baseDate,
      );
    }

    AddonManifest buildManifest({
      required String id,
      required String name,
      required String version,
      Set<AddonPermission> permissions = const {
        AddonPermission.subtitlesRead,
        AddonPermission.networkExternal,
      },
      String? transportUrl,
    }) {
      final url = transportUrl ?? 'https://$id.com/manifest.json';
      return AddonManifest(
        id: id,
        name: name,
        version: version,
        description: '$name updated description',
        transportUrl: url,
        requestedPermissions: permissions,
      );
    }

    setUp(() {
      mockRepository = MockAddonRepository();
      classifier = const AddonUpdateClassifier();
      reloadCallbacksCount = 0;

      coordinator = AddonAutoUpdateCoordinator(
        repository: mockRepository,
        classifier: classifier,
        onAddonsReloadNeeded: () async {
          reloadCallbacksCount++;
        },
      );
    });

    tearDown(() {
      coordinator.dispose();
    });

    group('Periodic background timer & explicit triggers', () {
      test('startPeriodicChecks sets isPeriodicCheckRunning to true and stopPeriodicChecks cancels it', () {
        // Arrange & Act
        expect(coordinator.isPeriodicCheckRunning, isFalse);

        coordinator.startPeriodicChecks(interval: const Duration(seconds: 1));
        expect(coordinator.isPeriodicCheckRunning, isTrue);

        coordinator.stopPeriodicChecks();
        expect(coordinator.isPeriodicCheckRunning, isFalse);
      });

      test('explicit trigger via checkForUpdates performs check and updates lastCheckedAt', () async {
        // Arrange
        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => []);

        // Act
        final report = await coordinator.checkForUpdates();

        // Assert
        expect(report.checkedCount, equals(0));
        expect(coordinator.lastCheckedAt, isNotNull);
        expect(coordinator.isChecking, isFalse);
        verify(() => mockRepository.getInstalledAddons()).called(1);
      });
    });

    group('Silent update execution (background & seamless)', () {
      test('applies minor/patch update silently: installs new manifest, reloads, and logs history', () async {
        // Arrange
        final installed = [
          buildEntity(
            id: 'addon.subtitles',
            name: 'OpenSubtitles v3',
            version: '1.0.0',
            permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
          ),
        ];

        final remoteCandidate = buildManifest(
          id: 'addon.subtitles',
          name: 'OpenSubtitles v3',
          version: '1.0.1', // Patch bump
          permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        );

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => remoteCandidate);
        when(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')))
            .thenAnswer((invocation) async {
          return buildEntity(
            id: 'addon.subtitles',
            name: 'OpenSubtitles v3',
            version: '1.0.1',
          );
        });

        // Act
        final report = await coordinator.checkForUpdates();

        // Assert
        expect(report.checkedCount, equals(1));
        expect(report.silentUpdates.length, equals(1));
        expect(report.criticalUpdates, isEmpty);
        expect(coordinator.pendingCriticalUpdates, isEmpty);

        // Verify silent update log
        expect(coordinator.silentUpdateHistory.length, equals(1));
        final log = coordinator.silentUpdateHistory.first;
        expect(log.addonId, equals('addon.subtitles'));
        expect(log.oldVersion, equals('1.0.0'));
        expect(log.newVersion, equals('1.0.1'));

        // Verify repository interaction: installed seamlessly with existing granted permissions
        verify(() => mockRepository.installAddon(
              remoteCandidate,
              permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
            )).called(1);

        // Verify reload callback triggered
        expect(reloadCallbacksCount, equals(1));
      });

      test('does not add silent update to pendingCriticalUpdates queue', () async {
        // Arrange
        final installed = [
          buildEntity(id: 'addon.minor', name: 'Minor Addon', version: '2.1.0'),
        ];
        final remote = buildManifest(id: 'addon.minor', name: 'Minor Addon', version: '2.2.0');

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => remote);
        when(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')))
            .thenAnswer((_) async => installed.first);

        // Act
        await coordinator.checkForUpdates();

        // Assert
        expect(coordinator.pendingCriticalUpdates, isEmpty);
      });
    });

    group('Critical update quarantine and review workflow', () {
      test('identifies major bump and holds it in pendingCriticalUpdates without updating repository', () async {
        // Arrange
        final installed = [
          buildEntity(id: 'addon.core', name: 'Core Engine', version: '1.5.0'),
        ];
        final majorRemote = buildManifest(id: 'addon.core', name: 'Core Engine', version: '2.0.0');

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => majorRemote);

        // Act
        final report = await coordinator.checkForUpdates();

        // Assert
        expect(report.checkedCount, equals(1));
        expect(report.silentUpdates, isEmpty);
        expect(report.criticalUpdates.length, equals(1));
        expect(coordinator.pendingCriticalUpdates.length, equals(1));

        final pending = coordinator.pendingCriticalUpdates.first;
        expect(pending.addonId, equals('addon.core'));
        expect(pending.oldVersion, equals('1.5.0'));
        expect(pending.newVersion, equals('2.0.0'));
        expect(pending.severity, equals(AddonUpdateSeverity.critical));

        // Repository should NEVER have installed the critical candidate automatically
        verifyNever(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')));
        expect(reloadCallbacksCount, equals(0));
      });

      test('identifies permission escalation on patch bump and holds in pendingCriticalUpdates', () async {
        // Arrange
        final installed = [
          buildEntity(
            id: 'addon.safe',
            name: 'Safe Addon',
            version: '1.0.0',
            permissions: {AddonPermission.subtitlesRead},
          ),
        ];
        // Candidate is patch bump 1.0.1, but requests sensitive streamsRead permission
        final escalatedCandidate = buildManifest(
          id: 'addon.safe',
          name: 'Safe Addon',
          version: '1.0.1',
          permissions: {
            AddonPermission.subtitlesRead,
            AddonPermission.streamsRead,
          },
        );

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => escalatedCandidate);

        // Act
        await coordinator.checkForUpdates();

        // Assert
        expect(coordinator.pendingCriticalUpdates.length, equals(1));
        final pending = coordinator.pendingCriticalUpdates.first;
        expect(pending.hasEscalatedPermissions, isTrue);
        expect(pending.escalatedPermissions, contains(AddonPermission.streamsRead));

        // Not installed automatically
        verifyNever(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')));
      });

      test('user approval of critical update grants new permissions and installs new manifest', () async {
        // Arrange: Place a critical update into pending queue
        final installed = [
          buildEntity(
            id: 'addon.escalated',
            name: 'Escalated Addon',
            version: '1.0.0',
            permissions: {AddonPermission.catalogRead},
          ),
        ];
        final candidate = buildManifest(
          id: 'addon.escalated',
          name: 'Escalated Addon',
          version: '2.0.0',
          permissions: {
            AddonPermission.catalogRead,
            AddonPermission.streamsRead,
          },
        );

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => candidate);
        when(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')))
            .thenAnswer((_) async => installed.first);

        await coordinator.checkForUpdates();
        expect(coordinator.pendingCriticalUpdates.length, equals(1));

        // Act: User approves update
        final success = await coordinator.approveCriticalUpdate('addon.escalated');

        // Assert
        expect(success, isTrue);
        expect(coordinator.pendingCriticalUpdates, isEmpty);

        // Repository was called with union of existing and new permissions
        verify(() => mockRepository.installAddon(
              candidate,
              permissions: {AddonPermission.catalogRead, AddonPermission.streamsRead},
            )).called(1);

        expect(reloadCallbacksCount, equals(1));
      });

      test('user dismissal clears pending critical update without installing', () async {
        // Arrange: Prepare pending critical update
        final installed = [
          buildEntity(id: 'addon.dismissible', name: 'Dismissible Addon', version: '1.0.0'),
        ];
        final candidate = buildManifest(id: 'addon.dismissible', name: 'Dismissible Addon', version: '2.0.0');

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => installed);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => candidate);

        await coordinator.checkForUpdates();
        expect(coordinator.pendingCriticalUpdates.length, equals(1));

        // Act: User dismisses update
        coordinator.dismissCriticalUpdate('addon.dismissible');

        // Assert
        expect(coordinator.pendingCriticalUpdates, isEmpty);
        verifyNever(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')));
        expect(reloadCallbacksCount, equals(0));
      });
    });

    group('Fault tolerance & error isolation across addons', () {
      test('tolerates Dio network errors, timeouts, or 404s per addon without aborting remaining checks', () async {
        // Arrange: 3 addons installed:
        // Addon 1 fails with 404/DioException
        // Addon 2 has silent patch update
        // Addon 3 has critical major update
        final addon1 = buildEntity(id: 'addon.broken', name: 'Broken Server', version: '1.0.0');
        final addon2 = buildEntity(id: 'addon.silent', name: 'Silent Addon', version: '1.0.0');
        final addon3 = buildEntity(id: 'addon.critical', name: 'Critical Addon', version: '1.0.0');

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => [addon1, addon2, addon3]);

        // Addon 1 throws network error
        when(() => mockRepository.fetchManifestFromUrl(addon1.manifest.transportUrl)).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: addon1.manifest.transportUrl),
            error: '404 Not Found',
            type: DioExceptionType.badResponse,
          ),
        );

        // Addon 2 returns silent candidate
        final candidate2 = buildManifest(id: 'addon.silent', name: 'Silent Addon', version: '1.0.1');
        when(() => mockRepository.fetchManifestFromUrl(addon2.manifest.transportUrl)).thenAnswer((_) async => candidate2);

        // Addon 3 returns critical candidate
        final candidate3 = buildManifest(id: 'addon.critical', name: 'Critical Addon', version: '2.0.0');
        when(() => mockRepository.fetchManifestFromUrl(addon3.manifest.transportUrl)).thenAnswer((_) async => candidate3);

        when(() => mockRepository.installAddon(candidate2, permissions: any(named: 'permissions')))
            .thenAnswer((_) async => addon2);

        // Act: Should complete gracefully without throwing
        final report = await coordinator.checkForUpdates();

        // Assert
        expect(report.checkedCount, equals(3));
        expect(report.failedAddonIds.containsKey('addon.broken'), isTrue);
        expect(report.silentUpdates.length, equals(1));
        expect(report.criticalUpdates.length, equals(1));

        // Addon 2 was silently applied
        expect(coordinator.silentUpdateHistory.any((l) => l.addonId == 'addon.silent'), isTrue);

        // Addon 3 is in quarantine
        expect(coordinator.pendingCriticalUpdates.any((p) => p.addonId == 'addon.critical'), isTrue);

        // Coordinator is ready for next cycle
        expect(coordinator.isChecking, isFalse);
      });

      test('handles incompatible manifests gracefully without throwing', () async {
        // Arrange
        final addon = buildEntity(id: 'addon.corrupt', name: 'Corrupt Addon', version: '1.0.0');
        final corruptedCandidate = buildManifest(
          id: 'addon.corrupt',
          name: 'Corrupt Addon',
          version: 'invalid-semver-string',
        );

        when(() => mockRepository.getInstalledAddons()).thenAnswer((_) async => [addon]);
        when(() => mockRepository.fetchManifestFromUrl(any())).thenAnswer((_) async => corruptedCandidate);

        // Act
        final report = await coordinator.checkForUpdates();

        // Assert
        expect(report.checkedCount, equals(1));
        expect(report.silentUpdates, isEmpty);
        expect(report.criticalUpdates, isEmpty);
        expect(coordinator.pendingCriticalUpdates, isEmpty);
        verifyNever(() => mockRepository.installAddon(any(), permissions: any(named: 'permissions')));
      });
    });
  });
}
