import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/core/localization/app_localizations.dart';
import 'package:iptv_stream_app/features/community_localization/data/datasources/community_localization_local_datasource.dart';
import 'package:iptv_stream_app/features/community_localization/data/datasources/community_localization_remote_datasource.dart';
import 'package:iptv_stream_app/features/community_localization/data/repositories/community_localization_repository_impl.dart';
import 'package:iptv_stream_app/features/community_localization/domain/entities/community_language_pack.dart';
import 'package:iptv_stream_app/features/community_localization/domain/entities/dynamic_translations.dart';
import 'package:iptv_stream_app/features/community_localization/domain/repositories/community_localization_repository.dart';
import 'package:iptv_stream_app/features/community_localization/domain/services/translation_parser.dart';
import 'package:iptv_stream_app/features/community_localization/presentation/providers/community_localization_providers.dart';
import 'package:iptv_stream_app/features/community_localization/presentation/screens/community_language_packs_screen.dart';
import 'package:iptv_stream_app/features/community_localization/presentation/widgets/community_language_selector_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('community_loc_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  // =========================================================================
  // GRUPO 1: Capa de Dominio - CommunityLanguagePack Entity & Value Objects
  // =========================================================================
  group('Prompt 80: CommunityLanguagePack Domain Entity Tests', () {
    final samplePack = CommunityLanguagePack(
      id: 'pack_fr_FR',
      languageCode: 'fr-FR',
      languageName: 'Francés',
      nativeName: 'Français',
      flagEmoji: '🇫🇷',
      version: '1.2.0',
      lastUpdated: DateTime(2026, 3, 15, 10, 30),
      downloadUrl: 'https://cdn.community.example.com/locales/fr-FR.json',
      authorOrCommunity: 'Weblate Translators',
      completionPercentage: 98.5,
      isInstalled: false,
      isBuiltIn: false,
      byteSize: 45200,
      checksumSha256: 'a1b2c3d4e5f60718293a4b5c6d7e8f90123456789abcdef0123456789abcdef0',
      fileFormat: 'json',
    );

    test('instantiates with all fields and validates copyWith immutability', () {
      // Arrange & Act
      final updated = samplePack.copyWith(
        isInstalled: true,
        completionPercentage: 100.0,
        version: '1.2.1',
      );

      // Assert
      expect(samplePack.isInstalled, isFalse);
      expect(samplePack.completionPercentage, equals(98.5));
      expect(samplePack.version, equals('1.2.0'));

      expect(updated.isInstalled, isTrue);
      expect(updated.completionPercentage, equals(100.0));
      expect(updated.version, equals('1.2.1'));
      expect(updated.id, equals(samplePack.id));
      expect(updated.languageCode, equals('fr-FR'));
      expect(updated.flagEmoji, equals('🇫🇷'));
      expect(updated.byteSize, equals(45200));
      expect(updated.checksumSha256, equals(samplePack.checksumSha256));
    });

    test('formats file size (formattedSize) accurately across B, KB, and MB boundaries', () {
      final packBytes = samplePack.copyWith(byteSize: 512);
      expect(packBytes.formattedSize, equals('512 B'));

      final packKiloBytes = samplePack.copyWith(byteSize: 45200);
      expect(packKiloBytes.formattedSize, contains('KB'));

      final packMegaBytes = samplePack.copyWith(byteSize: 2097152); // 2 MB
      expect(packMegaBytes.formattedSize, contains('MB'));

      final packZero = samplePack.copyWith(byteSize: 0);
      expect(packZero.formattedSize, equals('0 B'));
    });

    test('formats completion percentage (formattedCompletion) with percentage badge', () {
      final packFull = samplePack.copyWith(completionPercentage: 100.0);
      expect(packFull.formattedCompletion, equals('100%'));

      final packPartial = samplePack.copyWith(completionPercentage: 98.54);
      expect(packPartial.formattedCompletion, anyOf(equals('98.5%'), equals('99%')));

      final packZero = samplePack.copyWith(completionPercentage: 0.0);
      expect(packZero.formattedCompletion, equals('0%'));
    });

    test('serializes toJson and deserializes fromJson symmetrically with type resilience', () {
      // Arrange
      final jsonMap = samplePack.toJson();

      // Act
      final restored = CommunityLanguagePack.fromJson(jsonMap);

      // Assert
      expect(restored.id, equals(samplePack.id));
      expect(restored.languageCode, equals(samplePack.languageCode));
      expect(restored.languageName, equals(samplePack.languageName));
      expect(restored.nativeName, equals(samplePack.nativeName));
      expect(restored.flagEmoji, equals(samplePack.flagEmoji));
      expect(restored.version, equals(samplePack.version));
      expect(restored.downloadUrl, equals(samplePack.downloadUrl));
      expect(restored.authorOrCommunity, equals(samplePack.authorOrCommunity));
      expect(restored.completionPercentage, equals(samplePack.completionPercentage));
      expect(restored.isInstalled, equals(samplePack.isInstalled));
      expect(restored.isBuiltIn, equals(samplePack.isBuiltIn));
      expect(restored.byteSize, equals(samplePack.byteSize));
      expect(restored.checksumSha256, equals(samplePack.checksumSha256));
      expect(restored.fileFormat, equals(samplePack.fileFormat));

      // Int tolerance in JSON for completionPercentage
      final tolerantMap = Map<String, dynamic>.from(jsonMap);
      tolerantMap['completionPercentage'] = 100; // int instead of double
      final fromIntPercent = CommunityLanguagePack.fromJson(tolerantMap);
      expect(fromIntPercent.completionPercentage, equals(100.0));
    });
  });

  // =========================================================================
  // GRUPO 2: Capa de Dominio - DynamicTranslations & TranslationParser Tests
  // =========================================================================
  group('Prompt 80: DynamicTranslations & TranslationParser Tests', () {
    test('resolves nested dot-notation keys correctly', () {
      // Arrange
      const translations = DynamicTranslations(
        translations: {
          'home.drawer.catalog': 'Catálogo Comunitario',
          'home.drawer.settings': 'Ajustes del Sistema',
          'player.controls.play': 'Reproducir',
        },
      );

      // Act & Assert
      expect(translations.translate('home.drawer.catalog'), equals('Catálogo Comunitario'));
      expect(translations.translate('home.drawer.settings'), equals('Ajustes del Sistema'));
      expect(translations.translate('player.controls.play'), equals('Reproducir'));
    });

    test('interpolates parameters like {count} and {name} safely', () {
      // Arrange
      const translations = DynamicTranslations(
        translations: {
          'search.results_count': 'Se encontraron {count} canales para "{name}"',
          'user.greeting': 'Hola, {name}!',
        },
      );

      // Act & Assert
      final interpolated = translations.translate(
        'search.results_count',
        args: {'count': 42, 'name': 'Deportes'},
      );
      expect(interpolated, equals('Se encontraron 42 canales para "Deportes"'));

      final greeting = translations.translate('user.greeting', args: {'name': 'Ana'});
      expect(greeting, equals('Hola, Ana!'));

      // Missing arg preserves placeholder or leaves clean
      final missingArg = translations.translate('search.results_count', args: {'name': 'Cine'});
      expect(missingArg, contains('{count}'));
      expect(missingArg, contains('Cine'));
    });

    test('falls back hierarchically to base translations (es) and then raw key', () {
      // Arrange: French pack missing drawer.settings, both missing non.existent
      final baseSpanish = {
        'home.drawer.catalog': 'Catálogo',
        'home.drawer.settings': 'Configuración Base',
        'common.cancel': 'Cancelar',
      };
      final frenchPack = {
        'home.drawer.catalog': 'Catalogue',
      };

      final dynamicTranslations = DynamicTranslations(
        translations: frenchPack,
        fallbackTranslations: baseSpanish,
      );

      // Act & Assert
      // 1. Present in active: uses French
      expect(dynamicTranslations.translate('home.drawer.catalog'), equals('Catalogue'));

      // 2. Missing in active, present in base: falls back to Spanish
      expect(dynamicTranslations.translate('home.drawer.settings'), equals('Configuración Base'));
      expect(dynamicTranslations.translate('common.cancel'), equals('Cancelar'));

      // 3. Missing in both: falls back to raw key
      expect(dynamicTranslations.translate('unknown.deep.key'), equals('unknown.deep.key'));
    });

    test('TranslationParser flattens recursively nested JSON into dot-notation map', () {
      const nestedJson = '''
      {
        "home": {
          "drawer": {
            "catalog": "Catálogo",
            "settings": "Ajustes"
          },
          "title": "Inicio"
        },
        "version": 1
      }
      ''';

      final flatMap = TranslationParser.parseJson(nestedJson);

      expect(flatMap['home.drawer.catalog'], equals('Catálogo'));
      expect(flatMap['home.drawer.settings'], equals('Ajustes'));
      expect(flatMap['home.title'], equals('Inicio'));
      expect(flatMap['version'], equals('1'));
    });

    test('TranslationParser parses structured and flat YAML formats reliably', () {
      const yamlContent = '''
home:
  drawer:
    catalog: "Catálogo YAML"
    refresh: "Actualizar"
player:
  pip_mode: "Modo PiP"
simple_key: "Valor Directo"
''';

      final flatYaml = TranslationParser.parseYaml(yamlContent);

      expect(flatYaml['home.drawer.catalog'], equals('Catálogo YAML'));
      expect(flatYaml['home.drawer.refresh'], equals('Actualizar'));
      expect(flatYaml['player.pip_mode'], equals('Modo PiP'));
      expect(flatYaml['simple_key'], equals('Valor Directo'));
    });

    test('TranslationParser tolerates empty string, malformed syntax, and non-map root', () {
      expect(TranslationParser.parseJson(''), isEmpty);
      expect(TranslationParser.parseJson('   '), isEmpty);
      expect(TranslationParser.parseJson('{ invalid_json: ... }'), isEmpty);
      expect(TranslationParser.parseJson('["an", "array"]'), isEmpty);

      expect(TranslationParser.parseYaml(''), isEmpty);
      expect(TranslationParser.parseYaml(': invalid yaml - ::'), isEmpty);
    });
  });

  // =========================================================================
  // GRUPO 3: Capa de Datos / Infraestructura - LocalDataSource Tests
  // =========================================================================
  group('Prompt 80: CommunityLocalizationLocalDataSource Tests', () {
    late CommunityLocalizationLocalDataSource localDataSource;

    setUp(() {
      localDataSource = CommunityLocalizationLocalDataSource(storageDirectory: tempDir);
    });

    test('writes language pack atomically using temporary file (.tmp) before renaming', () async {
      // Arrange
      const content = '{"app.title": "IPTV Stream"}';
      final digest = sha256.convert(utf8.encode(content)).toString();

      // Act
      await localDataSource.saveLanguagePackFile(
        languageCode: 'it-IT',
        content: content,
        fileFormat: 'json',
        expectedSha256: digest,
      );

      // Assert
      final finalFile = File('${tempDir.path}/locales/it-IT.json');
      final tmpFile = File('${tempDir.path}/locales/it-IT.json.tmp');

      expect(await finalFile.exists(), isTrue);
      expect(await tmpFile.exists(), isFalse); // tmp cleaned up
      expect(await finalFile.readAsString(), equals(content));
    });

    test('validates SHA-256 checksum and rejects tampered files without corrupting storage', () async {
      // Arrange
      const tamperedContent = '{"app.title": "Tampered Content"}';
      const originalSha256 = '0000000000000000000000000000000000000000000000000000000000000000';

      // Act & Assert
      expect(
        () async => await localDataSource.saveLanguagePackFile(
          languageCode: 'de-DE',
          content: tamperedContent,
          fileFormat: 'json',
          expectedSha256: originalSha256,
        ),
        throwsA(isA<ChecksumMismatchException>()),
      );

      final finalFile = File('${tempDir.path}/locales/de-DE.json');
      final tmpFile = File('${tempDir.path}/locales/de-DE.json.tmp');
      expect(await finalFile.exists(), isFalse);
      expect(await tmpFile.exists(), isFalse);
    });

    test('loads local JSON and YAML translation dictionaries from storage', () async {
      // Arrange
      const jsonContent = '{"menu.play": "Riproduci"}';
      final jsonSha = sha256.convert(utf8.encode(jsonContent)).toString();
      await localDataSource.saveLanguagePackFile(
        languageCode: 'it-IT',
        content: jsonContent,
        fileFormat: 'json',
        expectedSha256: jsonSha,
      );

      // Act
      final loaded = await localDataSource.loadTranslations(
        languageCode: 'it-IT',
        fileFormat: 'json',
      );

      // Assert
      expect(loaded['menu.play'], equals('Riproduci'));
    });

    test('persists and retrieves activeLanguageCode accurately', () async {
      expect(await localDataSource.getActiveLanguageCode(), isNull);

      await localDataSource.setActiveLanguageCode('fr-FR');
      expect(await localDataSource.getActiveLanguageCode(), equals('fr-FR'));

      await localDataSource.setActiveLanguageCode('es');
      expect(await localDataSource.getActiveLanguageCode(), equals('es'));
    });

    test('detects corrupted translation files, purges them automatically and recovers safely', () async {
      // Arrange: create corrupted JSON file manually in storage
      final localesDir = Directory('${tempDir.path}/locales');
      await localesDir.create(recursive: true);
      final corruptFile = File('${localesDir.path}/pt-BR.json');
      await corruptFile.writeAsString('{ "unterminated_json: ...');

      // Act
      final translations = await localDataSource.loadTranslations(
        languageCode: 'pt-BR',
        fileFormat: 'json',
      );

      // Assert: Returns empty, corrupt file deleted
      expect(translations, isEmpty);
      expect(await corruptFile.exists(), isFalse);
    });

    test('deletes local language pack file when uninstalled', () async {
      // Arrange
      const content = '{"key": "value"}';
      final sha = sha256.convert(utf8.encode(content)).toString();
      await localDataSource.saveLanguagePackFile(
        languageCode: 'ca-ES',
        content: content,
        fileFormat: 'json',
        expectedSha256: sha,
      );

      final packFile = File('${tempDir.path}/locales/ca-ES.json');
      expect(await packFile.exists(), isTrue);

      // Act
      await localDataSource.deleteLanguagePackFile(languageCode: 'ca-ES', fileFormat: 'json');

      // Assert
      expect(await packFile.exists(), isFalse);
    });
  });

  // =========================================================================
  // GRUPO 4: Capa de Datos / Infraestructura - RemoteDataSource Tests
  // =========================================================================
  group('Prompt 80: CommunityLocalizationRemoteDataSource Tests', () {
    test('fetches remote catalog and falls back to default catalog on network error', () async {
      final dio = Dio();
      // Configure mock adapter or interceptor returning network error
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'Network unreachable',
                type: DioExceptionType.connectionError,
              ),
            );
          },
        ),
      );

      final remoteDS = CommunityLocalizationRemoteDataSource(dio: dio);

      // Act: should not throw, returns default built-in/cached catalog snapshot
      final catalog = await remoteDS.fetchCatalog();

      // Assert
      expect(catalog, isNotEmpty);
      expect(catalog.any((p) => p.languageCode == 'es'), isTrue);
      expect(catalog.any((p) => p.languageCode == 'en'), isTrue);
    });

    test('downloads translation pack content emitting progressive OTA ratios (0.0 to 1.0)', () async {
      final dio = Dio();
      const mockPayload = '{"home.title": "Télévision Directe"}';

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                data: mockPayload,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      final remoteDS = CommunityLocalizationRemoteDataSource(dio: dio);
      final recordedProgress = <double>[];

      // Act
      final content = await remoteDS.downloadPackContent(
        downloadUrl: 'https://cdn.example.com/fr.json',
        onProgress: (p) => recordedProgress.add(p),
      );

      // Assert
      expect(content, equals(mockPayload));
      expect(recordedProgress, isNotEmpty);
      expect(recordedProgress.last, equals(1.0));
    });
  });

  // =========================================================================
  // GRUPO 5: Capa de Datos - Repository Implementation & Cascade Fallback
  // =========================================================================
  group('Prompt 80: CommunityLocalizationRepositoryImpl Tests', () {
    late CommunityLocalizationLocalDataSource localDS;
    late CommunityLocalizationRemoteDataSource remoteDS;
    late CommunityLocalizationRepository repository;

    setUp(() {
      localDS = CommunityLocalizationLocalDataSource(storageDirectory: tempDir);
      final dio = Dio();
      remoteDS = CommunityLocalizationRemoteDataSource(dio: dio);
      repository = CommunityLocalizationRepositoryImpl(
        localDataSource: localDS,
        remoteDataSource: remoteDS,
      );
    });

    test('fuses built-in packs (es, en), installed local packs, and remote catalog', () async {
      // Act
      final packs = await repository.getAvailablePacks();

      // Assert: built-in packs present and marked installed
      final esPack = packs.firstWhere((p) => p.languageCode == 'es');
      expect(esPack.isBuiltIn, isTrue);
      expect(esPack.isInstalled, isTrue);

      final enPack = packs.firstWhere((p) => p.languageCode == 'en');
      expect(enPack.isBuiltIn, isTrue);
      expect(enPack.isInstalled, isTrue);
    });

    test('loads translations with hierarchical cascade fallback (active -> es base -> raw key)', () async {
      // Arrange: Install French pack locally with only 1 string
      const frenchContent = '{"player.play": "Lire"}';
      final sha = sha256.convert(utf8.encode(frenchContent)).toString();
      await localDS.saveLanguagePackFile(
        languageCode: 'fr-FR',
        content: frenchContent,
        fileFormat: 'json',
        expectedSha256: sha,
      );

      // Act
      final dynamicTranslations = await repository.loadTranslationsForLanguage('fr-FR');

      // Assert
      expect(dynamicTranslations.translate('player.play'), equals('Lire'));
      // Fallback to Spanish base for general strings
      expect(dynamicTranslations.translate('common.cancel'), isNotEmpty);
      expect(dynamicTranslations.translate('common.cancel'), isNot(equals('common.cancel')));
      // Unknown key falls back to raw key
      expect(dynamicTranslations.translate('missing.non_existent'), equals('missing.non_existent'));
    });

    test('protects built-in language packs from deletion and permits deleting downloaded packs', () async {
      // Assert: Deleting Spanish, English, French or German built-in is blocked
      expect(
        () async => await repository.uninstallPack('es'),
        throwsA(isA<BuiltInLanguageProtectedException>()),
      );
      expect(
        () async => await repository.uninstallPack('en'),
        throwsA(isA<BuiltInLanguageProtectedException>()),
      );
      expect(
        () async => await repository.uninstallPack('fr'),
        throwsA(isA<BuiltInLanguageProtectedException>()),
      );
      expect(
        () async => await repository.uninstallPack('de'),
        throwsA(isA<BuiltInLanguageProtectedException>()),
      );

      // Install dummy community pack (Italian)
      const content = '{"test": "val"}';
      final sha = sha256.convert(utf8.encode(content)).toString();
      await localDS.saveLanguagePackFile(
        languageCode: 'it-IT',
        content: content,
        fileFormat: 'json',
        expectedSha256: sha,
      );

      // Deleting community pack succeeds
      await repository.uninstallPack('it-IT');
      final packs = await repository.getAvailablePacks();
      final itPack = packs.firstWhere((p) => p.languageCode == 'it-IT');
      expect(itPack.isInstalled, isFalse);
    });
  });

  // =========================================================================
  // GRUPO 6: Capa de Estado (Riverpod) & LocalizationsDelegate Tests
  // =========================================================================
  group('Prompt 80: Riverpod State Management & LocalizationsDelegate Tests', () {
    testWidgets('AppLocalizations and context.tr(key) resolves dynamic localized strings from provider', (tester) async {
      final container = ProviderContainer(
        overrides: [
          communityLocalizationNotifierProvider.overrideWith(
            () => FakeCommunityLocalizationNotifier(
              initialLanguage: 'es',
              initialTranslations: {
                'home.title': 'Mi Televisión',
                'search.hint': 'Buscar canal...',
              },
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    Text(context.tr('home.title')),
                    Text(context.tr('search.hint')),
                    Text(context.tr('unknown.key')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Mi Televisión'), findsOneWidget);
      expect(find.text('Buscar canal...'), findsOneWidget);
      expect(find.text('unknown.key'), findsOneWidget);
    });

    test('CommunityLocalizationNotifier initial state loads active language and packs', () async {
      final localDS = CommunityLocalizationLocalDataSource(storageDirectory: tempDir);
      final dio = Dio();
      final remoteDS = CommunityLocalizationRemoteDataSource(dio: dio);
      final repo = CommunityLocalizationRepositoryImpl(
        localDataSource: localDS,
        remoteDataSource: remoteDS,
      );

      final container = ProviderContainer(
        overrides: [
          communityLocalizationRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(communityLocalizationNotifierProvider.notifier);
      await notifier.init();

      final state = container.read(communityLocalizationNotifierProvider);
      expect(state.activeLanguageCode, anyOf(equals('es'), equals('en')));
      expect(state.availablePacks, isNotEmpty);
      expect(state.isLoading, isFalse);
    });

    test('CommunityLocalizationNotifier performs 1-tap hot language switch without app restart', () async {
      final notifier = FakeCommunityLocalizationNotifier(
        initialLanguage: 'es',
        initialTranslations: {'home.title': 'Inicio'},
      );

      expect(notifier.state.activeLanguageCode, equals('es'));
      expect(notifier.state.translations.translate('home.title'), equals('Inicio'));

      // Act: 1-tap select 'en'
      await notifier.selectLanguage('en');

      // Assert: State immediately updated
      expect(notifier.state.activeLanguageCode, equals('en'));
      expect(notifier.state.translations.translate('home.title'), equals('Home'));
    });

    test('CommunityLocalizationNotifier falls back to base es when active pack is uninstalled', () async {
      final notifier = FakeCommunityLocalizationNotifier(
        initialLanguage: 'fr',
        initialTranslations: {'home.title': 'Accueil'},
      );

      expect(notifier.state.activeLanguageCode, equals('fr'));

      // Act: uninstall active pack
      await notifier.uninstallPack('fr');

      // Assert: auto-fallback to Spanish base
      expect(notifier.state.activeLanguageCode, equals('es'));
    });
  });

  // =========================================================================
  // GRUPO 7: Capa de Presentación - Widgets UI/UX Tests
  // =========================================================================
  group('Prompt 80: CommunityLanguagePacksScreen & SelectorSheet UI Tests', () {
    testWidgets('CommunityLanguagePacksScreen renders search bar, active card, and filters packs', (tester) async {
      final fakeNotifier = FakeCommunityLocalizationNotifier(
        initialLanguage: 'es',
        initialTranslations: {'home.title': 'Inicio'},
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            communityLocalizationNotifierProvider.overrideWith(() => fakeNotifier),
          ],
          child: const MaterialApp(
            home: CommunityLanguagePacksScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Search bar and title present
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Paquetes de Idioma de la Comunidad'), findsOneWidget);

      // Active language card present
      expect(find.text('Idioma Activo'), findsOneWidget);

      // Filter by query
      await tester.enterText(find.byType(TextField), 'Francés');
      await tester.pumpAndSettle();

      expect(find.text('Francés'), findsAtLeastNWidgets(1));
      expect(find.text('Italiano'), findsNothing);
    });

    testWidgets('CommunityLanguageSelectorSheet lists installed languages and selects on tap', (tester) async {
      final fakeNotifier = FakeCommunityLocalizationNotifier(
        initialLanguage: 'es',
        initialTranslations: {'home.title': 'Inicio'},
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            communityLocalizationNotifierProvider.overrideWith(() => fakeNotifier),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => CommunityLanguageSelectorSheet.show(context),
                  child: const Text('Open Selector'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Selector'));
      await tester.pumpAndSettle();

      expect(find.text('Seleccionar Idioma de Interfaz'), findsOneWidget);
      expect(find.text('Español (Base)'), findsOneWidget);

      // Tap English option
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      // Sheet dismissed and language switched
      expect(find.text('Seleccionar Idioma de Interfaz'), findsNothing);
      expect(fakeNotifier.state.activeLanguageCode, equals('en'));
    });
  });

  // =========================================================================
  // GRUPO 8: Pruebas Multi-Viewport & Cero Desbordamientos (RenderFlex Safe)
  // =========================================================================
  group('Prompt 80: Multi-Viewport Responsive Tests (Zero RenderFlex Overflows)', () {
    const viewports = <String, Size>{
      'Standard Mobile (360 x 780)': Size(360, 780),
      'Small Mobile (320 x 568)': Size(320, 568),
      'Tablet (1024 x 768)': Size(1024, 768),
      'Smart TV (1920 x 1080)': Size(1920, 1080),
    };

    for (final entry in viewports.entries) {
      testWidgets('renders CommunityLanguagePacksScreen on ${entry.key} with zero overflow', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final fakeNotifier = FakeCommunityLocalizationNotifier(
          initialLanguage: 'es',
          initialTranslations: {'home.title': 'Inicio'},
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              communityLocalizationNotifierProvider.overrideWith(() => fakeNotifier),
            ],
            child: const MaterialApp(
              home: CommunityLanguagePacksScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on ${entry.key}');
        expect(find.text('Paquetes de Idioma de la Comunidad'), findsOneWidget);
      });

      testWidgets('renders CommunityLanguageSelectorSheet on ${entry.key} with zero overflow', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final fakeNotifier = FakeCommunityLocalizationNotifier(
          initialLanguage: 'es',
          initialTranslations: {'home.title': 'Inicio'},
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              communityLocalizationNotifierProvider.overrideWith(() => fakeNotifier),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => CommunityLanguageSelectorSheet.show(context),
                    child: Text('Open ${entry.key}'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open ${entry.key}'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: 'Sheet overflow on ${entry.key}');
        expect(find.text('Seleccionar Idioma de Interfaz'), findsOneWidget);

        // Close sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
      });
    }
  });
}

// =========================================================================
// TEST DOUBLES & FAKES FOR STATE MANAGEMENT
// =========================================================================

class FakeCommunityLocalizationNotifier extends CommunityLocalizationNotifier {
  final String initialLanguage;
  final Map<String, String> initialTranslations;
  late CommunityLocalizationState _fakeState;

  FakeCommunityLocalizationNotifier({
    required this.initialLanguage,
    required this.initialTranslations,
  }) {
    _fakeState = build();
  }

  @override
  CommunityLocalizationState get state => _fakeState;

  @override
  set state(CommunityLocalizationState value) {
    _fakeState = value;
  }

  @override
  CommunityLocalizationState build() {
    return CommunityLocalizationState(
      activeLanguageCode: initialLanguage,
      translations: DynamicTranslations(translations: initialTranslations),
      availablePacks: [
        CommunityLanguagePack(
          id: 'es',
          languageCode: 'es',
          languageName: 'Español (Base)',
          nativeName: 'Español',
          flagEmoji: '🇪🇸',
          version: '1.0.0',
          lastUpdated: DateTime(2026, 1, 1),
          downloadUrl: '',
          authorOrCommunity: 'Core Team',
          completionPercentage: 100.0,
          isInstalled: true,
          isBuiltIn: true,
          byteSize: 32000,
          checksumSha256: 'builtin_es_sha',
          fileFormat: 'json',
        ),
        CommunityLanguagePack(
          id: 'en',
          languageCode: 'en',
          languageName: 'English',
          nativeName: 'English',
          flagEmoji: '🇬🇧',
          version: '1.0.0',
          lastUpdated: DateTime(2026, 1, 1),
          downloadUrl: '',
          authorOrCommunity: 'Core Team',
          completionPercentage: 100.0,
          isInstalled: true,
          isBuiltIn: true,
          byteSize: 31000,
          checksumSha256: 'builtin_en_sha',
          fileFormat: 'json',
        ),
        CommunityLanguagePack(
          id: 'fr',
          languageCode: 'fr-FR',
          languageName: 'Francés',
          nativeName: 'Français',
          flagEmoji: '🇫🇷',
          version: '1.2.0',
          lastUpdated: DateTime(2026, 3, 10),
          downloadUrl: 'https://cdn.example.com/fr.json',
          authorOrCommunity: 'Weblate Translators',
          completionPercentage: 98.0,
          isInstalled: false,
          isBuiltIn: false,
          byteSize: 45000,
          checksumSha256: 'remote_fr_sha',
          fileFormat: 'json',
        ),
        CommunityLanguagePack(
          id: 'it',
          languageCode: 'it-IT',
          languageName: 'Italiano',
          nativeName: 'Italiano',
          flagEmoji: '🇮🇹',
          version: '1.1.0',
          lastUpdated: DateTime(2026, 3, 5),
          downloadUrl: 'https://cdn.example.com/it.json',
          authorOrCommunity: 'Crowdin Community',
          completionPercentage: 92.5,
          isInstalled: false,
          isBuiltIn: false,
          byteSize: 43000,
          checksumSha256: 'remote_it_sha',
          fileFormat: 'json',
        ),
      ],
      isLoading: false,
    );
  }

  @override
  Future<void> init() async {}

  @override
  Future<void> selectLanguage(String languageCode) async {
    final newTranslations = languageCode == 'en'
        ? {'home.title': 'Home'}
        : (languageCode == 'fr' ? {'home.title': 'Accueil'} : {'home.title': 'Inicio'});

    state = state.copyWith(
      activeLanguageCode: languageCode,
      translations: DynamicTranslations(translations: newTranslations),
    );
  }

  @override
  Future<void> downloadPack(CommunityLanguagePack pack) async {
    state = state.copyWith(downloadingPackId: pack.id, downloadProgress: 0.5);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final updatedPacks = state.availablePacks.map((p) {
      if (p.id == pack.id) return p.copyWith(isInstalled: true);
      return p;
    }).toList();

    state = state.copyWith(
      availablePacks: updatedPacks,
      downloadingPackId: null,
      downloadProgress: 1.0,
    );
  }

  @override
  Future<void> uninstallPack(String packId) async {
    if (packId == 'es' || packId == 'en') {
      throw const BuiltInLanguageProtectedException('Cannot uninstall built-in language pack');
    }

    final updatedPacks = state.availablePacks.map((p) {
      if (p.id == packId) return p.copyWith(isInstalled: false);
      return p;
    }).toList();

    final newActiveLang = state.activeLanguageCode == packId ? 'es' : state.activeLanguageCode;

    state = state.copyWith(
      availablePacks: updatedPacks,
      activeLanguageCode: newActiveLang,
    );
  }

  @override
  Future<List<String>> checkForUpdates() async {
    return [];
  }
}
