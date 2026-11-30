import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/dazn_static_catalog_data.dart';
import '../../domain/entities/dazn_category.dart';
import '../../domain/entities/dazn_channel.dart';
import '../../domain/entities/dazn_event.dart';
import '../../domain/entities/dazn_vod_item.dart';
import '../../domain/services/dazn_stream_resolver.dart';
import 'dazn_hub_state.dart';

final daznStreamResolverProvider = Provider<DaznStreamResolver>((ref) {
  return const DaznStreamResolver();
});

class DaznHubNotifier extends Notifier<DaznHubState> {
  final List<DaznChannel>? initialChannels;
  final List<DaznEvent>? initialEvents;
  final List<DaznVodItem>? initialVodItems;

  DaznHubNotifier({
    this.initialChannels,
    this.initialEvents,
    this.initialVodItems,
  });

  @override
  DaznHubState build() {
    return DaznHubState(
      channels: initialChannels ?? DaznStaticCatalogData.defaultChannels,
      events: initialEvents ?? DaznStaticCatalogData.defaultEvents,
      vodItems: initialVodItems ?? DaznStaticCatalogData.defaultVodItems,
    );
  }

  void setCategory(DaznCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void toggleOnlyLive([bool? value]) {
    state = state.copyWith(onlyLive: value ?? !state.onlyLive);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void loadCatalog({
    List<DaznChannel>? channels,
    List<DaznEvent>? events,
    List<DaznVodItem>? vodItems,
  }) {
    state = state.copyWith(
      channels: channels ?? state.channels,
      events: events ?? state.events,
      vodItems: vodItems ?? state.vodItems,
    );
  }
}

final daznHubNotifierProvider =
    NotifierProvider<DaznHubNotifier, DaznHubState>(DaznHubNotifier.new);
