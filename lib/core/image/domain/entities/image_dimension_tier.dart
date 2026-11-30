/// Niveles de resolución de imagen optimizados para decodificación GPU estricta.
enum ImageDimensionTier {
  thumbnail(
    targetWidth: 88,
    targetHeight: 88,
    memCacheWidth: 176,
    memCacheHeight: 176,
  ),
  posterCard(
    targetWidth: 135,
    targetHeight: 200,
    memCacheWidth: 270,
    memCacheHeight: 400,
  ),
  posterDetail(
    targetWidth: 300,
    targetHeight: 450,
    memCacheWidth: 600,
    memCacheHeight: 900,
  ),
  backdropBanner(
    targetWidth: 400,
    targetHeight: 225,
    memCacheWidth: 800,
    memCacheHeight: 450,
  ),
  billboard(
    targetWidth: 500,
    targetHeight: 280,
    memCacheWidth: 1000,
    memCacheHeight: 560,
  );

  final double targetWidth;
  final double targetHeight;
  final int memCacheWidth;
  final int memCacheHeight;

  const ImageDimensionTier({
    required this.targetWidth,
    required this.targetHeight,
    required this.memCacheWidth,
    required this.memCacheHeight,
  });

  /// Determina el tier óptimo según las dimensiones del contenedor si no se especifica uno explícito.
  static ImageDimensionTier fromDimensions(double? width, double? height) {
    if (width == null && height == null) return ImageDimensionTier.posterCard;
    final w = width ?? 135;
    final h = height ?? 200;

    if (w <= 100 && h <= 100) {
      return ImageDimensionTier.thumbnail;
    } else if (w >= 450 || h >= 500) {
      return ImageDimensionTier.billboard;
    } else if (w >= 250) {
      return ImageDimensionTier.posterDetail;
    } else {
      return ImageDimensionTier.posterCard;
    }
  }
}
