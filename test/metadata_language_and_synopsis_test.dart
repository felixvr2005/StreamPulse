import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/extensions/domain/entities/addon_entity.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_manifest.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/addon_permission.dart';
import 'package:iptv_stream_app/features/extensions/domain/services/addon_sandbox_runtime.dart';
import 'package:iptv_stream_app/features/metadata_language/data/datasources/metadata_language_local_datasource.dart';
import 'package:iptv_stream_app/features/metadata_language/data/repositories/metadata_language_repository_impl.dart';
import 'package:iptv_stream_app/features/metadata_language/domain/entities/metadata_language.dart';
import 'package:iptv_stream_app/features/metadata_language/domain/entities/metadata_language_config.dart';
import 'package:iptv_stream_app/features/metadata_language/presentation/providers/metadata_language_providers.dart';
import 'package:iptv_stream_app/features/metadata_language/presentation/widgets/metadata_language_selector_sheet.dart';
import 'package:iptv_stream_app/features/vod/data/services/platform_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/data/services/tmdb_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prompt 79: MetadataLanguage Domain & Value Object Tests', () {
    test('MetadataLanguage properties and codes match standards', () {
      expect(MetadataLanguage.spanishSpain.code, equals('es-ES'));
      expect(MetadataLanguage.values.any((l) => l.code == 'es-MX'), isFalse);
      expect(MetadataLanguage.englishUs.code, equals('en-US'));
      expect(MetadataLanguage.englishUk.code, equals('en-GB'));
      expect(MetadataLanguage.french.code, equals('fr-FR'));
      expect(MetadataLanguage.german.code, equals('de-DE'));
      expect(MetadataLanguage.italian.code, equals('it-IT'));
      expect(MetadataLanguage.portugueseBrazil.code, equals('pt-BR'));
      expect(MetadataLanguage.portuguesePortugal.code, equals('pt-PT'));
      expect(MetadataLanguage.japanese.code, equals('ja-JP'));
      expect(MetadataLanguage.korean.code, equals('ko-KR'));
    });

    test('MetadataLanguage.fromCode parses exact codes and forces es-MX to spanishSpain', () {
      expect(MetadataLanguage.fromCode('es-ES'), equals(MetadataLanguage.spanishSpain));
      expect(MetadataLanguage.fromCode('es-MX'), equals(MetadataLanguage.spanishSpain));
      expect(MetadataLanguage.fromCode('en-US'), equals(MetadataLanguage.englishUs));
      expect(MetadataLanguage.fromCode('fr-FR'), equals(MetadataLanguage.french));
      expect(MetadataLanguage.fromCode('de-DE'), equals(MetadataLanguage.german));
      expect(MetadataLanguage.fromCode('it-IT'), equals(MetadataLanguage.italian));
      expect(MetadataLanguage.fromCode('ja-JP'), equals(MetadataLanguage.japanese));

      // Case-insensitive and underscore tolerance
      expect(MetadataLanguage.fromCode('EN_us'), equals(MetadataLanguage.englishUs));
      expect(MetadataLanguage.fromCode('ES_es'), equals(MetadataLanguage.spanishSpain));

      // Prefix-based matching
      expect(MetadataLanguage.fromCode('es'), equals(MetadataLanguage.spanishSpain));
      expect(MetadataLanguage.fromCode('en'), equals(MetadataLanguage.englishUs));
      expect(MetadataLanguage.fromCode('fr'), equals(MetadataLanguage.french));
      expect(MetadataLanguage.fromCode('pt'), equals(MetadataLanguage.portugueseBrazil));

      // Null, empty or unknown fallback
      expect(MetadataLanguage.fromCode(null), equals(MetadataLanguage.spanishSpain));
      expect(MetadataLanguage.fromCode(''), equals(MetadataLanguage.spanishSpain));
      expect(MetadataLanguage.fromCode('unknown-code'), equals(MetadataLanguage.spanishSpain));
    });

    test('MetadataLanguageConfig defaults, copyWith and JSON roundtrip', () {
      const defaultConfig = MetadataLanguageConfig();
      expect(defaultConfig.activeLanguage, equals(MetadataLanguage.spanishSpain));
      expect(defaultConfig.fallbackLanguage, equals(MetadataLanguage.englishUs));
      expect(defaultConfig.preferOriginalTitle, isFalse);

      final modified = defaultConfig.copyWith(
        activeLanguage: MetadataLanguage.french,
        preferOriginalTitle: true,
      );
      expect(modified.activeLanguage, equals(MetadataLanguage.french));
      expect(modified.preferOriginalTitle, isTrue);

      final json = modified.toJson();
      final restored = MetadataLanguageConfig.fromJson(json);
      expect(restored.activeLanguage, equals(MetadataLanguage.french));
      expect(restored.fallbackLanguage, equals(MetadataLanguage.englishUs));
      expect(restored.preferOriginalTitle, isTrue);
      expect(restored, equals(modified));
      expect(restored.hashCode, equals(modified.hashCode));
      expect(restored.toString(), contains('fr-FR'));
    });
  });

  group('Prompt 79: MetadataLanguageLocalDataSource & Repository Tests', () {
    late Directory tempDir;
    late MetadataLanguageLocalDataSource dataSource;
    late MetadataLanguageRepositoryImpl repository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('streampulse_meta_lang_test_');
      dataSource = MetadataLanguageLocalDataSource(
        directoryProvider: () async => tempDir,
      );
      repository = MetadataLanguageRepositoryImpl(localDataSource: dataSource);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('loads default config when file does not exist', () async {
      final config = await repository.loadConfig();
      expect(config.activeLanguage, equals(MetadataLanguage.spanishSpain));
      expect(config.preferOriginalTitle, isFalse);
    });

    test('saves and reloads config atomically', () async {
      const customConfig = MetadataLanguageConfig(
        activeLanguage: MetadataLanguage.japanese,
        fallbackLanguage: MetadataLanguage.englishUk,
        preferOriginalTitle: true,
      );

      await repository.saveConfig(customConfig);
      final loaded = await repository.loadConfig();

      expect(loaded.activeLanguage, equals(MetadataLanguage.japanese));
      expect(loaded.fallbackLanguage, equals(MetadataLanguage.englishUk));
      expect(loaded.preferOriginalTitle, isTrue);
    });

    test('recovers gracefully from corrupt file', () async {
      final file = File('${tempDir.path}/streampulse_metadata_language.json');
      await file.writeAsString('{ invalid_json: ... }');

      final loaded = await repository.loadConfig();
      expect(loaded.activeLanguage, equals(MetadataLanguage.spanishSpain));
    });
  });

  group('Prompt 79: Riverpod State Management & Notifier Tests', () {
    test('MetadataLanguageNotifier mutates state and updates derived providers', () async {
      final tempDir = await Directory.systemTemp.createTemp('streampulse_riverpod_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dataSource = MetadataLanguageLocalDataSource(
        directoryProvider: () async => tempDir,
      );
      final repo = MetadataLanguageRepositoryImpl(localDataSource: dataSource);

      final container = ProviderContainer(
        overrides: [
          metadataLanguageRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(activeMetadataLanguageProvider), equals(MetadataLanguage.spanishSpain));
      expect(container.read(activeMetadataLanguageCodeProvider), equals('es-ES'));

      // Change language to German
      await container
          .read(metadataLanguageConfigProvider.notifier)
          .setLanguage(MetadataLanguage.german);

      expect(container.read(activeMetadataLanguageProvider), equals(MetadataLanguage.german));
      expect(container.read(activeMetadataLanguageCodeProvider), equals('de-DE'));

      // Toggle prefer original title
      await container
          .read(metadataLanguageConfigProvider.notifier)
          .togglePreferOriginalTitle();

      expect(container.read(metadataLanguageConfigProvider).preferOriginalTitle, isTrue);

      // Verify persistence by reloading from repository
      final persisted = await repo.loadConfig();
      expect(persisted.activeLanguage, equals(MetadataLanguage.german));
      expect(persisted.preferOriginalTitle, isTrue);
    });
  });

  group('Prompt 79: TmdbService Multilingual & Cache Partitioning Tests', () {
    test('TmdbService requests specified language and partitions cache keys', () async {
      final dio = Dio();
      String? capturedLang;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedLang = options.queryParameters['language'] as String?;
            final isEn = capturedLang == 'en-US';

            return handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'results': [
                    {
                      'title': isEn ? 'Dune: Part Two' : 'Dune: Parte Dos',
                      'overview': isEn
                          ? 'Paul Atreides unites with Chani and the Fremen...'
                          : 'Paul Atreides se une a Chani y a los Fremen...',
                      'poster_path': '/dune_poster.jpg',
                      'backdrop_path': '/dune_backdrop.jpg',
                      'vote_average': 8.6,
                      'release_date': '2024-03-01',
                    }
                  ],
                },
              ),
            );
          },
        ),
      );

      final service = TmdbService(dio: dio, defaultLanguage: 'es-ES');

      // Request in Spanish
      final esData = await service.searchMediaMetadata('Dune 2', language: 'es-ES');
      expect(capturedLang, equals('es-ES'));
      expect(esData?['overview'], contains('Paul Atreides se une a Chani'));

      // Request same title in English: must query network with en-US (not return Spanish cache)
      final enData = await service.searchMediaMetadata('Dune 2', language: 'en-US');
      expect(capturedLang, equals('en-US'));
      expect(enData?['overview'], contains('Paul Atreides unites with Chani'));

      // Subsequent call in Spanish must return from cache without re-requesting
      capturedLang = null;
      final cachedEs = await service.searchMediaMetadata('Dune 2', language: 'es-ES');
      expect(capturedLang, isNull);
      expect(cachedEs?['overview'], contains('Paul Atreides se une a Chani'));

      // Clear cache works
      service.clearCache();
    });
  });

  group('Prompt 79: PlatformCatalogService Multilingual Tests', () {
    test('PlatformCatalogService respects language parameter in titles and search', () async {
      final dio = Dio();
      String? capturedLang;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedLang = options.queryParameters['language'] as String?;
            return handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'results': [
                    {
                      'id': 101,
                      'title': 'Test Movie',
                      'overview': 'Synopsis in $capturedLang',
                      'poster_path': '/test.jpg',
                      'backdrop_path': '/test_backdrop.jpg',
                      'vote_average': 8.0,
                      'release_date': '2024-01-01',
                      'media_type': 'movie',
                    }
                  ],
                },
              ),
            );
          },
        ),
      );

      final catalog = PlatformCatalogService(dio: dio, defaultLanguage: 'es-ES');

      // Default fetch
      final titlesEs = await catalog.fetchPlatformTitles(
        platform: PlatformBadge.netflix,
        isMovie: true,
      );
      expect(capturedLang, equals('es-ES'));
      expect(titlesEs.first.overview, equals('Synopsis in es-ES'));

      // Multilingual fetch
      final titlesFr = await catalog.fetchPlatformTitles(
        platform: PlatformBadge.netflix,
        isMovie: true,
        language: 'fr-FR',
      );
      expect(capturedLang, equals('fr-FR'));
      expect(titlesFr.first.overview, equals('Synopsis in fr-FR'));

      // Multilingual search
      await catalog.searchPlatformCatalog(
        platform: PlatformBadge.netflix,
        query: 'Stranger',
        language: 'de-DE',
      );
      expect(capturedLang, equals('de-DE'));

      catalog.clearCache();
    });
  });

  group('Prompt 79: AddonSandboxRuntime Multilingual Support', () {
    test('AddonSandboxRuntime forwards language parameter in fetchMetadata', () async {
      final dio = Dio();
      String? capturedLang;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedLang = options.queryParameters['language'] as String?;
            return handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'meta': {
                    'id': 'tt1234567',
                    'name': 'Addon Title',
                    'description': 'Addon Synopsis in $capturedLang',
                    'type': 'movie',
                  }
                },
              ),
            );
          },
        ),
      );

      final runtime = AddonSandboxRuntime(dio: dio);
      final addon = AddonEntity(
        id: 'meta-addon',
        manifest: const AddonManifest(
          id: 'meta-addon',
          name: 'Meta Addon',
          version: '1.0.0',
          description: 'Test',
          types: ['movie'],
          resources: ['meta'],
          transportUrl: 'https://addon.example.com',
          requestedPermissions: {
            AddonPermission.metadataRead,
            AddonPermission.networkExternal,
          },
        ),
        grantedPermissions: const {
          AddonPermission.metadataRead,
          AddonPermission.networkExternal,
        },
        installedAt: DateTime(2026, 1, 1),
      );

      final media = await runtime.fetchMetadata(
        addon,
        type: 'movie',
        id: 'tt1234567',
        language: 'pt-BR',
      );

      expect(capturedLang, equals('pt-BR'));
      expect(media?.overview, equals('Addon Synopsis in pt-BR'));
    });
  });

  group('Prompt 79: MetadataLanguageSelectorSheet Widget & Multi-Viewport Tests', () {
    testWidgets('renders all language options and filters by search text', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => MetadataLanguageSelectorSheet.show(context),
                  child: const Text('Open Language Selector'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Language Selector'));
      await tester.pumpAndSettle();

      expect(find.text('Idioma de Metadatos & Sinopsis'), findsOneWidget);
      expect(find.text('Español (España)'), findsOneWidget);
      expect(find.text('Inglés (EE. UU.)'), findsOneWidget);

      // Enter search query
      await tester.enterText(find.byType(TextField), 'Japonés');
      await tester.pumpAndSettle();

      expect(find.text('日本語 • ja-JP'), findsOneWidget);
      expect(find.text('Español (España)'), findsNothing);

      // Select Japanese
      await tester.tap(find.text('日本語 • ja-JP'));
      await tester.pumpAndSettle();

      // Sheet closed
      expect(find.text('Idioma de Metadatos & Sinopsis'), findsNothing);
    });

    const viewports = <String, Size>{
      'Narrow Mobile (320 x 568)': Size(320, 568),
      'Standard Mobile (375 x 812)': Size(375, 812),
      'Tablet (834 x 1194)': Size(834, 1194),
      'Smart TV (1920 x 1080)': Size(1920, 1080),
    };

    for (final entry in viewports.entries) {
      testWidgets('renders MetadataLanguageSelectorSheet on ${entry.key} without overflow', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => MetadataLanguageSelectorSheet.show(context),
                    child: Text('Open ${entry.key}'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open ${entry.key}'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Idioma de Metadatos & Sinopsis'), findsOneWidget);

        // Close sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
      });
    }
  });
}
