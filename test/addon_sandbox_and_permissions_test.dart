import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/services/addon_sandbox_runtime.dart';

void main() {
  group('Prompt 66: Sandboxed Addon Platform & Permission Manager Tests', () {
    test('AddonManifest correctly parses Stremio v3 manifests and assigns required permissions', () {
      final json = {
        'id': 'org.stremio.opensubtitlesv3',
        'name': 'OpenSubtitles v3 Oficial',
        'version': '1.0.0',
        'description': 'Subtítulos automáticos multilingües',
        'resources': ['subtitles'],
        'types': ['movie', 'series'],
        'catalogs': [],
        'isOfficial': true,
      };

      final manifest = AddonManifest.fromJson(json, transportUrl: 'https://opensubtitles-v3.strem.io/manifest.json');

      expect(manifest.id, 'org.stremio.opensubtitlesv3');
      expect(manifest.name, 'OpenSubtitles v3 Oficial');
      expect(manifest.resources, contains('subtitles'));
      expect(manifest.requestedPermissions, contains(AddonPermission.subtitlesRead));
      expect(manifest.requestedPermissions, contains(AddonPermission.networkExternal));
      expect(manifest.isOfficial, isTrue);
    });

    test('AddonEntity respects granted permissions and rejects unauthorized capabilities', () {
      final manifest = const AddonManifest(
        id: 'test.addon',
        name: 'Test Addon',
        version: '1.0.0',
        description: 'Testing permissions',
        resources: ['catalog', 'subtitles', 'stream'],
        types: ['movie'],
        transportUrl: 'https://test.com/manifest.json',
        requestedPermissions: {
          AddonPermission.catalogRead,
          AddonPermission.subtitlesRead,
          AddonPermission.streamsRead,
          AddonPermission.networkExternal,
        },
      );

      // Addon instalado solo con permiso de subtítulos concedido por el usuario
      final entity = AddonEntity(
        id: 'test.addon',
        manifest: manifest,
        isEnabled: true,
        grantedPermissions: const {
          AddonPermission.subtitlesRead,
          AddonPermission.networkExternal,
        },
        installedAt: DateTime(2025, 1, 1),
      );

      expect(entity.hasPermission(AddonPermission.subtitlesRead), isTrue);
      expect(entity.hasPermission(AddonPermission.streamsRead), isFalse);
      expect(entity.hasPermission(AddonPermission.catalogRead), isFalse);

      // Deshabilitar el addon anula cualquier ejecución
      final disabled = entity.copyWith(isEnabled: false);
      expect(disabled.hasPermission(AddonPermission.subtitlesRead), isFalse);
    });

    test('AddonSandboxRuntime enforces permission assertions and blocks unauthorized calls', () async {
      final dio = Dio();
      final sandbox = AddonSandboxRuntime(dio: dio);

      final manifest = const AddonManifest(
        id: 'restricted.addon',
        name: 'Restricted Addon',
        version: '1.0.0',
        description: 'Restricted sandbox',
        resources: ['catalog'],
        types: ['movie'],
        transportUrl: 'https://unauthorized.test/manifest.json',
        requestedPermissions: {AddonPermission.catalogRead},
      );

      // Addon con permisos denegados / vacíos
      final unauthorizedAddon = AddonEntity(
        id: 'restricted.addon',
        manifest: manifest,
        isEnabled: true,
        grantedPermissions: const {},
        installedAt: DateTime(2025, 1, 1),
      );

      expect(
        () => sandbox.fetchCatalog(unauthorizedAddon, type: 'movie', catalogId: 'top'),
        throwsA(isA<AddonSandboxSecurityException>()),
      );

      expect(
        () => sandbox.fetchSubtitles(unauthorizedAddon, type: 'movie', id: 'tt1234567'),
        throwsA(isA<AddonSandboxSecurityException>()),
      );

      expect(
        () => sandbox.resolveStreams(unauthorizedAddon, type: 'movie', id: 'tt1234567'),
        throwsA(isA<AddonSandboxSecurityException>()),
      );
    });

    test('AddonPermission labels, descriptions, and security indicators are consistent', () {
      for (final perm in AddonPermission.values) {
        expect(perm.label, isNotEmpty);
        expect(perm.description, isNotEmpty);
        expect(perm.icon, isNotNull);
        expect(perm.color, isNotNull);
      }

      // Streams y Network son de alta sensibilidad
      expect(AddonPermission.streamsRead.isSensitive, isTrue);
      expect(AddonPermission.networkExternal.isSensitive, isTrue);
    });
  });
}
