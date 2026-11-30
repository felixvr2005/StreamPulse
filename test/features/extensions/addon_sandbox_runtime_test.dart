import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/subtitle_track.dart';
import 'package:iptv_stream_app/features/extensions/domain/services/addon_sandbox_runtime.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';

class MockDio extends Mock implements Dio {}

AddonEntity _createAddon({
  required String id,
  required String name,
  required Set<AddonPermission> permissions,
  String transportUrl = 'https://addon.test.com/manifest.json',
}) {
  final manifest = AddonManifest(
    id: id,
    name: name,
    version: '1.0.0',
    description: 'Test addon $id',
    resources: const ['subtitles', 'stream', 'catalog'],
    types: const ['movie', 'series', 'anime'],
    transportUrl: transportUrl,
    requestedPermissions: permissions,
  );

  return AddonEntity(
    id: id,
    manifest: manifest,
    isEnabled: true,
    grantedPermissions: permissions,
    installedAt: DateTime(2025, 1, 1),
  );
}

void main() {
  group('AddonSandboxRuntime 4s Timeout & Parallel Isolation Tests', () {
    late MockDio mockDio;
    late AddonSandboxRuntime runtime;

    setUp(() {
      mockDio = MockDio();
      runtime = AddonSandboxRuntime(dio: mockDio);
    });

    test('default timeout constant kAddonQueryTimeout is exactly 4.0 seconds', () {
      expect(AddonSandboxRuntime.kAddonQueryTimeout, equals(const Duration(seconds: 4)));
    });

    test('queryAddonsParallel executes queries in parallel with 4s timeout isolation', () async {
      final addonFast = _createAddon(
        id: 'fast.addon',
        name: 'Fast Addon',
        permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
      );
      final addonSlow = _createAddon(
        id: 'slow.addon',
        name: 'Slow Addon (Hanging)',
        permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
      );

      final fastResult = [
        const SubtitleTrack(
          id: 'sub_fast_1',
          langCode: 'spa',
          label: 'Español Latino',
          url: 'https://fast.com/sub.srt',
          sourceAddonId: 'fast.addon',
        ),
      ];

      final stopwatch = Stopwatch()..start();

      final results = await runtime.queryAddonsParallel<SubtitleTrack>(
        addons: [addonFast, addonSlow],
        timeout: const Duration(milliseconds: 100), // Scaled down for unit test speed
        queryFn: (addon) async {
          if (addon.id == 'slow.addon') {
            // Simulates hung network connection exceeding timeout
            await Future<void>.delayed(const Duration(milliseconds: 600));
            return [
              const SubtitleTrack(
                id: 'sub_slow_1',
                langCode: 'eng',
                label: 'English',
                url: 'https://slow.com/sub.srt',
                sourceAddonId: 'slow.addon',
              ),
            ];
          }
          return fastResult;
        },
      );

      stopwatch.stop();

      // Slow addon should not hold back total execution past the timeout window
      expect(stopwatch.elapsedMilliseconds, lessThan(400));
      // Fast addon results must be preserved despite slow addon timing out
      expect(results, hasLength(1));
      expect(results.first.id, equals('sub_fast_1'));
      expect(results.first.sourceAddonId, equals('fast.addon'));
    });

    test('queryAddonsParallel isolates exceptions so one failing addon does not crash others', () async {
      final addonGood = _createAddon(
        id: 'good.addon',
        name: 'Good Addon',
        permissions: {AddonPermission.streamsRead, AddonPermission.networkExternal},
      );
      final addonCrashing = _createAddon(
        id: 'crashing.addon',
        name: 'Crashing Addon (500 Server Error)',
        permissions: {AddonPermission.streamsRead, AddonPermission.networkExternal},
      );
      final addonDisabled = _createAddon(
        id: 'disabled.addon',
        name: 'Disabled Addon',
        permissions: {},
      ).copyWith(isEnabled: false);

      final results = await runtime.queryAddonsParallel<StreamSource>(
        addons: [addonGood, addonCrashing, addonDisabled],
        timeout: const Duration(milliseconds: 200),
        queryFn: (addon) async {
          if (addon.id == 'crashing.addon') {
            throw DioException(
              requestOptions: RequestOptions(path: '/stream/movie/1.json'),
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: RequestOptions(path: '/stream/movie/1.json'),
                statusCode: 500,
              ),
            );
          }
          if (addon.id == 'good.addon') {
            return const [
              StreamSource(label: 'Good Stream 1080p', url: 'https://good.cdn/stream.mp4'),
            ];
          }
          return const [];
        },
      );

      expect(results, hasLength(1));
      expect(results.first.label, equals('Good Stream 1080p'));
      expect(results.first.url, equals('https://good.cdn/stream.mp4'));
    });

    test('querySingleAddonWithTimeout uses Future.any to enforce hard 4s deadline', () async {
      final addon = _createAddon(
        id: 'timeout.addon',
        name: 'Timeout Addon',
        permissions: {AddonPermission.catalogRead, AddonPermission.networkExternal},
      );

      final completer = Completer<List<String>>();
      // Never completes to simulate dead connection
      final result = await runtime.querySingleAddonWithTimeout<String>(
        addon: addon,
        timeout: const Duration(milliseconds: 50),
        queryFn: (a) => completer.future,
      );

      expect(result, isEmpty);
    });

    test('fetchSubtitlesParallel runs all eligible addons concurrently', () async {
      final addon1 = _createAddon(
        id: 'addon1',
        name: 'Addon 1',
        permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        transportUrl: 'https://addon1.test.com',
      );
      final addon2 = _createAddon(
        id: 'addon2',
        name: 'Addon 2',
        permissions: {AddonPermission.subtitlesRead, AddonPermission.networkExternal},
        transportUrl: 'https://addon2.test.com',
      );

      when(() => mockDio.get<Map<String, dynamic>>(
            any(),
            options: any(named: 'options'),
          )).thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        if (path.contains('addon1.test.com')) {
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {
              'subtitles': [
                {'id': 's1', 'lang': 'spa', 'url': 'https://addon1.test.com/spa.srt'},
              ]
            },
          );
        } else {
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {
              'subtitles': [
                {'id': 's2', 'lang': 'eng', 'url': 'https://addon2.test.com/eng.srt'},
              ]
            },
          );
        }
      });

      final tracks = await runtime.fetchSubtitlesParallel(
        addons: [addon1, addon2],
        type: 'movie',
        id: 'tt1234567',
      );

      expect(tracks, hasLength(2));
      expect(tracks.any((t) => t.id == 's1'), isTrue);
      expect(tracks.any((t) => t.id == 's2'), isTrue);
    });
  });
}
