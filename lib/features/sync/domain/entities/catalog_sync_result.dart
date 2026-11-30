import 'package:flutter/foundation.dart';
import '../../../vod/domain/entities/media_entity.dart';
import 'catalog_sync_cursor.dart';

/// Resultado inmutable de una operación de sincronización sobre un adaptador de catálogo.
@immutable
class CatalogSyncResult {
  final String platformId;
  final bool isSuccess;
  final List<MediaEntity> items;
  final CatalogSyncCursor? updatedCursor;
  final String? errorMessage;
  final bool isNotModified;

  const CatalogSyncResult._({
    required this.platformId,
    required this.isSuccess,
    required this.items,
    this.updatedCursor,
    this.errorMessage,
    this.isNotModified = false,
  });

  /// Crea un resultado exitoso con ítems obtenidos y nuevo cursor.
  factory CatalogSyncResult.success({
    required String platformId,
    required List<MediaEntity> items,
    CatalogSyncCursor? updatedCursor,
  }) {
    return CatalogSyncResult._(
      platformId: platformId,
      isSuccess: true,
      items: List.unmodifiable(items),
      updatedCursor: updatedCursor,
      errorMessage: null,
      isNotModified: false,
    );
  }

  /// Crea un resultado donde el servidor indicó que no hay cambios (HTTP 304).
  factory CatalogSyncResult.notModified({
    required String platformId,
    CatalogSyncCursor? updatedCursor,
  }) {
    return CatalogSyncResult._(
      platformId: platformId,
      isSuccess: true,
      items: const [],
      updatedCursor: updatedCursor,
      errorMessage: null,
      isNotModified: true,
    );
  }

  /// Crea un resultado de fallo con mensaje de error específico.
  factory CatalogSyncResult.failure({
    required String platformId,
    required String errorMessage,
    CatalogSyncCursor? updatedCursor,
  }) {
    return CatalogSyncResult._(
      platformId: platformId,
      isSuccess: false,
      items: const [],
      updatedCursor: updatedCursor,
      errorMessage: errorMessage,
      isNotModified: false,
    );
  }

  CatalogSyncResult copyWith({
    String? platformId,
    bool? isSuccess,
    List<MediaEntity>? items,
    CatalogSyncCursor? updatedCursor,
    String? errorMessage,
    bool? isNotModified,
  }) {
    return CatalogSyncResult._(
      platformId: platformId ?? this.platformId,
      isSuccess: isSuccess ?? this.isSuccess,
      items: items != null ? List.unmodifiable(items) : this.items,
      updatedCursor: updatedCursor ?? this.updatedCursor,
      errorMessage: errorMessage ?? this.errorMessage,
      isNotModified: isNotModified ?? this.isNotModified,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogSyncResult &&
          runtimeType == other.runtimeType &&
          platformId == other.platformId &&
          isSuccess == other.isSuccess &&
          isNotModified == other.isNotModified &&
          errorMessage == other.errorMessage &&
          updatedCursor == other.updatedCursor &&
          listEquals(items, other.items);

  @override
  int get hashCode => Object.hash(
        platformId,
        isSuccess,
        isNotModified,
        errorMessage,
        updatedCursor,
        Object.hashAll(items),
      );

  @override
  String toString() =>
      'CatalogSyncResult($platformId, success: $isSuccess, notModified: $isNotModified, count: ${items.length}, error: $errorMessage)';
}
