import 'package:flutter/material.dart';

/// Controlador centralizado del ImageCache en memoria RAM de Flutter.
///
/// Limita el consumo de texturas decodificadas en VRAM/RAM a un presupuesto estricto
/// (50MB y 150 imágenes) para garantizar 60/120 FPS sin pausas de Garbage Collection.
class AppImageCacheManager with WidgetsBindingObserver {
  static AppImageCacheManager? _instance;
  static AppImageCacheManager get instance => _instance ??= AppImageCacheManager._();

  static const int defaultMaxSizeBytes = 50 * 1024 * 1024; // 50 MB
  static const int defaultMaxImages = 150;
  static const int defaultMaxSize = defaultMaxImages;

  bool _initialized = false;
  ImageCache? _customCache;

  AppImageCacheManager._();

  @visibleForTesting
  AppImageCacheManager.test(ImageCache cache) {
    _customCache = cache;
    _initialized = true;
    _instance = this;
  }

  ImageCache get _cache {
    if (_customCache != null) return _customCache!;
    return PaintingBinding.instance.imageCache;
  }

  /// Inicializa las políticas de caché de memoria RAM en el arranque de la app.
  static void init({
    int maxSizeBytes = defaultMaxSizeBytes,
    int maxImages = defaultMaxImages,
  }) {
    instance.configure(
      maxSizeBytes: maxSizeBytes,
      maxImages: maxImages,
    );
  }

  /// Evicción manual bajo demanda ante eventos de baja memoria del sistema.
  static void onLowMemory() {
    instance.onMemoryPressure();
  }

  /// Permite reajustar los límites de caché en tiempo de ejecución.
  static void setCacheLimits({
    int? maxSizeBytes,
    int? maxEntries,
  }) {
    instance.configure(
      maxSizeBytes: maxSizeBytes ?? instance.maximumSizeBytes,
      maxImages: maxEntries ?? instance.maximumSize,
    );
  }

  /// Retorna snapshot de telemetría y métricas del ImageCache.
  static AppImageCacheMetrics getMetrics() {
    return AppImageCacheMetrics(
      maximumSizeBytes: instance.maximumSizeBytes,
      maximumSize: instance.maximumSize,
      currentSizeBytes: instance.currentSizeBytes,
      currentSize: instance.currentSize,
    );
  }

  /// Formatea bytes a cadena legible (B, KB, MB).
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Configura los umbrales máximos del ImageCache del motor.
  void configure({
    int maxSizeBytes = defaultMaxSizeBytes,
    int maxImages = defaultMaxImages,
  }) {
    final cache = _cache;
    cache.maximumSizeBytes = maxSizeBytes;
    cache.maximumSize = maxImages;

    if (!_initialized) {
      WidgetsBinding.instance.addObserver(this);
      _initialized = true;
    }
  }

  /// Limpia las imágenes no visibles cuando el sistema operativo reporta presión de memoria.
  @override
  void didHaveMemoryPressure() {
    onMemoryPressure();
  }

  /// Evicción de texturas en memoria RAM ante presión o cambio de perfil
  void onMemoryPressure() {
    final cache = _cache;
    cache.clearLiveImages();
    cache.clear();
  }

  /// Métricas del ImageCache en tiempo real
  int get currentSize => _cache.currentSize;
  int get currentSizeBytes => _cache.currentSizeBytes;
  int get maximumSize => _cache.maximumSize;
  int get maximumSizeBytes => _cache.maximumSizeBytes;

  @visibleForTesting
  void dispose() {
    if (_initialized) {
      WidgetsBinding.instance.removeObserver(this);
      _initialized = false;
    }
    _instance = null;
  }
}

/// Métricas inmutables del estado del ImageCache en RAM.
class AppImageCacheMetrics {
  final int maximumSizeBytes;
  final int maximumSize;
  final int currentSizeBytes;
  final int currentSize;

  const AppImageCacheMetrics({
    required this.maximumSizeBytes,
    required this.maximumSize,
    required this.currentSizeBytes,
    required this.currentSize,
  });
}
