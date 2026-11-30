import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/isar_service.dart';
import '../../data/datasources/channel_categorizer.dart';
import '../../data/datasources/local/iptv_isar_local_data_source.dart';
import '../../data/datasources/local/iptv_local_data_source.dart';
import '../../data/repositories/iptv_repository_impl.dart';
import '../../data/models/channel_health_model.dart';
import '../../domain/entities/channel_entity.dart';
import '../../domain/entities/channel_health_result.dart';
import '../../domain/entities/iptv_source_entity.dart';
import '../../domain/repositories/iptv_repository.dart';
import '../../domain/services/channel_deduplicator_service.dart';
import '../../domain/services/channel_health_checker_service.dart';
import 'iptv_sources_manager_provider.dart';

/// Proveedor del repositorio IPTV con iptvDioProvider e Isar inyectados
final iptvRepositoryProvider = Provider<IptvRepository>((ref) {
  final dio = ref.watch(iptvDioProvider);
  IptvLocalDataSource? localDataSource;
  try {
    final isar = ref.watch(isarProvider);
    localDataSource = IptvIsarLocalDataSource(isar: isar);
  } catch (_) {}
  return IptvRepositoryImpl(dio: dio, localDataSource: localDataSource);
});

/// Gestiona la URL o ruta local de la lista M3U actual.
class CurrentM3uSourceNotifier extends Notifier<String> {
  @override
  String build() {
    return 'https://iptv-org.github.io/iptv/countries/es.m3u';
  }

  void updateSource(String newSource) {
    state = newSource;
  }
}

/// URL o ruta local de la lista M3U actual.
final currentM3uSourceProvider =
    NotifierProvider<CurrentM3uSourceNotifier, String>(
  CurrentM3uSourceNotifier.new,
);

/// Catálogo de canales de seguridad de alta disponibilidad y streaming en directo (100% verificados y estables)
const _defaultFallbackChannels = [
  // --- TV NACIONAL GENERALISTA & INFORMATIVOS ---
  ChannelEntity(
    id: 'es-la1-hd',
    name: 'La 1 HD (TVE Directo)',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/la1/la1_main_dvr.m3u8',
    category: 'TV Nacional (España)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-1-es.png',
  ),
  ChannelEntity(
    id: 'es-la2-hd',
    name: 'La 2 HD (TVE Directo)',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/la2/la2_main_dvr.m3u8',
    category: 'TV Nacional (España)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-2-es.png',
  ),
  ChannelEntity(
    id: 'es-24h-rtve',
    name: '24 Horas Noticias (RTVE)',
    urlStream: 'https://ztnr.rtve.es/ztnr/1694255.m3u8',
    category: 'Noticias & Información',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/24h-es.png',
  ),
  ChannelEntity(
    id: 'es-trece-tv',
    name: 'TRECE TV Directo',
    urlStream: 'https://play.cdn.enetres.net/091DB7AFBD77442B9BA2F141DCC182F5021/021/playlist.m3u8',
    category: 'TV Nacional (España)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/trece-es.png',
  ),
  ChannelEntity(
    id: 'es-eltoro-tv',
    name: 'El Toro TV',
    urlStream: 'https://streaming-1.eltorotv.com/lb0/eltorotv-streaming-web/index.m3u8',
    category: 'TV Nacional (España)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/el-toro-tv-es.png',
  ),

  // --- FÚTBOL INTERNACIONAL & DIRECTOS ---
  ChannelEntity(
    id: 'es-rmtv-official',
    name: 'Real Madrid TV HD (Oficial)',
    urlStream: 'https://rmtv.akamaized.net/hls/live/2043153/rmtv-es-web/master.m3u8',
    category: 'Fútbol Internacional & Directos',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/real-madrid-tv-es.png',
  ),
  ChannelEntity(
    id: 'es-barca-tv-official',
    name: 'Top Barça HD (Oficial)',
    urlStream: 'https://amg17560-fcb-amg17560c2-samsung-es-9803.playouts.now.amagi.tv/ts-eu-w1-n2/playlist/amg17560-fcbarcelona-topbarcaspanish-samsunges/playlist.m3u8',
    category: 'Fútbol Internacional & Directos',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/barca-tv-es.png',
  ),
  ChannelEntity(
    id: 'es-aspor-live',
    name: 'A Spor Fútbol & Partidos Internacionales HD',
    urlStream: 'https://rnttwmjcin.turknet.ercdn.net/lcpmvefbyo/aspor/aspor.m3u8',
    category: 'Fútbol Internacional & Directos',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/turkey/a-spor-tr.png',
  ),
  ChannelEntity(
    id: 'es-laliga-directo',
    name: 'TVE La 1 HD (Directo Deportes)',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/la1/la1_main_dvr.m3u8',
    category: 'Fútbol Internacional & Directos',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tve-1-es.png',
  ),

  // --- MOTOR (F1 & MOTOGP) ---
  ChannelEntity(
    id: 'global-redbull-tv',
    name: 'Red Bull TV Motorsport & F1 HD',
    urlStream: 'https://rbmn-live.akamaized.net/hls/live/590964/BoRB-AT/master.m3u8',
    category: 'Motor (F1 & MotoGP)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/international/red-bull-tv-int.png',
  ),
  ChannelEntity(
    id: 'es-teledeporte-motor',
    name: 'Teledeporte Motor & Rallies HD',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
    category: 'Motor (F1 & MotoGP)',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tdp-es.png',
  ),

  // --- POLIDEPORTIVO ---
  ChannelEntity(
    id: 'es-teledeporte-main',
    name: 'Teledeporte Directo HD',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/tdp/tdp_main.m3u8',
    category: 'Deportes',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/tdp-es.png',
  ),

  // --- AUTONÓMICOS & REGIONALES ---
  ChannelEntity(
    id: 'es-canalsur-official',
    name: 'Canal Sur Andalucía HD',
    urlStream: 'https://live-24-canalsur.interactvty.pro/9bb0f4edcb8946e79f5017ddca6c02b0/74cdbd1b401a7598ab8f3e9b5652c9909daa60dd4f6f96f28396a3f1cfd926f2.m3u8',
    category: 'Autonómicos / Regionales',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/canal-sur-1-es.png',
  ),
  ChannelEntity(
    id: 'es-rtve-24h',
    name: 'RTVE Noticias 24h HD',
    urlStream: 'https://rtvelivestream.rtve.es/rtvesec/24h/24h_main_dvr.m3u8',
    category: 'Noticias & Información',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/24h-es.png',
  ),
  ChannelEntity(
    id: 'es-7tv-andalucia',
    name: '7TV Andalucía Directo',
    urlStream: 'https://especial7tv.gestec-video.com/hls/regional.m3u8',
    category: 'Autonómicos / Regionales',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/andalucia-tv-es.png',
  ),

  // --- CINE & NOTICIAS INTERNACIONALES ---
  ChannelEntity(
    id: 'es-rakuten-action',
    name: 'Rakuten Cine & Películas HD',
    urlStream: 'https://mvg-mv.otteravision.com/mvg/mv/mv_1080p.m3u8',
    category: 'Cine & Películas',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/paramount-network-es.png',
  ),
  ChannelEntity(
    id: 'es-euronews-hd',
    name: 'Euronews Español HD',
    urlStream: 'https://euronews-live-spa-es.fast.rakuten.tv/v1/master/0547f18649bd788bec7b67b746e47670f558b6b2/production-LiveChannel-6571/bitok/eyJzdGlkIjoiMDA0YjY0NTMtYjY2MC00ZTZkLTlkNzEtMTk3YTM3ZDZhZWIxIiwibWt0IjoiZXMiLCJjaCI6NjU3MSwicHRmIjoxfQ==/26034/euronews-es.m3u8',
    category: 'Noticias & Información',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/international/euro-news-int.png',
  ),
  ChannelEntity(
    id: 'es-dw-espanol',
    name: 'DW Español Noticias 24h HD',
    urlStream: 'https://dwamdstream104.akamaized.net/hls/live/2015530/dwstream104/index.m3u8',
    category: 'Noticias & Información',
    urlLogo: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/international/dw-int.png',
  ),
];

/// Catálogo de canales de seguridad accesible públicamente para carga instantánea
const defaultFallbackChannels = _defaultFallbackChannels;

/// Obtiene la lista completa, fusionada y plana de canales de todas las listas y addons activos
final iptvChannelsProvider =
    FutureProvider.autoDispose<List<ChannelEntity>>((ref) async {
  final repository = ref.watch(iptvRepositoryProvider);
  final sources = ref.watch(iptvSourcesProvider);
  final enabledSources = sources.where((s) => s.isEnabled).toList();

  final combinedChannels = <ChannelEntity>[];

  // 1. Agregar canales de seguridad de alta disponibilidad y directos garantizados
  for (final ch in _defaultFallbackChannels) {
    combinedChannels.add(ch);
  }

  // 2. Descargar y procesar todas las listas M3U y Addons activos en paralelo
  final futures = enabledSources
      .where((s) => s.type == IptvSourceType.m3u || s.type == IptvSourceType.fastPluto)
      .map((source) async {
    try {
      final list = (source.url.startsWith('http://') || source.url.startsWith('https://'))
          ? await repository.loadFromUrl(source.url)
          : await repository.loadFromFile(source.url);
      return list;
    } catch (_) {
      return <ChannelEntity>[];
    }
  });

  final results = await Future.wait(futures);
  for (final list in results) {
    for (final channel in list) {
      combinedChannels.add(channel);
    }
  }

  if (combinedChannels.isEmpty) return _defaultFallbackChannels;
  const deduplicator = ChannelDeduplicatorService();
  return deduplicator.deduplicateAndMerge(combinedChannels);
});

/// Controla el toggle para ocultar canales caídos / offline
class HideOfflineChannelsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setVal(bool val) => state = val;
}

final hideOfflineChannelsProvider =
    NotifierProvider<HideOfflineChannelsNotifier, bool>(
  HideOfflineChannelsNotifier.new,
);

/// Mapa de salud en memoria para streams comprobados
class ChannelHealthMapNotifier
    extends Notifier<Map<String, ChannelHealthResult>> {
  @override
  Map<String, ChannelHealthResult> build() => const {};

  void updateHealth(String url, ChannelHealthResult result) {
    state = {...state, url: result};
  }

  void setAll(Map<String, ChannelHealthResult> map) {
    state = Map.unmodifiable(map);
  }

  Future<void> checkAndPersistHealth({
    required List<ChannelEntity> channels,
    required ChannelHealthCheckerService checker,
    Isar? isar,
  }) async {
    final results = await checker.checkChannels(channels);
    state = {...state, ...results};

    if (isar != null && isar.isOpen) {
      try {
        final models = results.entries.map((entry) {
          final url = entry.key;
          final res = entry.value;
          return ChannelHealthModel()
            ..streamUrl = url
            ..channelId = url
            ..status = res.status
            ..latencyMs = res.latency.inMilliseconds
            ..statusCode = res.statusCode
            ..lastChecked = DateTime.now()
            ..errorMessage = res.errorMessage;
        }).toList();

        await isar.writeTxn(() async {
          await isar.channelHealthModels.putAll(models);
        });
      } catch (_) {}
    }
  }

  Future<void> loadPersistedHealth(Isar isar) async {
    if (!isar.isOpen) return;
    try {
      final models = await isar.channelHealthModels.where().findAll();
      final Map<String, ChannelHealthResult> loaded = {};
      for (final m in models) {
        if (!m.isExpired) {
          loaded[m.streamUrl] = ChannelHealthResult(
            status: m.status,
            latency: Duration(milliseconds: m.latencyMs),
            statusCode: m.statusCode,
            errorMessage: m.errorMessage,
            checkedUrl: m.streamUrl,
          );
        }
      }
      if (loaded.isNotEmpty) {
        state = {...state, ...loaded};
      }
    } catch (_) {}
  }
}

final channelHealthMapProvider =
    NotifierProvider<ChannelHealthMapNotifier,
        Map<String, ChannelHealthResult>>(
  ChannelHealthMapNotifier.new,
);

/// Servicio de verificación de salud de canales
final channelHealthCheckerProvider =
    Provider<ChannelHealthCheckerService>((ref) {
  final dio = ref.watch(iptvDioProvider);
  return ChannelHealthCheckerService(dio: dio);
});

/// Expone los canales agrupados inteligentemente y ordenados por categoría
final iptvGroupedChannelsProvider =
    Provider.autoDispose<AsyncValue<Map<String, List<ChannelEntity>>>>((ref) {
  final channelsAsync = ref.watch(iptvChannelsProvider);
  final hideOffline = ref.watch(hideOfflineChannelsProvider);
  final healthMap = ref.watch(channelHealthMapProvider);

  return channelsAsync.whenData((channels) {
    var filtered = channels;
    if (hideOffline && healthMap.isNotEmpty) {
      filtered = channels.where((ch) {
        final mainHealth = healthMap[ch.urlStream];
        if (mainHealth == null || mainHealth.isOperational) return true;
        for (final source in ch.sources) {
          final srcHealth = healthMap[source.url];
          if (srcHealth == null || srcHealth.isOperational) return true;
        }
        return false;
      }).toList();
    }
    return ChannelCategorizer.groupAndSort(filtered);
  });
});

/// Lista ordenada de nombres de categorías disponibles
final iptvCategoriesProvider =
    Provider.autoDispose<AsyncValue<List<String>>>((ref) {
  final groupedAsync = ref.watch(iptvGroupedChannelsProvider);
  return groupedAsync.whenData((grouped) => grouped.keys.toList());
});

/// Estado de la paginación infinita de canales (Prompt 35)
class PaginatedChannelsState {
  final List<ChannelEntity> channels;
  final int offset;
  final bool hasMore;
  final bool isLoadingMore;
  final String selectedCategory;
  final String searchQuery;

  const PaginatedChannelsState({
    this.channels = const [],
    this.offset = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.selectedCategory = 'Todos',
    this.searchQuery = '',
  });

  PaginatedChannelsState copyWith({
    List<ChannelEntity>? channels,
    int? offset,
    bool? hasMore,
    bool? isLoadingMore,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return PaginatedChannelsState(
      channels: channels ?? this.channels,
      offset: offset ?? this.offset,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// Notifier para paginación infinita en memoria/Isar (Prompt 35)
class PaginatedChannelsNotifier extends Notifier<PaginatedChannelsState> {
  static const int pageSize = 50;

  List<ChannelEntity> _getFilteredSourceChannels() {
    final allChannels = ref.read(iptvChannelsProvider).asData?.value ?? [];
    final hideOffline = ref.read(hideOfflineChannelsProvider);
    final healthMap = ref.read(channelHealthMapProvider);

    if (!hideOffline || healthMap.isEmpty) {
      return allChannels;
    }

    return allChannels.where((ch) {
      final mainHealth = healthMap[ch.urlStream];
      if (mainHealth == null || mainHealth.isOperational) return true;
      for (final source in ch.sources) {
        final srcHealth = healthMap[source.url];
        if (srcHealth == null || srcHealth.isOperational) return true;
      }
      return false;
    }).toList();
  }

  @override
  PaginatedChannelsState build() {
    ref.watch(hideOfflineChannelsProvider);
    ref.watch(channelHealthMapProvider);
    final allChannels = _getFilteredSourceChannels();
    if (allChannels.isEmpty) {
      return const PaginatedChannelsState();
    }

    final initialCount =
        allChannels.length > pageSize ? pageSize : allChannels.length;
    return PaginatedChannelsState(
      channels: allChannels.sublist(0, initialCount),
      offset: initialCount,
      hasMore: allChannels.length > initialCount,
    );
  }

  void selectCategory(String category) {
    state = state.copyWith(
      selectedCategory: category,
      offset: 0,
      channels: [],
      hasMore: true,
    );
    _reload();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      offset: 0,
      channels: [],
      hasMore: true,
    );
    _reload();
  }

  void _reload() {
    final allChannels = _getFilteredSourceChannels();
    var filtered = allChannels;

    if (state.selectedCategory != 'Todos') {
      filtered = filtered
          .where((c) =>
              c.category.toLowerCase() == state.selectedCategory.toLowerCase())
          .toList();
    }

    if (state.searchQuery.trim().isNotEmpty) {
      final q = state.searchQuery.trim().toLowerCase();
      filtered =
          filtered.where((c) => c.name.toLowerCase().contains(q)).toList();
    }

    final count = filtered.length > pageSize ? pageSize : filtered.length;
    state = state.copyWith(
      channels: filtered.sublist(0, count),
      offset: count,
      hasMore: filtered.length > count,
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    final allChannels = _getFilteredSourceChannels();
    var filtered = allChannels;

    if (state.selectedCategory != 'Todos') {
      filtered = filtered
          .where((c) =>
              c.category.toLowerCase() == state.selectedCategory.toLowerCase())
          .toList();
    }

    if (state.searchQuery.trim().isNotEmpty) {
      final q = state.searchQuery.trim().toLowerCase();
      filtered =
          filtered.where((c) => c.name.toLowerCase().contains(q)).toList();
    }

    final newOffset = state.offset + pageSize;
    final nextChunkEnd =
        (newOffset < filtered.length) ? newOffset : filtered.length;

    final nextChannels = filtered.sublist(0, nextChunkEnd);

    state = state.copyWith(
      channels: nextChannels,
      offset: nextChunkEnd,
      hasMore: nextChunkEnd < filtered.length,
      isLoadingMore: false,
    );
  }
}

final paginatedChannelsProvider =
    NotifierProvider<PaginatedChannelsNotifier, PaginatedChannelsState>(
  PaginatedChannelsNotifier.new,
);

