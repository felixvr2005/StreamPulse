import 'dart:isolate';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/domain/entities/platform_badge.dart';

/// Procesador aislado para normalización y deduplicación de catálogos masivos.
/// Ejecuta transformaciones pesadas en un isolate dedicado mediante `Isolate.run`
/// para garantizar fluidez absoluta de 120 FPS en el hilo principal UI.
class CatalogNormalizationIsolate {
  const CatalogNormalizationIsolate._();

  /// Procesa colecciones de Maps crudos en un isolate secundario.
  static Future<List<MediaEntity>> process(
    List<Map<String, dynamic>> rawItems,
  ) async {
    if (rawItems.isEmpty) return const [];
    return Isolate.run(() => normalizeRawCatalogItems(rawItems));
  }
}

/// Función pura de nivel superior para deduplicar y normalizar a [MediaEntity].
List<MediaEntity> normalizeRawCatalogItems(
  List<Map<String, dynamic>> rawItems,
) {
  final normalized = <MediaEntity>[];
  final seenPrimaryIds = <String>{};
  final seenImdbIds = <String>{};
  final seenSignatures = <String>{};

  for (final raw in rawItems) {
    if (raw.isEmpty) continue;
    final entity = _parseRawItem(raw);
    if (entity == null) continue;

    if (_isDuplicate(entity, raw, seenPrimaryIds, seenImdbIds, seenSignatures)) {
      continue;
    }

    _registerSeen(entity, raw, seenPrimaryIds, seenImdbIds, seenSignatures);
    normalized.add(entity);
  }

  return List.unmodifiable(normalized);
}

MediaEntity? _parseRawItem(Map<String, dynamic> raw) {
  final title = _extractTitle(raw);
  if (title.isEmpty) return null;

  final id = _extractId(raw, title);
  final year = _extractReleaseYear(raw);
  final rating = _extractRating(raw);
  final posterUrl = _resolveImageUrl(raw['poster_path'] ?? raw['posterUrl'], isBackdrop: false);
  final backdropUrl = _resolveImageUrl(raw['backdrop_path'] ?? raw['backdropUrl'], isBackdrop: true);
  final overview = (raw['overview'] ?? raw['description'] ?? raw['subtitle'])?.toString();
  final genre = (raw['genre'] ?? raw['category'] ?? 'General').toString();
  final type = _extractMediaType(raw);
  final platform = _extractPlatform(raw);

  return MediaEntity(
    id: id,
    title: title,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseYear: year,
    rating: rating,
    genre: genre,
    type: type,
    platform: platform,
    streamUrl: raw['streamUrl']?.toString() ?? raw['urlStream']?.toString(),
    trailerYoutubeKey: raw['trailerYoutubeKey']?.toString(),
  );
}

bool _isDuplicate(
  MediaEntity entity,
  Map<String, dynamic> raw,
  Set<String> seenIds,
  Set<String> seenImdbIds,
  Set<String> seenSignatures,
) {
  if (seenIds.contains(entity.id)) return true;

  final tmdbId = raw['tmdbId']?.toString();
  if (tmdbId != null && seenIds.contains('tmdb_$tmdbId')) return true;

  final imdbId = (raw['imdbId'] ?? raw['imdb_id'])?.toString();
  if (imdbId != null && imdbId.isNotEmpty && seenImdbIds.contains(imdbId)) {
    return true;
  }

  final signature = '${entity.title.toLowerCase().trim()}::${entity.releaseYear ?? 'none'}';
  if (seenSignatures.contains(signature)) return true;

  return false;
}

void _registerSeen(
  MediaEntity entity,
  Map<String, dynamic> raw,
  Set<String> seenIds,
  Set<String> seenImdbIds,
  Set<String> seenSignatures,
) {
  seenIds.add(entity.id);
  final tmdbId = raw['tmdbId']?.toString();
  if (tmdbId != null) seenIds.add('tmdb_$tmdbId');

  final imdbId = (raw['imdbId'] ?? raw['imdb_id'])?.toString();
  if (imdbId != null && imdbId.isNotEmpty) seenImdbIds.add(imdbId);

  final signature = '${entity.title.toLowerCase().trim()}::${entity.releaseYear ?? 'none'}';
  seenSignatures.add(signature);
}

String _extractTitle(Map<String, dynamic> raw) {
  final candidate = raw['title'] ?? raw['name'] ?? raw['original_title'] ?? raw['original_name'];
  return candidate?.toString().trim() ?? '';
}

String _extractId(Map<String, dynamic> raw, String fallbackTitle) {
  final candidate = raw['id'] ?? raw['tmdbId'] ?? raw['epgId'] ?? raw['imdbId'];
  if (candidate != null && candidate.toString().trim().isNotEmpty) {
    return candidate.toString().trim();
  }
  return fallbackTitle.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
}

int? _extractReleaseYear(Map<String, dynamic> raw) {
  final directYear = raw['releaseYear'] ?? raw['release_year'] ?? raw['year'];
  if (directYear is num) return directYear.toInt();
  if (directYear is String) return int.tryParse(directYear);

  final dateStr = (raw['release_date'] ?? raw['first_air_date'] ?? raw['startTime'])?.toString();
  if (dateStr != null && dateStr.length >= 4) {
    return int.tryParse(dateStr.substring(0, 4));
  }
  return null;
}

double _extractRating(Map<String, dynamic> raw) {
  final candidate = raw['rating'] ?? raw['vote_average'];
  if (candidate is num) return candidate.toDouble();
  if (candidate is String) return double.tryParse(candidate) ?? 0.0;
  return 0.0;
}

String? _resolveImageUrl(dynamic candidate, {required bool isBackdrop}) {
  if (candidate == null) return null;
  final str = candidate.toString().trim();
  if (str.isEmpty) return null;
  if (str.startsWith('http://') || str.startsWith('https://')) return str;
  if (str.startsWith('/')) {
    final size = isBackdrop ? 'w1280' : 'w500';
    return 'https://image.tmdb.org/t/p/$size$str';
  }
  return str;
}

MediaType _extractMediaType(Map<String, dynamic> raw) {
  final typeStr = (raw['media_type'] ?? raw['type'])?.toString().toLowerCase();
  if (typeStr == 'tv' || typeStr == 'series' || typeStr == 'show') {
    return MediaType.series;
  }
  return MediaType.movie;
}

PlatformBadge _extractPlatform(Map<String, dynamic> raw) {
  final platformStr = raw['platform']?.toString().toLowerCase().trim();
  if (platformStr == null) return PlatformBadge.general;

  for (final badge in PlatformBadge.values) {
    if (badge.name.toLowerCase() == platformStr) return badge;
  }
  return PlatformBadge.general;
}
