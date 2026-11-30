import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/presentation/providers/epg_providers.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/presentation/providers/vod_providers.dart';
import '../../domain/entities/search_result_item.dart';
import 'search_state.dart';

/// Notifier de búsqueda con protección contra Race Conditions.
///
/// Implementa:
/// 1. Debounce estricto de 300ms en el stream de pulsaciones de teclado.
/// 2. Cancelación atómica del Dio [CancelToken] activo en cada nueva pulsación.
/// 3. Supresión transparente de errores de cancelación de red.
/// 4. Protección de secuencia monótona: se descartan respuestas desordenadas o tardías.
class SearchNotifier extends Notifier<SearchState> {
  Timer? _debounceTimer;
  CancelToken? _cancelToken;
  int _sequenceId = 0;
  Duration debounceDuration = const Duration(milliseconds: 300);

  CancelToken? get activeCancelToken => _cancelToken;
  int get currentSequenceId => _sequenceId;

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _cancelToken?.cancel('SearchNotifier disposed');
    });
    return const SearchState();
  }

  /// Procesa cambios en el campo de texto con debounce de 300ms y cancelación de tokens.
  void onQueryChanged(String rawQuery) {
    _debounceTimer?.cancel();

    // Cancelar token activo de red previo
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Cancelled by newer search keystroke');
    }
    _cancelToken = CancelToken();

    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) {
      clear();
      return;
    }

    _sequenceId++;
    final captureSeq = _sequenceId;

    state = state.copyWith(
      query: trimmed,
      status: SearchStatus.loading,
      sequenceId: captureSeq,
    );

    _debounceTimer = Timer(debounceDuration, () {
      _executeQuery(trimmed, captureSeq);
    });
  }

  /// Ejecuta el filtrado en colecciones de canales y VOD con protección de secuencia.
  void _executeQuery(String query, int targetSeq) {
    if (targetSeq != _sequenceId) return;

    try {
      final lower = query.toLowerCase();

      final channelsAsync = ref.read(enrichedChannelsProvider);
      final allChannels = channelsAsync.hasValue
          ? channelsAsync.requireValue
          : (channelsAsync.asData?.value ?? []);
      final matchedChannels = _filterChannels(allChannels, lower);

      final allVod = ref.read(allVodMediaProvider);
      final matchedVod = _filterVod(allVod, lower);

      deliverResults(
        sequenceId: targetSeq,
        query: query,
        channels: matchedChannels,
        vod: matchedVod,
      );
    } on DioException catch (dioErr) {
      if (dioErr.type == DioExceptionType.cancel) return;
      if (targetSeq == _sequenceId) {
        state = state.copyWith(
          status: SearchStatus.error,
          errorMessage: dioErr.message,
        );
      }
    } catch (e) {
      if (targetSeq == _sequenceId) {
        state = state.copyWith(
          status: SearchStatus.error,
          errorMessage: e.toString(),
        );
      }
    }
  }

  /// Entrega resultados si coinciden con la secuencia actual más reciente.
  @visibleForTesting
  void deliverResults({
    required int sequenceId,
    required String query,
    required List<ChannelEntity> channels,
    required List<MediaEntity> vod,
  }) {
    if (sequenceId != _sequenceId) return;

    final results = <SearchResultItem>[
      ...channels.map(SearchResultItem.channel),
      ...vod.map(SearchResultItem.vod),
    ];

    state = state.copyWith(
      query: query,
      status: SearchStatus.success,
      results: results,
      matchedChannels: channels,
      matchedVod: vod,
      errorMessage: null,
      sequenceId: sequenceId,
    );
  }

  List<ChannelEntity> _filterChannels(List<ChannelEntity> channels, String query) {
    return channels.where((c) {
      final nameMatch = c.name.toLowerCase().contains(query);
      final catMatch = c.category.toLowerCase().contains(query);
      final epgMatch =
          c.currentProgramme?.title.toLowerCase().contains(query) ?? false;
      return nameMatch || catMatch || epgMatch;
    }).toList();
  }

  List<MediaEntity> _filterVod(List<MediaEntity> vodList, String query) {
    return vodList.where((v) {
      final titleMatch = v.title.toLowerCase().contains(query);
      final genreMatch = v.genre.toLowerCase().contains(query);
      final overviewMatch = v.overview?.toLowerCase().contains(query) ?? false;
      return titleMatch || genreMatch || overviewMatch;
    }).toList();
  }

  /// Restablece el estado de búsqueda a vacío de inmediato.
  void clear() {
    _debounceTimer?.cancel();
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel('Cleared search query');
    }
    _sequenceId++;
    state = SearchState(sequenceId: _sequenceId);
  }
}

final searchNotifierProvider =
    NotifierProvider.autoDispose<SearchNotifier, SearchState>(SearchNotifier.new);
