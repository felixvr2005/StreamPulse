import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/platform_badge.dart';
import '../../domain/entities/season_entity.dart';

class XtreamCodesCredentials {
  final String serverUrl;
  final String username;
  final String password;

  const XtreamCodesCredentials({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  String get baseApiUrl {
    var url = serverUrl.trim();
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return '$url/player_api.php';
  }
}

class XtreamCodesDatasource {
  final Dio dio;

  XtreamCodesDatasource({required this.dio});

  /// Autentica con el servidor Xtream Codes v2
  Future<Map<String, dynamic>> authenticate(
      XtreamCodesCredentials credentials) async {
    final response = await dio.get<Map<String, dynamic>>(
      credentials.baseApiUrl,
      queryParameters: {
        'username': credentials.username,
        'password': credentials.password,
      },
    );
    return response.data ?? {};
  }

  /// Obtiene y mapea todas las películas VOD con su etiqueta de plataforma
  Future<List<MediaEntity>> getVodStreams(
      XtreamCodesCredentials credentials) async {
    final response = await dio.get<List<dynamic>>(
      credentials.baseApiUrl,
      queryParameters: {
        'username': credentials.username,
        'password': credentials.password,
        'action': 'get_vod_streams',
      },
    );

    final rawList = response.data ?? [];
    return rawList.map((item) {
      final map = item as Map<String, dynamic>;
      final name = map['name']?.toString() ?? 'Película';
      final categoryName = map['category_name']?.toString() ?? '';
      final streamId = map['stream_id']?.toString() ?? '';
      final containerExt = map['container_extension']?.toString() ?? 'mp4';

      final streamUrl =
          '${credentials.serverUrl}/movie/${credentials.username}/${credentials.password}/$streamId.$containerExt';

      return MediaEntity(
        id: 'vod-$streamId',
        title: name,
        overview: map['plot']?.toString(),
        posterUrl: map['stream_icon']?.toString(),
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        releaseYear: int.tryParse(map['year']?.toString() ?? ''),
        type: MediaType.movie,
        platform: PlatformBadge.detect('$name $categoryName'),
        streamUrl: streamUrl,
      );
    }).toList();
  }

  /// Obtiene series con sus temporadas y episodios
  Future<List<MediaEntity>> getSeries(
      XtreamCodesCredentials credentials) async {
    final response = await dio.get<List<dynamic>>(
      credentials.baseApiUrl,
      queryParameters: {
        'username': credentials.username,
        'password': credentials.password,
        'action': 'get_series',
      },
    );

    final rawList = response.data ?? [];
    return rawList.map((item) {
      final map = item as Map<String, dynamic>;
      final name = map['name']?.toString() ?? 'Serie';
      final seriesId = map['series_id']?.toString() ?? '';
      final categoryName = map['category_name']?.toString() ?? '';

      return MediaEntity(
        id: 'series-$seriesId',
        title: name,
        overview: map['plot']?.toString(),
        posterUrl: map['cover']?.toString(),
        backdropUrl: (map['backdrop_path'] as List<dynamic>?)?.firstOrNull?.toString(),
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        releaseYear: int.tryParse(map['releaseDate']?.toString().split('-').firstOrNull ?? ''),
        type: MediaType.series,
        platform: PlatformBadge.detect('$name $categoryName'),
      );
    }).toList();
  }

  /// Obtiene los detalles y lista de episodios de una serie específica
  Future<List<SeasonEntity>> getSeriesInfo({
    required XtreamCodesCredentials credentials,
    required String seriesId,
  }) async {
    final cleanId = seriesId.replaceFirst('series-', '');
    final response = await dio.get<Map<String, dynamic>>(
      credentials.baseApiUrl,
      queryParameters: {
        'username': credentials.username,
        'password': credentials.password,
        'action': 'get_series_info',
        'series_id': cleanId,
      },
    );

    final data = response.data ?? {};
    final episodesMap = data['episodes'] as Map<String, dynamic>? ?? {};
    final List<SeasonEntity> seasons = [];

    episodesMap.forEach((seasonKey, episodeList) {
      final seasonNum = int.tryParse(seasonKey) ?? 1;
      final epList = (episodeList as List<dynamic>? ?? []).map((ep) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id']?.toString() ?? '';
        final containerExt = epMap['container_extension']?.toString() ?? 'mp4';
        final streamUrl =
            '${credentials.serverUrl}/series/${credentials.username}/${credentials.password}/$epId.$containerExt';

        return EpisodeEntity(
          id: 'ep-$epId',
          episodeNumber: epMap['episode_num'] as int? ?? 1,
          seasonNumber: seasonNum,
          title: epMap['title']?.toString() ?? 'Episodio ${epMap['episode_num']}',
          overview: epMap['info']?['plot']?.toString(),
          thumbnailUrl: epMap['info']?['movie_image']?.toString(),
          durationMinutes: int.tryParse(epMap['info']?['duration_secs']?.toString() ?? '') != null
              ? (int.parse(epMap['info']['duration_secs'].toString()) / 60).round()
              : 45,
          streamUrl: streamUrl,
        );
      }).toList();

      seasons.add(
        SeasonEntity(
          seasonNumber: seasonNum,
          name: 'Temporada $seasonNum',
          episodes: epList,
        ),
      );
    });

    seasons.sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));
    return seasons;
  }
}

final xtreamDatasourceProvider = Provider<XtreamCodesDatasource>((ref) {
  final dio = ref.watch(dioProvider);
  return XtreamCodesDatasource(dio: dio);
});
