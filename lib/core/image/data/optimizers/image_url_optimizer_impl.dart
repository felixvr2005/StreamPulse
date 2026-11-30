import '../../domain/entities/image_dimension_tier.dart';
import '../../domain/repositories/image_url_optimizer.dart';

/// Implementación concreta de optimización de URLs para formatos de imagen ligeros y reescalado dinámico.
class ImageUrlOptimizerImpl implements ImageUrlOptimizer {
  const ImageUrlOptimizerImpl();

  @override
  String optimizeUrl(
    String url, {
    ImageDimensionTier tier = ImageDimensionTier.posterCard,
  }) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return trimmed;

    // 1. Optimización para TMDB (The Movie Database)
    if (trimmed.contains('image.tmdb.org/t/p/')) {
      return _optimizeTmdbUrl(trimmed, tier);
    }

    // 2. Optimización para Wikimedia Commons (Logos IPTV)
    if (trimmed.contains('upload.wikimedia.org') && !trimmed.contains('/thumb/')) {
      return _optimizeWikimediaUrl(trimmed);
    }

    // 3. URLs externas genéricas permanecen intactas (la RAM se protege con memCacheWidth/Height)
    return trimmed;
  }

  String _optimizeTmdbUrl(String url, ImageDimensionTier tier) {
    String targetSize;
    switch (tier) {
      case ImageDimensionTier.thumbnail:
        targetSize = 'w185';
        break;
      case ImageDimensionTier.posterCard:
        targetSize = 'w342';
        break;
      case ImageDimensionTier.posterDetail:
        targetSize = 'w500';
        break;
      case ImageDimensionTier.backdropBanner:
        targetSize = 'w780';
        break;
      case ImageDimensionTier.billboard:
        targetSize = 'w780';
        break;
    }

    // Reemplaza cualquier /t/p/original/ o /t/p/w500/ por la variante acotada
    final regex = RegExp(r'/t/p/(original|w\d+)/');
    if (regex.hasMatch(url)) {
      return url.replaceFirst(regex, '/t/p/$targetSize/');
    }
    return url;
  }

  String _optimizeWikimediaUrl(String url) {
    // Para logos gigantes de Wikimedia, solicitar versión miniatura si la estructura lo permite
    try {
      final uri = Uri.parse(url);
      final filename = uri.pathSegments.last;
      final isSvg = filename.toLowerCase().endsWith('.svg');
      final thumbSuffix = isSvg ? '160px-$filename.png' : '160px-$filename';
      return '${url.replaceAll('/commons/', '/commons/thumb/')}/$thumbSuffix';
    } catch (_) {
      return url;
    }
  }
}
