import 'package:flutter/foundation.dart';
import '../../domain/entities/search_result_item.dart';
import 'search_state.dart';

enum SearchTab { all, vod, channels, epg, sports }

@immutable
class UnifiedSearchState {
  final String query;
  final SearchTab selectedTab;
  final SearchStatus status;
  final List<SearchResultItem> allResults;
  final List<SearchResultItem> vodResults;
  final List<SearchResultItem> channelResults;
  final List<SearchResultItem> epgResults;
  final List<SearchResultItem> sportsResults;
  final String? errorMessage;
  final int sequenceId;

  const UnifiedSearchState({
    this.query = '',
    this.selectedTab = SearchTab.all,
    this.status = SearchStatus.initial,
    this.allResults = const [],
    this.vodResults = const [],
    this.channelResults = const [],
    this.epgResults = const [],
    this.sportsResults = const [],
    this.errorMessage,
    this.sequenceId = 0,
  });

  List<SearchResultItem> get currentTabResults {
    switch (selectedTab) {
      case SearchTab.all:
        return allResults;
      case SearchTab.vod:
        return vodResults;
      case SearchTab.channels:
        return channelResults;
      case SearchTab.epg:
        return epgResults;
      case SearchTab.sports:
        return sportsResults;
    }
  }

  bool get isLoading => status == SearchStatus.loading;
  bool get isEmpty => query.trim().isEmpty;
  int get totalMatches => allResults.length;

  UnifiedSearchState copyWith({
    String? query,
    SearchTab? selectedTab,
    SearchStatus? status,
    List<SearchResultItem>? allResults,
    List<SearchResultItem>? vodResults,
    List<SearchResultItem>? channelResults,
    List<SearchResultItem>? epgResults,
    List<SearchResultItem>? sportsResults,
    String? errorMessage,
    int? sequenceId,
  }) {
    return UnifiedSearchState(
      query: query ?? this.query,
      selectedTab: selectedTab ?? this.selectedTab,
      status: status ?? this.status,
      allResults: allResults ?? this.allResults,
      vodResults: vodResults ?? this.vodResults,
      channelResults: channelResults ?? this.channelResults,
      epgResults: epgResults ?? this.epgResults,
      sportsResults: sportsResults ?? this.sportsResults,
      errorMessage: errorMessage,
      sequenceId: sequenceId ?? this.sequenceId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnifiedSearchState &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          selectedTab == other.selectedTab &&
          status == other.status &&
          listEquals(allResults, other.allResults) &&
          listEquals(vodResults, other.vodResults) &&
          listEquals(channelResults, other.channelResults) &&
          listEquals(epgResults, other.epgResults) &&
          listEquals(sportsResults, other.sportsResults) &&
          sequenceId == other.sequenceId;

  @override
  int get hashCode => Object.hash(
        query,
        selectedTab,
        status,
        Object.hashAll(allResults),
        sequenceId,
      );
}
