import 'package:flutter/foundation.dart';

/// Cursor de sincronización paginada y delta para una fuente o catálogo específico.
/// Es 100% inmutable y rastrea páginas, etags y progreso de sincronización.
@immutable
class CatalogSyncCursor {
  final String platformId;
  final String category;
  final int currentPage;
  final int totalPages;
  final DateTime? lastSyncedAt;
  final String? etag;
  final bool hasMore;
  final int totalItemsSynced;

  const CatalogSyncCursor({
    required this.platformId,
    this.category = 'all',
    this.currentPage = 1,
    this.totalPages = 1,
    this.lastSyncedAt,
    this.etag,
    this.hasMore = true,
    this.totalItemsSynced = 0,
  });

  /// Avanza a la siguiente página secuencial y acumula el total de ítems sincronizados.
  CatalogSyncCursor advancePage({
    int? newTotalPages,
    int addedItems = 0,
    String? newEtag,
    DateTime? syncedAt,
  }) {
    final nextPage = currentPage + 1;
    final effectiveTotalPages = newTotalPages ?? totalPages;
    return copyWith(
      currentPage: nextPage,
      totalPages: effectiveTotalPages,
      hasMore: nextPage < effectiveTotalPages,
      totalItemsSynced: totalItemsSynced + addedItems,
      etag: newEtag ?? etag,
      lastSyncedAt: syncedAt ?? DateTime.now().toUtc(),
    );
  }

  /// Actualiza la marca temporal y el etag tras una consulta delta exitosa.
  CatalogSyncCursor markDeltaSynced({
    String? newEtag,
    int addedItems = 0,
    DateTime? syncedAt,
  }) {
    return copyWith(
      etag: newEtag ?? etag,
      totalItemsSynced: totalItemsSynced + addedItems,
      lastSyncedAt: syncedAt ?? DateTime.now().toUtc(),
    );
  }

  CatalogSyncCursor copyWith({
    String? platformId,
    String? category,
    int? currentPage,
    int? totalPages,
    DateTime? lastSyncedAt,
    String? etag,
    bool? hasMore,
    int? totalItemsSynced,
  }) {
    return CatalogSyncCursor(
      platformId: platformId ?? this.platformId,
      category: category ?? this.category,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      etag: etag ?? this.etag,
      hasMore: hasMore ?? this.hasMore,
      totalItemsSynced: totalItemsSynced ?? this.totalItemsSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'platformId': platformId,
        'category': category,
        'currentPage': currentPage,
        'totalPages': totalPages,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
        'etag': etag,
        'hasMore': hasMore,
        'totalItemsSynced': totalItemsSynced,
      };

  factory CatalogSyncCursor.fromJson(Map<String, dynamic> json) {
    return CatalogSyncCursor(
      platformId: json['platformId'] as String,
      category: json['category'] as String? ?? 'all',
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.tryParse(json['lastSyncedAt'] as String)
          : null,
      etag: json['etag'] as String?,
      hasMore: json['hasMore'] as bool? ?? true,
      totalItemsSynced: (json['totalItemsSynced'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogSyncCursor &&
          runtimeType == other.runtimeType &&
          platformId == other.platformId &&
          category == other.category &&
          currentPage == other.currentPage &&
          totalPages == other.totalPages &&
          lastSyncedAt == other.lastSyncedAt &&
          etag == other.etag &&
          hasMore == other.hasMore &&
          totalItemsSynced == other.totalItemsSynced;

  @override
  int get hashCode => Object.hash(
        platformId,
        category,
        currentPage,
        totalPages,
        lastSyncedAt,
        etag,
        hasMore,
        totalItemsSynced,
      );

  @override
  String toString() =>
      'CatalogSyncCursor($platformId, page: $currentPage/$totalPages, hasMore: $hasMore, items: $totalItemsSynced)';
}
