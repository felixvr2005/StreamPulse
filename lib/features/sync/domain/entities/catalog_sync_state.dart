import 'package:flutter/foundation.dart';

/// Estado operativo global del motor de sincronización.
enum SyncEngineStatus {
  idle,
  syncing,
  completed,
  error,
}

/// Telemetría detallada del ciclo de sincronización para un adaptador específico.
@immutable
class AdapterTelemetry {
  final String platformId;
  final String displayName;
  final int itemsSynced;
  final bool isSuccess;
  final String? errorMessage;
  final DateTime? lastSyncedAt;
  final int durationMs;

  const AdapterTelemetry({
    required this.platformId,
    required this.displayName,
    this.itemsSynced = 0,
    this.isSuccess = true,
    this.errorMessage,
    this.lastSyncedAt,
    this.durationMs = 0,
  });

  AdapterTelemetry copyWith({
    String? platformId,
    String? displayName,
    int? itemsSynced,
    bool? isSuccess,
    String? errorMessage,
    DateTime? lastSyncedAt,
    int? durationMs,
  }) {
    return AdapterTelemetry(
      platformId: platformId ?? this.platformId,
      displayName: displayName ?? this.displayName,
      itemsSynced: itemsSynced ?? this.itemsSynced,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage ?? this.errorMessage,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdapterTelemetry &&
          runtimeType == other.runtimeType &&
          platformId == other.platformId &&
          displayName == other.displayName &&
          itemsSynced == other.itemsSynced &&
          isSuccess == other.isSuccess &&
          errorMessage == other.errorMessage &&
          lastSyncedAt == other.lastSyncedAt &&
          durationMs == other.durationMs;

  @override
  int get hashCode => Object.hash(
        platformId,
        displayName,
        itemsSynced,
        isSuccess,
        errorMessage,
        lastSyncedAt,
        durationMs,
      );
}

/// Estado inmutable reactivo del motor de sincronización.
@immutable
class CatalogSyncState {
  final SyncEngineStatus status;
  final String? currentPlatform;
  final int totalItemsIndexed;
  final Duration elapsedDuration;
  final Map<String, AdapterTelemetry> adapterTelemetries;
  final String? errorMessage;

  const CatalogSyncState({
    this.status = SyncEngineStatus.idle,
    this.currentPlatform,
    this.totalItemsIndexed = 0,
    this.elapsedDuration = Duration.zero,
    this.adapterTelemetries = const {},
    this.errorMessage,
  });

  factory CatalogSyncState.initial() => const CatalogSyncState();

  bool get isSyncing => status == SyncEngineStatus.syncing;
  bool get isCompleted => status == SyncEngineStatus.completed;
  bool get hasError => status == SyncEngineStatus.error;

  CatalogSyncState copyWith({
    SyncEngineStatus? status,
    String? currentPlatform,
    int? totalItemsIndexed,
    Duration? elapsedDuration,
    Map<String, AdapterTelemetry>? adapterTelemetries,
    String? errorMessage,
  }) {
    return CatalogSyncState(
      status: status ?? this.status,
      currentPlatform: currentPlatform ?? this.currentPlatform,
      totalItemsIndexed: totalItemsIndexed ?? this.totalItemsIndexed,
      elapsedDuration: elapsedDuration ?? this.elapsedDuration,
      adapterTelemetries: adapterTelemetries != null
          ? Map.unmodifiable(adapterTelemetries)
          : this.adapterTelemetries,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogSyncState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          currentPlatform == other.currentPlatform &&
          totalItemsIndexed == other.totalItemsIndexed &&
          elapsedDuration == other.elapsedDuration &&
          mapEquals(adapterTelemetries, other.adapterTelemetries) &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
        status,
        currentPlatform,
        totalItemsIndexed,
        elapsedDuration,
        Object.hashAll(adapterTelemetries.entries),
        errorMessage,
      );
}
