import 'package:dio/dio.dart';
import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/season_entity.dart';

/// Servicio de hidratación dinámica de temporadas y episodios completos para series VOD.
/// Combina Cinemeta oficial con localización estricta en Castellano (es-ES) de TMDB.
class SeriesEpisodeHydrator {
  const SeriesEpisodeHydrator._();

  static const String _tmdbApiKey =
      String.fromEnvironment('TMDB_API_KEY', defaultValue: '4e44d9029b1270a757cddc766a1bcb63');

  static Future<List<SeasonEntity>?> hydrateSeasons({
    required String imdbId,
    Dio? dioClient,
  }) async {
    final cleanId = imdbId.trim();
    if (!cleanId.startsWith('tt')) return null;

    final isCustomDio = dioClient != null;
    final dio = dioClient ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 4),
            headers: {'Accept': 'application/json'},
          ),
        );

    try {
      final url = 'https://v3-cinemeta.strem.io/meta/series/$cleanId.json';
      final response = await dio.get<Map<String, dynamic>>(url);
      final meta = response.data?['meta'] as Map<String, dynamic>?;
      if (meta == null) return null;

      final videos = meta['videos'] as List<dynamic>?;
      if (videos == null || videos.isEmpty) return null;

      final seasonMap = <int, List<EpisodeEntity>>{};

      for (final item in videos) {
        if (item is! Map<String, dynamic>) continue;
        final season = item['season'] as int? ?? 1;
        final episode = item['episode'] as int? ?? item['number'] as int? ?? 1;
        final name = (item['name'] as String?)?.trim() ??
            (item['title'] as String?)?.trim() ??
            'Episodio $episode';
        final overview = item['overview'] as String? ?? item['description'] as String?;
        final thumbnail = item['thumbnail'] as String?;
        final id = item['id'] as String? ?? '$cleanId:$season:$episode';

        final entity = EpisodeEntity(
          id: id,
          episodeNumber: episode,
          seasonNumber: season,
          title: name.isNotEmpty ? name : 'Episodio $episode',
          overview: overview,
          thumbnailUrl: thumbnail,
          durationMinutes: 45,
          streamUrl: '',
        );

        seasonMap.putIfAbsent(season, () => []).add(entity);
      }

      if (seasonMap.isEmpty) return null;

      final sortedSeasonNumbers = seasonMap.keys.toList()..sort();
      final mainSeasons = sortedSeasonNumbers.where((s) => s > 0).toList();
      final targetSeasons = mainSeasons.isNotEmpty ? mainSeasons : sortedSeasonNumbers;

      // Intentar enriquecimiento localizado es-ES desde TMDB para los títulos/imágenes reales
      final localizedBySeason = isCustomDio
          ? const <int, Map<int, Map<String, dynamic>>>{}
          : await _fetchTmdbSpanishSeasons(dio, cleanId, targetSeasons.take(12).toList());

      final result = <SeasonEntity>[];
      for (final sNum in targetSeasons) {
        final tmdbEps = localizedBySeason[sNum];
        final eps = seasonMap[sNum]!.map((ep) {
          final loc = tmdbEps?[ep.episodeNumber];
          if (loc == null) return ep;
          final locName = (loc['name'] as String?)?.trim();
          final locOver = (loc['overview'] as String?)?.trim();
          final stillPath = loc['still_path'] as String?;
          final locThumb = (stillPath != null && stillPath.startsWith('/'))
              ? 'https://image.tmdb.org/t/p/w500$stillPath'
              : null;
          return EpisodeEntity(
            id: ep.id,
            episodeNumber: ep.episodeNumber,
            seasonNumber: ep.seasonNumber,
            title: (locName != null && locName.isNotEmpty) ? locName : ep.title,
            overview: (locOver != null && locOver.isNotEmpty) ? locOver : ep.overview,
            thumbnailUrl: locThumb ?? ep.thumbnailUrl,
            durationMinutes: ep.durationMinutes,
            streamUrl: ep.streamUrl,
          );
        }).toList();
        eps.sort((a, b) => a.episodeNumber.compareTo(b.episodeNumber));
        result.add(
          SeasonEntity(
            seasonNumber: sNum,
            name: 'Temporada $sNum',
            episodes: eps,
          ),
        );
      }

      return result.isNotEmpty ? result : null;
    } catch (_) {
      return null;
    } finally {
      if (!isCustomDio) {
        dio.close(force: false);
      }
    }
  }

  static Future<Map<int, Map<int, Map<String, dynamic>>>> _fetchTmdbSpanishSeasons(
    Dio dio,
    String imdbId,
    List<int> seasons,
  ) async {
    try {
      final findRes = await dio.get<Map<String, dynamic>>(
        'https://api.themoviedb.org/3/find/$imdbId',
        queryParameters: {
          'api_key': _tmdbApiKey,
          'external_source': 'imdb_id',
          'language': 'es-ES',
        },
      );
      final tvResults = findRes.data?['tv_results'] as List<dynamic>?;
      if (tvResults == null || tvResults.isEmpty) return const {};
      final tmdbId = (tvResults.first as Map<String, dynamic>)['id'] as int?;
      if (tmdbId == null) return const {};

      final out = <int, Map<int, Map<String, dynamic>>>{};
      await Future.wait(seasons.map((s) async {
        try {
          final sRes = await dio.get<Map<String, dynamic>>(
            'https://api.themoviedb.org/3/tv/$tmdbId/season/$s',
            queryParameters: {'api_key': _tmdbApiKey, 'language': 'es-ES'},
          );
          final eps = sRes.data?['episodes'] as List<dynamic>?;
          if (eps != null) {
            final epMap = <int, Map<String, dynamic>>{};
            for (final raw in eps.whereType<Map<String, dynamic>>()) {
              final num = raw['episode_number'] as int?;
              if (num != null) epMap[num] = raw;
            }
            out[s] = epMap;
          }
        } catch (_) {}
      }));
      return out;
    } catch (_) {
      return const {};
    }
  }
}
