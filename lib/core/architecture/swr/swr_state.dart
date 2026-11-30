import 'package:flutter/foundation.dart';

enum SwrSource { none, cache, network }

enum SwrStatus { initial, loading, success, error }

@immutable
class SwrState<T> {
  final T? data;
  final SwrStatus status;
  final SwrSource source;
  final bool isRefreshing;
  final Object? error;
  final StackTrace? stackTrace;

  const SwrState({
    this.data,
    this.status = SwrStatus.initial,
    this.source = SwrSource.none,
    this.isRefreshing = false,
    this.error,
    this.stackTrace,
  });

  const SwrState.initial()
      : data = null,
        status = SwrStatus.initial,
        source = SwrSource.none,
        isRefreshing = false,
        error = null,
        stackTrace = null;

  const SwrState.loading({this.data, this.source = SwrSource.none})
      : status = SwrStatus.loading,
        isRefreshing = false,
        error = null,
        stackTrace = null;

  const SwrState.refreshing(this.data)
      : status = SwrStatus.loading,
        source = SwrSource.cache,
        isRefreshing = true,
        error = null,
        stackTrace = null;

  const SwrState.success(this.data, {this.source = SwrSource.network})
      : status = SwrStatus.success,
        isRefreshing = false,
        error = null,
        stackTrace = null;

  const SwrState.error(
    this.error, {
    this.data,
    this.source = SwrSource.none,
    this.stackTrace,
  })  : status = SwrStatus.error,
        isRefreshing = false;

  bool get hasData => data != null;
  bool get isLoading => status == SwrStatus.loading;
  bool get isSuccess => status == SwrStatus.success;
  bool get isError => status == SwrStatus.error;
  bool get shouldShowShimmer => (status == SwrStatus.loading || isRefreshing) && !hasData;

  SwrState<T> copyWith({
    T? data,
    SwrStatus? status,
    SwrSource? source,
    bool? isRefreshing,
    Object? error,
    StackTrace? stackTrace,
  }) {
    return SwrState<T>(
      data: data ?? this.data,
      status: status ?? this.status,
      source: source ?? this.source,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error ?? this.error,
      stackTrace: stackTrace ?? this.stackTrace,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwrState<T> &&
          runtimeType == other.runtimeType &&
          data == other.data &&
          status == other.status &&
          source == other.source &&
          isRefreshing == other.isRefreshing &&
          error == other.error;

  @override
  int get hashCode => Object.hash(data, status, source, isRefreshing, error);

  @override
  String toString() =>
      'SwrState(data: $data, status: $status, source: $source, isRefreshing: $isRefreshing, error: $error)';
}
