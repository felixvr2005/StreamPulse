import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/vod/data/datasources/vod_remote_config_local_datasource.dart';
import 'package:iptv_stream_app/features/vod/data/models/vod_remote_config_model.dart';
import 'package:iptv_stream_app/features/vod/data/services/ad_shield_engine.dart';
import 'package:iptv_stream_app/features/vod/data/services/vod_remote_config_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/vod_remote_config.dart';

class MockDio extends Mock implements Dio {}

class MockVodRemoteConfigLocalDataSource extends Mock
    implements VodRemoteConfigLocalDataSource {}

class MockIsar extends Mock implements Isar {}
class MockVodRemoteConfigCollection extends Mock implements IsarCollection<VodRemoteConfigModel> {}

void main() {
  setUpAll(() {
    registerFallbackValue(VodRemoteConfig.defaults());
    registerFallbackValue(VodRemoteConfigModel());
  });

  late MockDio mockDio;
  late MockVodRemoteConfigLocalDataSource mockLocalDataSource;
  late AdShieldEngine adShieldEngine;
  late VodRemoteConfigService configService;

  setUp(() {
    mockDio = MockDio();
    mockLocalDataSource = MockVodRemoteConfigLocalDataSource();
    adShieldEngine = AdShieldEngine();
    configService = VodRemoteConfigService(
      dio: mockDio,
      localDataSource: mockLocalDataSource,
      adShieldEngine: adShieldEngine,
      configUrl: 'https://config.example.com/vod_config.json',
    );
  });

  final remoteJson = {
    'version': 2,
    'updatedAt': '2026-11-22T08:00:00.000Z',
    'servers': [
      {
        'name': 'Updated VidLink Pro V2',
        'shortName': 'VidLink Pro',
        'movieUrlTemplate': 'https://v2.vidlink.pro/movie/{imdb}',
        'tvUrlTemplate': 'https://v2.vidlink.pro/tv/{imdb}/{season}/{episode}',
        'priority': 900,
        'enabled': true,
      },
      {
        'name': 'Repaired AutoEmbed Fast',
        'shortName': 'AutoEmbed Fast',
        'movieUrlTemplate': 'https://fast.autoembed.cc/movie/{imdb}',
        'tvUrlTemplate': 'https://fast.autoembed.cc/tv/{imdb}/{season}/{episode}',
        'priority': 800,
        'enabled': true,
      },
    ],
    'adShieldBlockedDomains': [
      'new-aggressive-adnetwork.com',
      'tracker-malicious.io',
    ],
  };

  group('VodRemoteConfigService - 3-Tier Fallback Hierarchy', () {
    test('Tier 1: Successfully loads network JSON, caches to local storage, and injects AdShield rules', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            'https://config.example.com/vod_config.json',
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: 'https://config.example.com/vod_config.json'),
            statusCode: 200,
            data: remoteJson,
          ));

      when(() => mockLocalDataSource.saveConfig(any())).thenAnswer((_) async {});

      final config = await configService.fetchConfig();

      expect(config.version, 2);
      expect(config.servers.length, 2);
      expect(config.servers.first.name, 'Updated VidLink Pro V2');
      expect(config.servers.first.priority, 900);
      verify(() => mockLocalDataSource.saveConfig(any())).called(1);

      // Verify AdShield rules injection
      expect(adShieldEngine.isBlockedDomain('new-aggressive-adnetwork.com'), isTrue);
      expect(adShieldEngine.isBlockedDomain('tracker-malicious.io'), isTrue);
    });

    test('Tier 2: Network failure falls back to cached local Isar configuration', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            any(),
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://config.example.com/vod_config.json'),
        type: DioExceptionType.connectionError,
        error: 'No internet connection',
      ));

      final cachedConfig = VodRemoteConfig(
        version: 1,
        updatedAt: DateTime(2026, 11, 20),
        servers: const [
          VodServerConfig(
            name: 'Isar Cached VidPrime',
            shortName: 'VidPrime',
            movieUrlTemplate: 'https://vidprime.top/movie/{imdb}',
            tvUrlTemplate: 'https://vidprime.top/tv/{imdb}/{season}/{episode}',
            priority: 450,
            enabled: true,
          ),
        ],
        adShieldBlockedDomains: const ['cached-ad-domain.org'],
      );

      when(() => mockLocalDataSource.loadCachedConfig()).thenAnswer((_) async => cachedConfig);

      final config = await configService.fetchConfig();

      expect(config.version, 1);
      expect(config.servers.first.name, 'Isar Cached VidPrime');
      verify(() => mockLocalDataSource.loadCachedConfig()).called(1);
      expect(adShieldEngine.isBlockedDomain('cached-ad-domain.org'), isTrue);
    });

    test('Tier 3: Network failure and empty cache falls back gracefully to bundled default servers', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            any(),
            options: any(named: 'options'),
          )).thenThrow(DioException(
        requestOptions: RequestOptions(path: 'https://config.example.com/vod_config.json'),
        type: DioExceptionType.connectionTimeout,
      ));

      when(() => mockLocalDataSource.loadCachedConfig()).thenAnswer((_) async => null);

      final config = await configService.fetchConfig();

      expect(config.servers, isNotEmpty);
      expect(config.servers.length, greaterThanOrEqualTo(5));
      final names = config.servers.map((s) => s.shortName).toList();
      expect(names, containsAll(['Embed69 ESP', 'UnlimPlay ES', 'AutoEmbed Fast', 'VidSrc', 'VidPrime']));
    });
  });

  group('VodRemoteConfigService - AdShield Engine Dynamic Rules Injection', () {
    test('dynamically registers and filters newly blocked domains from remote config payload', () async {
      const testDomain = 'newly-discovered-redirector.net';
      expect(adShieldEngine.isBlockedDomain(testDomain), isFalse);

      final payload = {
        'version': 3,
        'updatedAt': '2026-11-22T09:00:00.000Z',
        'servers': [],
        'adShieldBlockedDomains': [testDomain],
      };

      when(() => mockDio.get<Map<String, dynamic>>(any(), options: any(named: 'options')))
          .thenAnswer((_) async => Response(
                requestOptions: RequestOptions(path: 'path'),
                statusCode: 200,
                data: payload,
              ));
      when(() => mockLocalDataSource.saveConfig(any())).thenAnswer((_) async {});

      await configService.fetchConfig();

      expect(adShieldEngine.isBlockedDomain(testDomain), isTrue);
    });

    test('VodRemoteConfig and VodServerConfig serialize and deserialize symmetrically', () {
      final config = VodRemoteConfig.defaults();
      final json = config.toJson();
      final reconstructed = VodRemoteConfig.fromJson(json);

      expect(reconstructed.version, config.version);
      expect(reconstructed.servers.length, config.servers.length);
      expect(reconstructed.adShieldBlockedDomains, config.adShieldBlockedDomains);
      expect(config.hashCode, isNotNull);
      expect(config.servers.first.hashCode, isNotNull);
      expect(config.servers.first == config.servers.last, isFalse);
    });

    test('VodRemoteConfigInMemoryLocalDataSource saves and loads cached config', () async {
      const memoryDs = VodRemoteConfigInMemoryLocalDataSource();
      expect(await memoryDs.loadCachedConfig(), isNull);

      final config = VodRemoteConfig.defaults();
      await memoryDs.saveConfig(config);

      final loaded = await memoryDs.loadCachedConfig();
      expect(loaded, isNotNull);
      expect(loaded!.version, config.version);
    });

    test('VodRemoteConfigIsarLocalDataSource handles null isar safely', () async {
      const isarDs = VodRemoteConfigIsarLocalDataSource(isar: null);
      expect(await isarDs.loadCachedConfig(), isNull);
      await isarDs.saveConfig(VodRemoteConfig.defaults());
    });

    test('VodRemoteConfigModel holds schema fields reliably', () {
      final now = DateTime(2026, 11, 22);
      final model = VodRemoteConfigModel()
        ..id = 1
        ..jsonRaw = jsonEncode(remoteJson)
        ..cachedAt = now;

      expect(model.id, 1);
      expect(model.jsonRaw, contains('VidLink Pro'));
      expect(model.cachedAt, now);
    });
  });
}
