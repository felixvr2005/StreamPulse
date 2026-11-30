import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/sync/data/adapters/vod_catalog_adapter.dart';
import 'package:iptv_stream_app/features/sync/data/adapters/cinema_catalog_adapter.dart';
import 'package:iptv_stream_app/features/sync/data/adapters/iptv_epg_catalog_adapter.dart';
import 'package:iptv_stream_app/features/sync/data/adapters/sports_dazn_catalog_adapter.dart';
import 'package:iptv_stream_app/features/sync/domain/services/catalog_registry.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_sync_cursor.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_remote_config.dart';
import 'package:iptv_stream_app/features/vod/data/services/platform_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/data/services/cinema_catalog_service.dart';
import 'package:iptv_stream_app/features/iptv/domain/repositories/iptv_repository.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/cinema_release_status.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

class MockPlatformCatalogService extends Mock implements PlatformCatalogService {}
class MockCinemaCatalogService extends Mock implements CinemaCatalogService {}
class MockIptvRepository extends Mock implements IptvRepository {}

void main() {
  late MockPlatformCatalogService mockVodService;
  late MockCinemaCatalogService mockCinemaService;
  late MockIptvRepository mockIptvRepo;

  setUpAll(() {
    registerFallbackValue(PlatformBadge.netflix);
  });

  setUp(() {
    mockVodService = MockPlatformCatalogService();
    mockCinemaService = MockCinemaCatalogService();
    mockIptvRepo = MockIptvRepository();
  });

  group('VodCatalogAdapter', () {
    test('fetches next page and advances cursor', () async {
      final adapter = VodCatalogAdapter(
        service: mockVodService,
        platform: PlatformBadge.netflix,
      );

      const items = [
        MediaEntity(id: 'v-1', title: 'Stranger Things', platform: PlatformBadge.netflix),
      ];

      when(() => mockVodService.fetchPlatformBatch(
            platform: PlatformBadge.netflix,
            isMovie: any(named: 'isMovie'),
            startPage: 2,
            pageCount: any(named: 'pageCount'),
          )).thenAnswer((_) async => items);

      const cursor = CatalogSyncCursor(
        platformId: 'netflix',
        currentPage: 1,
        totalPages: 10,
        totalItemsSynced: 20,
      );

      final result = await adapter.fetchNextPage(cursor);

      expect(result.isSuccess, isTrue);
      expect(result.items.length, 1);
      expect(result.updatedCursor?.currentPage, 2);
      expect(result.updatedCursor?.totalItemsSynced, 21);
    });

    test('returns failure result gracefully on service error', () async {
      final adapter = VodCatalogAdapter(
        service: mockVodService,
        platform: PlatformBadge.primeVideo,
      );

      when(() => mockVodService.fetchPlatformBatch(
            platform: any(named: 'platform'),
            isMovie: any(named: 'isMovie'),
            startPage: any(named: 'startPage'),
            pageCount: any(named: 'pageCount'),
          )).thenThrow(Exception('TMDB Down'));

      const cursor = CatalogSyncCursor(platformId: 'prime_video');
      final result = await adapter.fetchNextPage(cursor);

      expect(result.isSuccess, isFalse);
      expect(result.errorMessage, contains('TMDB Down'));
    });
  });

  group('CinemaCatalogAdapter', () {
    test('fullRefresh fetches now playing and upcoming movies converted to MediaEntity', () async {
      final adapter = CinemaCatalogAdapter(service: mockCinemaService);

      final cinemaMovies = [
        const CinemaMovie(
          id: 'c-1',
          title: 'Avatar 3',
          status: CinemaReleaseStatus.inTheaters,
        ),
      ];

      when(() => mockCinemaService.fetchNowPlaying(page: 1))
          .thenAnswer((_) async => cinemaMovies);
      when(() => mockCinemaService.fetchUpcoming(page: 1))
          .thenAnswer((_) async => []);

      final result = await adapter.fullRefresh();

      expect(result.isSuccess, isTrue);
      expect(result.items.length, 1);
      expect(result.items.first.title, 'Avatar 3');
      expect(result.updatedCursor?.platformId, 'cinema');
    });
  });

  group('IptvEpgCatalogAdapter', () {
    test('fullRefresh loads channels and maps to MediaEntity', () async {
      final adapter = IptvEpgCatalogAdapter(
        repository: mockIptvRepo,
        sourceUrl: 'https://example.com/playlist.m3u',
      );

      final channels = [
        const ChannelEntity(
          id: 'ch-1',
          name: 'La 1 UHD',
          urlStream: 'https://stream.example/la1.m3u8',
          category: 'Nacionales',
        ),
      ];

      when(() => mockIptvRepo.loadFromUrl('https://example.com/playlist.m3u', forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => channels);

      final result = await adapter.fullRefresh();

      expect(result.isSuccess, isTrue);
      expect(result.items.length, 1);
      expect(result.items.first.id, 'ch-1');
      expect(result.items.first.title, 'La 1 UHD');
    });
  });

  group('SportsDaznCatalogAdapter', () {
    test('fullRefresh loads DAZN static/remote catalog events', () async {
      final adapter = SportsDaznCatalogAdapter();

      final result = await adapter.fullRefresh();

      expect(result.isSuccess, isTrue);
      expect(result.items.isNotEmpty, isTrue);
      expect(result.updatedCursor?.platformId, 'dazn');
    });
  });

  group('CatalogRegistry', () {
    test('filters enabled adapters by RemoteConfig and sorts by priority', () {
      final vod1 = VodCatalogAdapter(service: mockVodService, platform: PlatformBadge.netflix);
      final cinema = CinemaCatalogAdapter(service: mockCinemaService);
      final dazn = SportsDaznCatalogAdapter();

      final registry = CatalogRegistry(adapters: [cinema, vod1, dazn]);

      const config = CatalogRemoteConfig(
        enabledPlatforms: ['cinema', 'netflix'],
      );

      final enabled = registry.getEnabledAdapters(config);

      expect(enabled.length, 2);
      expect(enabled.map((a) => a.platformId), containsAll(['cinema', 'netflix']));
      expect(enabled.first.priority <= enabled.last.priority, isTrue);
    });
  });
}
