import '../../../dazn/data/datasources/dazn_static_catalog_data.dart';
import '../../../dazn/domain/entities/dazn_channel.dart';
import '../../../dazn/domain/entities/dazn_event.dart';
import '../../../dazn/domain/entities/dazn_vod_item.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../domain/adapters/catalog_source_adapter.dart';
import '../../domain/entities/catalog_sync_cursor.dart';
import '../../domain/entities/catalog_sync_result.dart';

/// Adaptador para eventos deportivos en directo y VOD de DAZN.
class SportsDaznCatalogAdapter extends CatalogSourceAdapter {
  SportsDaznCatalogAdapter();

  @override
  String get platformId => 'dazn';

  @override
  String get displayName => 'Eventos DAZN y Deportes';

  @override
  Duration get defaultTtl => const Duration(hours: 2);

  @override
  int get priority => 8;

  @override
  bool get requiresWifiForDeepExpansion => false;

  @override
  Future<CatalogSyncResult> fetchDelta(CatalogSyncCursor cursor) async {
    return fullRefresh();
  }

  @override
  Future<CatalogSyncResult> fetchNextPage(CatalogSyncCursor cursor) async {
    return fullRefresh();
  }

  @override
  Future<CatalogSyncResult> fullRefresh() async {
    try {
      final events = DaznStaticCatalogData.defaultEvents;
      final vodItems = DaznStaticCatalogData.defaultVodItems;
      final channels = DaznStaticCatalogData.defaultChannels;

      final items = <MediaEntity>[
        ...events.map(_eventToMediaEntity),
        ...vodItems.map(_vodToMediaEntity),
        ...channels.map(_channelToMediaEntity),
      ];

      final updatedCursor = CatalogSyncCursor(
        platformId: platformId,
        currentPage: 1,
        totalPages: 1,
        hasMore: false,
        totalItemsSynced: items.length,
        lastSyncedAt: DateTime.now().toUtc(),
      );

      return CatalogSyncResult.success(
        platformId: platformId,
        items: items,
        updatedCursor: updatedCursor,
      );
    } catch (e) {
      return CatalogSyncResult.failure(
        platformId: platformId,
        errorMessage: 'Fallo al sincronizar catálogo DAZN: $e',
      );
    }
  }

  MediaEntity _eventToMediaEntity(DaznEvent event) {
    return MediaEntity(
      id: event.id,
      title: '${event.competition}: ${event.title}',
      overview: event.subtitle ?? 'Inicio: ${event.startTime.toLocal()}',
      posterUrl: event.thumbnailUrl ?? event.bannerUrl,
      backdropUrl: event.bannerUrl,
      genre: event.category.displayName,
      type: MediaType.movie,
      platform: PlatformBadge.general,
      releaseYear: event.startTime.year,
    );
  }

  MediaEntity _vodToMediaEntity(DaznVodItem vod) {
    return MediaEntity(
      id: vod.id,
      title: vod.title,
      overview: vod.description,
      posterUrl: vod.thumbnailUrl,
      backdropUrl: vod.thumbnailUrl,
      genre: vod.category.displayName,
      rating: vod.rating,
      streamUrl: vod.streamUrl,
      type: MediaType.movie,
      platform: PlatformBadge.general,
      releaseYear: vod.releaseDate?.year,
    );
  }

  MediaEntity _channelToMediaEntity(DaznChannel channel) {
    return MediaEntity(
      id: channel.id,
      title: channel.name,
      overview: 'Canal Oficial ${channel.callsign}',
      posterUrl: channel.logoUrl,
      backdropUrl: channel.logoUrl,
      logoUrl: channel.logoUrl,
      streamUrl: channel.streamUrl,
      genre: channel.category?.displayName ?? 'Deportes',
      type: MediaType.movie,
      platform: PlatformBadge.general,
    );
  }
}
