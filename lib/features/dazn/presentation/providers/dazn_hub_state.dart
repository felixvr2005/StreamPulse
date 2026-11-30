import 'package:flutter/foundation.dart';
import '../../domain/entities/dazn_category.dart';
import '../../domain/entities/dazn_channel.dart';
import '../../domain/entities/dazn_event.dart';
import '../../domain/entities/dazn_vod_item.dart';

@immutable
class DaznHubState {
  final List<DaznChannel> channels;
  final List<DaznEvent> events;
  final List<DaznVodItem> vodItems;
  final DaznCategory selectedCategory;
  final bool onlyLive;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  const DaznHubState({
    this.channels = const [],
    this.events = const [],
    this.vodItems = const [],
    this.selectedCategory = DaznCategory.todos,
    this.onlyLive = false,
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage,
  });

  /// Filtered events according to selectedCategory, onlyLive, and searchQuery.
  List<DaznEvent> get filteredEvents {
    var result = events;

    // Category filter
    if (selectedCategory == DaznCategory.enDirectoAhora) {
      result = result.where((e) => e.isLive).toList();
    } else if (selectedCategory != DaznCategory.todos) {
      result = result.where((e) => e.category == selectedCategory).toList();
    }

    // Only live filter
    if (onlyLive) {
      result = result.where((e) => e.isLive).toList();
    }

    // Search query filter
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((e) {
        final title = e.title.toLowerCase();
        final comp = e.competition.toLowerCase();
        final sub = (e.subtitle ?? '').toLowerCase();
        return title.contains(query) || comp.contains(query) || sub.contains(query);
      }).toList();
    }

    return List.unmodifiable(result);
  }

  /// Filtered VOD items according to selectedCategory and searchQuery.
  List<DaznVodItem> get filteredVodItems {
    if (onlyLive || selectedCategory == DaznCategory.enDirectoAhora) {
      return const [];
    }

    var result = vodItems;

    // Category filter
    if (selectedCategory != DaznCategory.todos) {
      result = result.where((v) => v.category == selectedCategory).toList();
    }

    // Search query filter
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((v) {
        final title = v.title.toLowerCase();
        final desc = (v.description ?? '').toLowerCase();
        return title.contains(query) || desc.contains(query);
      }).toList();
    }

    return List.unmodifiable(result);
  }

  /// Hero event selection: prefers live event, falls back to nearest upcoming event.
  DaznEvent? get heroEvent {
    final candidates = filteredEvents;
    if (candidates.isEmpty) return null;

    final liveEvents = candidates.where((e) => e.isLive).toList();
    if (liveEvents.isNotEmpty) {
      return liveEvents.first;
    }

    final sorted = List<DaznEvent>.from(candidates)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return sorted.first;
  }

  DaznHubState copyWith({
    List<DaznChannel>? channels,
    List<DaznEvent>? events,
    List<DaznVodItem>? vodItems,
    DaznCategory? selectedCategory,
    bool? onlyLive,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DaznHubState(
      channels: channels ?? this.channels,
      events: events ?? this.events,
      vodItems: vodItems ?? this.vodItems,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      onlyLive: onlyLive ?? this.onlyLive,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DaznHubState &&
          runtimeType == other.runtimeType &&
          listEquals(channels, other.channels) &&
          listEquals(events, other.events) &&
          listEquals(vodItems, other.vodItems) &&
          selectedCategory == other.selectedCategory &&
          onlyLive == other.onlyLive &&
          searchQuery == other.searchQuery &&
          isLoading == other.isLoading &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(channels),
        Object.hashAll(events),
        Object.hashAll(vodItems),
        selectedCategory,
        onlyLive,
        searchQuery,
        isLoading,
        errorMessage,
      );
}
