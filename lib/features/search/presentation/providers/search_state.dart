import 'package:flutter/foundation.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../domain/entities/search_result_item.dart';

enum SearchStatus { initial, loading, success, error }

@immutable
class SearchState {
  final String query;
  final SearchStatus status;
  final List<SearchResultItem> results;
  final List<ChannelEntity> matchedChannels;
  final List<MediaEntity> matchedVod;
  final String? errorMessage;
  final int sequenceId;

  const SearchState({
    this.query = '',
    this.status = SearchStatus.initial,
    this.results = const [],
    this.matchedChannels = const [],
    this.matchedVod = const [],
    this.errorMessage,
    this.sequenceId = 0,
  });

  bool get isLoading => status == SearchStatus.loading;
  bool get isEmpty => query.trim().isEmpty;
  int get totalMatches => matchedChannels.length + matchedVod.length;

  SearchState copyWith({
    String? query,
    SearchStatus? status,
    List<SearchResultItem>? results,
    List<ChannelEntity>? matchedChannels,
    List<MediaEntity>? matchedVod,
    String? errorMessage,
    int? sequenceId,
  }) {
    return SearchState(
      query: query ?? this.query,
      status: status ?? this.status,
      results: results ?? this.results,
      matchedChannels: matchedChannels ?? this.matchedChannels,
      matchedVod: matchedVod ?? this.matchedVod,
      errorMessage: errorMessage,
      sequenceId: sequenceId ?? this.sequenceId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchState &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          status == other.status &&
          listEquals(results, other.results) &&
          listEquals(matchedChannels, other.matchedChannels) &&
          listEquals(matchedVod, other.matchedVod) &&
          sequenceId == other.sequenceId;

  @override
  int get hashCode =>
      query.hashCode ^
      status.hashCode ^
      results.hashCode ^
      matchedChannels.hashCode ^
      matchedVod.hashCode ^
      sequenceId.hashCode;
}
