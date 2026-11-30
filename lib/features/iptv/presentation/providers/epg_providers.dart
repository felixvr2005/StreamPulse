import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/isar_service.dart';
import '../../data/datasources/channel_categorizer.dart';
import '../../data/datasources/local/epg_isar_local_data_source.dart';
import '../../data/datasources/local/epg_local_data_source.dart';
import '../../data/repositories/epg_repository_impl.dart';
import '../../domain/entities/channel_entity.dart';
import '../../domain/entities/epg_programme_entity.dart';
import '../../domain/repositories/epg_repository.dart';
import '../../domain/services/epg_smart_matcher_service.dart';
import 'iptv_providers.dart';

/// Proveedor del repositorio EPG con iptvDioProvider e Isar inyectados
final epgRepositoryProvider = Provider<EpgRepository>((ref) {
  final dio = ref.watch(iptvDioProvider);
  EpgLocalDataSource? localDataSource;
  try {
    final isar = ref.watch(isarProvider);
    localDataSource = EpgIsarLocalDataSource(isar: isar);
  } catch (_) {}
  return EpgRepositoryImpl(dio: dio, localDataSource: localDataSource);
});

/// URL o ruta local de la guía EPG XMLTV
class CurrentEpgSourceNotifier extends Notifier<String> {
  @override
  String build() {
    return 'https://raw.githubusercontent.com/davidmuma/EPG_dobleM/master/guiatv_light.xml.gz';
  }

  void updateSource(String newSource) {
    state = newSource;
  }
}

final currentEpgSourceProvider =
    NotifierProvider<CurrentEpgSourceNotifier, String>(
  CurrentEpgSourceNotifier.new,
);

/// Descarga y parsea la lista de programas EPG (en Web se omite el XMLTV masivo de 5.5MB para evitar congelar el hilo JS único)
final epgProgrammesProvider =
    FutureProvider.autoDispose<List<EpgProgrammeEntity>>((ref) async {
  if (kIsWeb) return const [];

  final repository = ref.watch(epgRepositoryProvider);
  final source = ref.watch(currentEpgSourceProvider);

  if (source.isEmpty) return [];

  if (source.startsWith('http://') || source.startsWith('https://')) {
    return await repository.loadEpgFromUrl(source);
  } else {
    return await repository.loadEpgFromFile(source);
  }
});

/// Mapea los programas por ID de canal de la guía
final epgByChannelMapProvider =
    Provider.autoDispose<AsyncValue<Map<String, List<EpgProgrammeEntity>>>>(
        (ref) {
  final programmesAsync = ref.watch(epgProgrammesProvider);
  final repository = ref.watch(epgRepositoryProvider);

  return programmesAsync
      .whenData((programmes) => repository.groupByChannel(programmes));
});

List<ChannelEntity> _matchAllChannelsInIsolate(_EpgMatchArgs args) {
  const matcher = EpgSmartMatcherService();
  return matcher.matchAllChannels(
    channels: args.channels,
    epgByChannelId: args.epgMap,
    currentTime: args.currentTime,
  );
}

class _EpgMatchArgs {
  final List<ChannelEntity> channels;
  final Map<String, List<EpgProgrammeEntity>> epgMap;
  final DateTime currentTime;

  const _EpgMatchArgs({
    required this.channels,
    required this.epgMap,
    required this.currentTime,
  });
}

/// Cruza los canales M3U con los datos de EPG en segundo plano (Isolate) para evitar congelar la UI
final enrichedChannelsProvider =
    FutureProvider.autoDispose<List<ChannelEntity>>((ref) async {
  final channels = await ref.watch(iptvChannelsProvider.future);
  final epgMapAsync = ref.watch(epgByChannelMapProvider);

  final epgMap = epgMapAsync.asData?.value ?? {};
  if (epgMap.isEmpty) return channels;

  return compute(
    _matchAllChannelsInIsolate,
    _EpgMatchArgs(
      channels: channels,
      epgMap: epgMap,
      currentTime: DateTime.now(),
    ),
  );
});

/// Canales enriquecidos con EPG agrupados y ordenados por categorías complementarias (Prompts 5 y 11)
final enrichedGroupedChannelsProvider =
    Provider.autoDispose<AsyncValue<Map<String, List<ChannelEntity>>>>((ref) {
  final channelsAsync = ref.watch(enrichedChannelsProvider);

  return channelsAsync.whenData((channels) {
    return ChannelCategorizer.groupAndSort(channels);
  });
});

/// Eventos deportivos que se están disputando EN ESTE MOMENTO (Fútbol, F1, MotoGP, etc.)
final liveSportsEventsProvider =
    Provider.autoDispose<AsyncValue<List<ChannelEntity>>>((ref) {
  final channelsAsync = ref.watch(enrichedChannelsProvider);

  return channelsAsync.whenData((channels) {
    return channels.where((channel) {
      final current = channel.currentProgramme;
      if (current == null) return false;

      final isSportsCategory =
          channel.category.toLowerCase().contains('deport') ||
              channel.category.toLowerCase().contains('sport') ||
              (current.category?.toLowerCase().contains('deport') ?? false) ||
              (current.category?.toLowerCase().contains('sport') ?? false);

      final isLiveSportsKeyword = current.title.toLowerCase().contains('gp') ||
          current.title.toLowerCase().contains('f1') ||
          current.title.toLowerCase().contains('motogp') ||
          current.title.toLowerCase().contains('vs') ||
          current.title.toLowerCase().contains('liga') ||
          current.title.toLowerCase().contains('champions');

      return current.isLiveNow && (isSportsCategory || isLiveSportsKeyword);
    }).toList();
  });
});
