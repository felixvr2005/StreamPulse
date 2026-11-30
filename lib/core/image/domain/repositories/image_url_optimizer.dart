import '../entities/image_dimension_tier.dart';

/// Contrato abstracto para optimizar URLs remotas solicitando formatos ligeros (WebP) y resolución acotada.
abstract class ImageUrlOptimizer {
  String optimizeUrl(
    String url, {
    ImageDimensionTier tier = ImageDimensionTier.posterCard,
  });
}
