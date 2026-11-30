import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/domain/repositories/iptv_repository.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../domain/adapters/catalog_source_adapter.dart';
import '../../domain/entities/catalog_sync_cursor.dart';
import '../../domain/entities/catalog_sync_result.dart';
import '../isolates/catalog_normalization_isolate.dart';

/// Adaptador para canales de televisión en directo (IPTV M3U) y programación EPG.
class IptvEpgCatalogAdapter extends CatalogSourceAdapter {
  final IptvRepository repository;
  final String sourceUrl;

  IptvEpgCatalogAdapter({
    required this.repository,
    this.sourceUrl = 'https://iptv-org.github.io/iptv/countries/es.m3u',
  });

  @override
  String get platformId => 'iptv';

  @override
  String get displayName => 'Canales IPTV y EPG';

  @override
  Duration get defaultTtl => const Duration(hours: 12);

  @override
  int get priority => 20;

  @override
  bool get requiresWifiForDeepExpansion => true;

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
      final channels = await repository.loadFromUrl(
        sourceUrl,
        forceRefresh: true,
      );

      final mappedItems = channels.map(_channelToMediaEntity).toList();
      final items = await CatalogNormalizationIsolate.process(
        mappedItems.map((e) => e.toJson()).toList(),
      );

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
        errorMessage: 'Fallo al sincronizar canales IPTV: $e',
      );
    }
  }

  MediaEntity _channelToMediaEntity(ChannelEntity channel) {
    return MediaEntity(
      id: channel.id,
      title: channel.name,
      overview: channel.currentProgramme?.title != null
          ? 'Ahora: ${channel.currentProgramme!.title}'
          : 'Canal en vivo: ${channel.category}',
      posterUrl: channel.urlLogo,
      backdropUrl: channel.urlLogo,
      genre: channel.category,
      type: MediaType.movie,
      platform: PlatformBadge.general,
      rating: 0.0,
      streamUrl: channel.urlStream,
    );
  }
}
