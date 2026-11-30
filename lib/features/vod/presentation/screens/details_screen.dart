import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/header_profile.dart';
import '../../../favorites/presentation/providers/watch_progress_providers.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../data/constants/curated_imdb_map.dart';
import '../../data/services/platform_catalog_service.dart';
import '../../data/services/tmdb_service.dart';
import '../../domain/entities/episode_entity.dart';
import '../../domain/entities/media_entity.dart';
import '../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../metadata_language/presentation/providers/metadata_language_providers.dart';
import '../../../metadata_language/presentation/widgets/metadata_language_selector_sheet.dart';
import '../../../player/presentation/widgets/media_language_preferences_sheet.dart';
import '../helpers/player_launch_coordinator.dart';
import '../helpers/series_episode_hydrator.dart';
import '../widgets/episode_list_tile.dart';
import '../widgets/media_download_action_button.dart';
import '../widgets/media_format_badge_overlay.dart';
import '../widgets/subtitles_sheet.dart';
import '../widgets/trailer_dialog.dart';
import 'vod_player_screen.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  final MediaEntity media;
  final Dio? dioClient;

  const DetailsScreen({super.key, required this.media, this.dioClient});

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  late MediaEntity _currentMedia;
  int _selectedSeasonIndex = 0;
  String? _translatedOverview;
  bool _isLoadingSynopsis = false;
  String? _prefetchedImdbId;
  CancelToken? _prefetchCancelToken;

  @override
  void initState() {
    super.initState();
    _currentMedia = widget.media;
    _startPredictivePrefetch();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final activeLang = ref.read(activeMetadataLanguageCodeProvider);
      if (activeLang != 'es-ES') {
        _refreshSynopsis(activeLang);
      }
    });
  }

  @override
  void dispose() {
    _prefetchCancelToken?.cancel('DetailsScreen disposed');
    super.dispose();
  }

  void _startPredictivePrefetch() {
    if (_currentMedia.logoUrl == null || _currentMedia.logoUrl!.isEmpty) {
      Future<void>.microtask(() async {
        try {
          final dynamic maybeFuture =
              ref.read(platformCatalogServiceProvider).fetchClearLogoUrl(
                    _currentMedia,
                  );
          if (maybeFuture is Future<String?>) {
            final logo = await maybeFuture;
            if (mounted && logo != null && logo.isNotEmpty) {
              setState(() => _currentMedia = _currentMedia.copyWith(logoUrl: logo));
            }
          }
        } catch (_) {}
      });
    }
    final direct = _extractImdbId(widget.media);
    if (direct.isNotEmpty) {
      _prefetchedImdbId = direct;
      _checkVodServerHealth(direct);
      _hydrateEpisodesIfNeeded(direct);
      return;
    }
    ref.read(platformCatalogServiceProvider).resolveImdbId(widget.media).then((id) {
      if (mounted && id.isNotEmpty) {
        _prefetchedImdbId = id;
        _checkVodServerHealth(id);
        _hydrateEpisodesIfNeeded(id);
      }
    }).catchError((_) {});
  }

  void _hydrateEpisodesIfNeeded(String imdbId) {
    if (!_currentMedia.isSeries) return;
    SeriesEpisodeHydrator.hydrateSeasons(imdbId: imdbId, dioClient: widget.dioClient).then((hydrated) {
      if (mounted && hydrated != null && hydrated.isNotEmpty) {
        setState(() {
          _currentMedia = _currentMedia.copyWith(seasons: hydrated);
          _selectedSeasonIndex = _selectedSeasonIndex.clamp(0, hydrated.length - 1);
        });
      }
    }).catchError((_) {});
  }

  Future<void> _checkVodServerHealth(String imdbId) async {
    final isCustomDio = widget.dioClient != null;
    final dio = widget.dioClient ??
        Dio(BaseOptions(connectTimeout: const Duration(seconds: 2), receiveTimeout: const Duration(seconds: 2)));
    _prefetchCancelToken = CancelToken();
    try {
      final isSeries = widget.media.isSeries;
      final testUrl = isSeries
          ? 'https://embed69.org/f/$imdbId-1x01'
          : 'https://embed69.org/f/$imdbId';
      await dio.head(testUrl, cancelToken: _prefetchCancelToken);
    } catch (_) {
    } finally {
      if (!isCustomDio) dio.close(force: false);
    }
  }

  Future<void> _refreshSynopsis(String languageCode) async {
    setState(() => _isLoadingSynopsis = true);
    try {
      final tmdbService = ref.read(tmdbServiceProvider);
      final metadata = await tmdbService.searchMediaMetadata(
        widget.media.title,
        language: languageCode,
      );
      final rawOverview = (metadata?['overview'] as String?)?.trim();
      if (mounted &&
          rawOverview != null &&
          rawOverview.isNotEmpty &&
          rawOverview != 'Sin sinopsis disponible.') {
        setState(() {
          _translatedOverview = rawOverview;
          _isLoadingSynopsis = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoadingSynopsis = false);
    }
  }

  String _extractImdbId(MediaEntity media) =>
      CuratedImdbDirectory.extractDirect(media);

  bool _isRealDirectStream(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final lower = url.toLowerCase().trim();
    const blocked = ['vm7nh0kl', 'cph-p2p-msl', 'tears-of-steel', 'test/master.m3u8', 'vidsrc', 'vidlink', 'autoembed', 'multiembed', '/embed/'];
    if (blocked.any((b) => lower.contains(b))) return false;
    return lower.contains('.m3u8') || lower.contains('.mp4') || lower.contains('.ts');
  }

  void _playMedia({
    required String title,
    String? streamUrl,
    int? seasonNumber,
    int? episodeNumber,
  }) async {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    await PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
      navigator,
      () async {
        if (_isRealDirectStream(streamUrl)) {
          final savedProgress = await ref
              .read(watchProgressProvider.notifier)
              .getProgress(streamUrl!);
          final multiSources = <StreamSource>[
            StreamSource(
              label: 'Servidor 1 (Ultra HD Direct HLS)',
              url: streamUrl,
              headerProfile: HeaderProfile.standard,
            ),
          ];
          return MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              title: title,
              sources: multiSources,
              initialPositionInSeconds: savedProgress?.positionInSeconds ?? 0,
              logoUrl: _currentMedia.logoUrl,
              posterUrl: _currentMedia.posterUrl ?? _currentMedia.backdropUrl,
            ),
          );
        }

        var imdbId = _prefetchedImdbId ?? _extractImdbId(_currentMedia);
        if (imdbId.isEmpty) {
          if (mounted) _showResolvingFeedback();
          try {
            imdbId = await ref
                .read(platformCatalogServiceProvider)
                .resolveImdbId(_currentMedia);
            _prefetchedImdbId = imdbId;
          } catch (_) {
          } finally {
            if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
          }
        }

        if (imdbId.isEmpty) {
          if (mounted) _showNoSourceSnackbar();
          return null;
        }

        final realStream = _isRealDirectStream(_currentMedia.streamUrl)
            ? _currentMedia.streamUrl
            : null;
        return MaterialPageRoute<void>(
          builder: (_) => VodPlayerScreen(
            title: title,
            imdbId: imdbId,
            seasonNumber: seasonNumber,
            episodeNumber: episodeNumber,
            nativeStreamUrl: realStream,
            preferredLanguage: 'es',
            posterUrl: _currentMedia.posterUrl,
            backdropUrl: _currentMedia.backdropUrl,
          ),
        );
      },
    );
  }

  void _showResolvingFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          const SizedBox(width: 10),
          Expanded(child: Text('Iniciando "${widget.media.title}"...', style: const TextStyle(fontSize: 13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        backgroundColor: const Color(0xFF1E1E1E), duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showNoSourceSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('No se encontró fuente de reproducción para este título.'),
      backgroundColor: Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(activeMetadataLanguageCodeProvider, (prev, next) {
      if (prev != null && prev != next) {
        _refreshSynopsis(next);
      }
    });

    final media = _currentMedia;
    final backdropUrl = media.backdropUrl ?? media.posterUrl;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Cabecera Parallax con póster/backdrop y gradiente (Prompt 7)
          SliverAppBar(
            expandedHeight: 340.0,
            pinned: true,
            backgroundColor: bg,
            leading: IconButton(
              tooltip: 'Volver',
              icon: const CircleAvatar(
                backgroundColor: Colors.black54,
                child: Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (backdropUrl != null)
                    CachedNetworkImage(
                      imageUrl: backdropUrl,
                      httpHeaders: kIsWeb ? null : const {'User-Agent': 'Mozilla/5.0'},
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          Container(color: const Color(0xFF222222)),
                    )
                  else
                    Container(color: const Color(0xFF222222)),
                  // Gradiente oscuro inferior y superior
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black54,
                            Colors.transparent,
                            Colors.black87,
                            bg,
                          ],
                          stops: const [0.0, 0.3, 0.75, 1.0],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Metadatos, Sinopsis y Badge de Plataforma
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge de plataforma (Netflix, HBO, Prime, Disney+)
                  Builder(
                    builder: (context) {
                      final formatInfo = media.resolvedFormatInfo;
                      return Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Color(media.platform.colorValue),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              media.platform.label.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (media.releaseYear != null)
                            Text(
                              '${media.releaseYear}',
                              style: const TextStyle(color: Colors.white60, fontSize: 13),
                            ),
                          const SizedBox(width: 10),
                          if (media.rating > 0)
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  media.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          if (formatInfo.hasAnyBadge) ...[
                            const SizedBox(width: 10),
                            Flexible(
                              child: MediaFormatBadgeOverlay(
                                formatInfo: formatInfo,
                                maxBadges: 4,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Logotipo oficial PNG transparente (ClearLogo) si está disponible
                  if (media.logoUrl != null && media.logoUrl!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: CachedNetworkImage(
                        imageUrl: media.logoUrl!,
                        height: 54,
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.contain,
                        errorWidget: (context, url, error) => const SizedBox.shrink(),
                      ),
                    ),

                  // Título principal
                  Text(
                    media.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fila de acciones principales: Reproducción & Tráiler Oficial (Stremio Mejorado)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18.0),
                    child: Row(
                      children: [
                        if (media.isMovie || media.isSeries)
                          Expanded(flex: 3, child: SizedBox(height: 48, child: _buildPlayButton(media))),
                        const SizedBox(width: 8),
                        // Botón de Tráiler Oficial
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () {
                                final imdb = _prefetchedImdbId ?? _extractImdbId(media);
                                TrailerDialog.show(
                                  context, title: media.title, youtubeKey: media.trailerYoutubeKey,
                                  imdbId: imdb, mediaId: media.id, isSeries: media.isSeries,
                                );
                              },
                              icon: const Icon(Icons.movie_creation_outlined, color: Color(0xFFE50914), size: 20),
                              label: const Text('Tráiler', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          style: _actionIconBtnStyle,
                          tooltip: 'Explorar Subtítulos (OpenSubtitles Sandbox)',
                          onPressed: () {
                            final imdb = _prefetchedImdbId ?? _extractImdbId(media);
                            final isSeries = media.isSeries || media.seasons.isNotEmpty;
                            showModalBottomSheet(
                              context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
                              builder: (_) => SubtitlesSheet(
                                title: media.title, type: isSeries ? 'series' : 'movie',
                                imdbId: imdb,
                                season: isSeries ? (_selectedSeasonIndex + 1) : null,
                                episode: isSeries ? 1 : null,
                                onSubtitleSelected: (track) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text('Pista disponible: ${track.label} [${track.langCode}]'),
                                    duration: const Duration(seconds: 2),
                                  ));
                                },
                              ),
                            );
                          },
                          icon: const Icon(Icons.subtitles_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          style: _actionIconBtnStyle,
                          tooltip: 'Idioma de Audio y Subtítulos Automáticos',
                          onPressed: () => MediaLanguagePreferencesSheet.show(context),
                          icon: const Icon(Icons.tune_rounded, color: Color(0xFF00FFA3), size: 22),
                        ),
                      ],
                    ),
                  ),

                  // Botón de Descarga Offline para Películas
                  if (media.isMovie && (media.streamUrl != null && media.streamUrl!.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: MediaDownloadActionButton(
                          id: 'movie_${media.id}',
                          url: media.streamUrl!,
                          title: media.title,
                          posterUrl: media.posterUrl,
                          mediaType: 'movie',
                          isCompact: false,
                          onTap: () => _playMedia(title: media.title, streamUrl: media.streamUrl),
                          onDownloadStarted: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Descargando "${media.title}" para ver offline'),
                                action: SnackBarAction(
                                  label: 'Ver Descargas',
                                  textColor: const Color(0xFF00FFA3),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const DownloadsScreen()),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  // Insignia de contenido verificado
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, color: Colors.greenAccent, size: 16),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Contenido Completo 100% • Español & Subtítulos • Sin Anuncios',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Sinopsis con selector rápido de idioma de metadatos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sinopsis',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Consumer(
                        builder: (context, ref, _) {
                          final activeLang = ref.watch(activeMetadataLanguageProvider);
                          return InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () async {
                              await MetadataLanguageSelectorSheet.show(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF222630),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white24, width: 0.8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    activeLang.flagEmoji,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    activeLang.code.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.translate_rounded,
                                    color: Color(0xFF00FFA3),
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_isLoadingSynopsis)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF00FFA3),
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      _translatedOverview ?? media.overview ?? 'Sin sinopsis disponible.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Selector de temporadas para Series
                  if (media.isSeries && media.seasons.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Episodios',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Dropdown de temporada
                        DropdownButton<int>(
                          value: _selectedSeasonIndex,
                          dropdownColor: const Color(0xFF222222),
                          underline: const SizedBox.shrink(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          items: List.generate(
                            media.seasons.length,
                            (index) => DropdownMenuItem(
                              value: index,
                              child: Text(media.seasons[index].name),
                            ),
                          ),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSeasonIndex = val);
                          },
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 24),
                  ],
                ],
              ),
            ),
          ),

          // 3. Lista de episodios con miniaturas y duración (Prompt 7)
          if (media.isSeries && media.seasons.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, epIndex) {
                  final season = media.seasons[_selectedSeasonIndex];
                  final episode = season.episodes[epIndex];

                  return _buildEpisodeItem(episode, media.title);
                },
                childCount: media.seasons[_selectedSeasonIndex].episodes.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  ButtonStyle get _actionIconBtnStyle => IconButton.styleFrom(
        backgroundColor: Colors.white12,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
        ),
        fixedSize: const Size(48, 48),
      );

  Widget _buildPlayButton(MediaEntity media) {
    final currentYear = DateTime.now().year;
    final isFutureRelease = media.releaseYear != null &&
        media.releaseYear! > currentYear &&
        (media.streamUrl == null || media.streamUrl!.isEmpty);
    final style = ElevatedButton.styleFrom(
      backgroundColor: isFutureRelease ? const Color(0xFF22222E) : Colors.white,
      foregroundColor: isFutureRelease ? Colors.white : Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    if (isFutureRelease) {
      return ElevatedButton.icon(
        style: style,
        onPressed: () {
          final imdb = _prefetchedImdbId ?? _extractImdbId(media);
          TrailerDialog.show(
            context, title: media.title, youtubeKey: media.trailerYoutubeKey,
            imdbId: imdb, mediaId: media.id, isSeries: media.isSeries,
          );
        },
        icon: const Icon(Icons.movie_creation_outlined, color: Color(0xFFE50914), size: 20),
        label: Text('Estreno ${media.releaseYear} • Tráiler',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }
    if (media.isMovie) {
      return ElevatedButton.icon(
        style: style,
        onPressed: () => _playMedia(title: media.title, streamUrl: media.streamUrl),
        icon: const Icon(Icons.play_arrow, size: 22),
        label: Text(context.tr('player.play'),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }
    if (media.isSeries) {
      final hasEp = media.seasons.isNotEmpty && media.seasons.first.episodes.isNotEmpty;
      final firstEpUrl = hasEp ? media.seasons.first.episodes.first.streamUrl : media.streamUrl;
      return ElevatedButton.icon(
        style: style,
        onPressed: () => _playMedia(
          title: '${media.title} - T1:E1',
          streamUrl: firstEpUrl,
          seasonNumber: 1,
          episodeNumber: 1,
        ),
        icon: const Icon(Icons.play_arrow, size: 20),
        label: Text('${context.tr('player.play')} T1:E1',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildEpisodeItem(EpisodeEntity episode, String seriesTitle) {
    return EpisodeListTile(
      episode: episode,
      seriesTitle: seriesTitle,
      onTap: () => _playMedia(
        title: '$seriesTitle - T${episode.seasonNumber}:E${episode.episodeNumber} ${episode.title}',
        streamUrl: episode.streamUrl,
        seasonNumber: episode.seasonNumber,
        episodeNumber: episode.episodeNumber,
      ),
    );
  }
}
