import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Gestor de caché en disco hiperoptimizado para imágenes en StreamPulse.
///
/// Implementa un límite estricto de almacenamiento persistente (300 MB por defecto),
/// retención LRU de 14 días y purga activa bajo demanda o ante saturación de cuota.
class AppDiskImageCacheManager {
  static const String cacheKey = 'stream_pulse_disk_image_cache';
  static const int defaultMaxDiskSizeBytes = 300 * 1024 * 1024; // 300 MB
  static const int defaultMaxNrOfCacheObjects = 500;
  static const Duration defaultStalePeriod = Duration(days: 14);

  static AppDiskImageCacheManager? _instance;

  static AppDiskImageCacheManager get instance =>
      _instance ??= AppDiskImageCacheManager._();

  @visibleForTesting
  static void setInstance(AppDiskImageCacheManager? testInstance) {
    _instance = testInstance;
  }

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  final CacheManager cacheManager;
  final Future<Directory> Function() _cacheDirResolver;
  int maxDiskSizeBytes;

  AppDiskImageCacheManager._()
      : maxDiskSizeBytes = defaultMaxDiskSizeBytes,
        _cacheDirResolver = _defaultDirResolver,
        cacheManager = CacheManager(
          Config(
            cacheKey,
            stalePeriod: defaultStalePeriod,
            maxNrOfCacheObjects: defaultMaxNrOfCacheObjects,
            repo: JsonCacheInfoRepository(databaseName: cacheKey),
          ),
        );

  @visibleForTesting
  AppDiskImageCacheManager.custom({
    CacheManager? customCacheManager,
    Future<Directory> Function()? cacheDirProvider,
    this.maxDiskSizeBytes = defaultMaxDiskSizeBytes,
    CacheInfoRepository? repo,
  })  : _cacheDirResolver = cacheDirProvider ?? _defaultDirResolver,
        cacheManager = customCacheManager ??
            CacheManager(
              Config(
                cacheKey,
                stalePeriod: defaultStalePeriod,
                maxNrOfCacheObjects: defaultMaxNrOfCacheObjects,
                repo: repo ?? JsonCacheInfoRepository(databaseName: cacheKey),
              ),
            );

  static Future<Directory> _defaultDirResolver() async {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory(p.join(tempDir.path, cacheKey));
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  /// Calcula el uso de disco total en bytes ocupado por la caché de imágenes.
  Future<int> getDiskUsageBytes() async {
    try {
      final dir = await _cacheDirResolver();
      if (!await dir.exists()) return 0;
      int totalBytes = 0;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          totalBytes += await entity.length();
        }
      }
      return totalBytes;
    } catch (_) {
      return 0;
    }
  }

  /// Ejecuta purga estricta en orden LRU (más antiguo a más nuevo) hasta satisfacer el presupuesto en disco.
  ///
  /// Retorna la cantidad de bytes liberados durante el proceso.
  Future<int> enforceDiskBudget({int? maxBytes}) async {
    final budget = maxBytes ?? maxDiskSizeBytes;
    final currentUsage = await getDiskUsageBytes();
    if (currentUsage <= budget) return 0;

    final dir = await _cacheDirResolver();
    if (!await dir.exists()) return 0;

    final fileEntries = <_CacheFileMetadata>[];
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          final stat = await entity.stat();
          fileEntries.add(_CacheFileMetadata(
            file: entity,
            sizeBytes: stat.size,
            lastModified: stat.modified,
          ));
        } catch (_) {}
      }
    }

    // Ordenar de más antiguo a más reciente (LRU)
    fileEntries.sort((a, b) => a.lastModified.compareTo(b.lastModified));

    int bytesFreed = 0;
    int remainingBytes = currentUsage;

    for (final entry in fileEntries) {
      if (remainingBytes <= budget) break;
      try {
        await entry.file.delete();
        bytesFreed += entry.sizeBytes;
        remainingBytes -= entry.sizeBytes;
      } catch (_) {}
    }

    return bytesFreed;
  }

  /// Elimina por completo todos los archivos de imagen en caché del disco.
  Future<void> clearDiskCache() async {
    try {
      await cacheManager.emptyCache();
    } catch (_) {}
    try {
      final dir = await _cacheDirResolver();
      if (await dir.exists()) {
        await for (final entity in dir.list(recursive: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}
  }
}

class _CacheFileMetadata {
  final File file;
  final int sizeBytes;
  final DateTime lastModified;

  const _CacheFileMetadata({
    required this.file,
    required this.sizeBytes,
    required this.lastModified,
  });
}
