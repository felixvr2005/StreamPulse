import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/header_profile.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../theme/presentation/providers/theme_providers.dart';
import '../../data/constants/curated_imdb_map.dart';
import '../../data/services/platform_catalog_service.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/entities/platform_badge.dart';
import '../../domain/services/media_deduplicator.dart';
import '../helpers/player_launch_coordinator.dart';
import '../providers/vod_providers.dart';
import '../widgets/platform_hub_cards.dart';
import '../widgets/trailer_dialog.dart';
import 'details_screen.dart';
import 'vod_player_screen.dart';

/// Hub Oficial de Plataforma con Catálogo Completo España, Cero Duplicados,
/// Separación Estricta Series/Películas y Reproductor Único IA.
class PlatformHubScreen extends ConsumerStatefulWidget {
  final PlatformBadge platform;

  const PlatformHubScreen({super.key, required this.platform});

  @override
  ConsumerState<PlatformHubScreen> createState() => _PlatformHubScreenState();
}

class _PlatformHubScreenState extends ConsumerState<PlatformHubScreen> {
  String _selectedFilter = 'Todo';
  bool _isGridView = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  int _totalOfficialCount = 0;
  String? _heroClearLogoUrl;
  MediaEntity? _heroItem;
  List<MediaEntity> _dynamicTop10 = [];
  List<MediaEntity> _dynamicPopularSeries = [];
  List<MediaEntity> _dynamicPopularMovies = [];
  List<MediaEntity> _dynamicActionTitles = [];
  List<MediaEntity> _dynamicSciFiTitles = [];
  List<MediaEntity> _dynamicComedyTitles = [];
  List<MediaEntity> _dynamicThrillerTitles = [];
  List<MediaEntity> _dynamicHorrorTitles = [];
  List<MediaEntity> _dynamicDramaTitles = [];
  List<MediaEntity> _dynamicAnimeTitles = [];
  List<MediaEntity> _dynamicDocTitles = [];
  List<MediaEntity> _searchResults = [];
  List<MediaEntity> _gridTitles = [];
  final Set<String> _gridSeenKeys = {};

  bool _isLoadingContent = true;
  bool _isLoadingMore = false;
  bool _hasMoreGridPages = true;
  bool _isSearching = false;
  int _gridPage = 1;

  String _formatCount(int count) {
    if (count <= 0) return '3.500';
    if (count >= 1000) {
      final str = count.toString();
      return '${str.substring(0, str.length - 3)}.${str.substring(str.length - 3)}';
    }
    return count.toString();
  }

  @override
  void initState() {
    super.initState();
    _initCatalog();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(PlatformHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.platform != widget.platform) {
      _selectedFilter = 'Todo';
      _isGridView = false;
      _searchQuery = '';
      _gridPage = 1;
      _hasMoreGridPages = true;
      _gridSeenKeys.clear();
      _initCatalog();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_isGridView &&
        !_isLoadingMore &&
        _hasMoreGridPages &&
        _searchQuery.isEmpty &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 400) {
      _loadMoreGridTitles();
    }
  }

  Map<String, dynamic> get _platformConfig {
    switch (widget.platform) {
      case PlatformBadge.netflix:
        return {
          'name': 'Netflix',
          'subtag': 'Series y películas originales en Castellano',
          'primaryColor': const Color(0xFFE50914),
          'backgroundColor': const Color(0xFF000000),
        };
      case PlatformBadge.primeVideo:
        return {
          'name': 'Prime Video',
          'subtag': 'Amazon Originals y gran cine en España',
          'primaryColor': const Color(0xFF00A8E1),
          'backgroundColor': const Color(0xFF0B141E),
        };
      case PlatformBadge.hboMax:
        return {
          'name': 'Max / HBO',
          'subtag': 'Series HBO, Warner Bros y DC',
          'primaryColor': const Color(0xFF5822B4),
          'backgroundColor': const Color(0xFF0D021A),
        };
      case PlatformBadge.crunchyroll:
        return {
          'name': 'Crunchyroll',
          'subtag': 'Anime japonés, shonen y simulcasts',
          'primaryColor': const Color(0xFFF47521),
          'backgroundColor': const Color(0xFF141519),
        };
      case PlatformBadge.disneyPlus:
        return {
          'name': 'Disney+',
          'subtag': 'Disney, Pixar, Marvel, Star Wars y Star',
          'primaryColor': const Color(0xFF113CCF),
          'backgroundColor': const Color(0xFF040714),
        };
      case PlatformBadge.appleTv:
        return {
          'name': 'Apple TV+',
          'subtag': 'Apple Originals en 4K HDR Castellano',
          'primaryColor': const Color(0xFF636366),
          'backgroundColor': const Color(0xFF000000),
        };
      case PlatformBadge.skyShowtime:
        return {
          'name': 'SkyShowtime',
          'subtag': 'Universal, Paramount+, Showtime y Sky Studios',
          'primaryColor': const Color(0xFF0A4D9B),
          'backgroundColor': const Color(0xFF050F1E),
        };
      case PlatformBadge.movistarPlus:
        return {
          'name': 'Movistar Plus+',
          'subtag': 'Originales españoles, estrenos de cine y series',
          'primaryColor': const Color(0xFF00579B),
          'backgroundColor': const Color(0xFF04101C),
        };
      case PlatformBadge.atresplayer:
        return {
          'name': 'Atresplayer',
          'subtag': 'Series españolas, originales y programas',
          'primaryColor': const Color(0xFFFF5E00),
          'backgroundColor': const Color(0xFF140800),
        };
      case PlatformBadge.filmin:
        return {
          'name': 'Filmin',
          'subtag': 'Cine independiente, europeo y grandes clásicos',
          'primaryColor': const Color(0xFF00FFA3),
          'backgroundColor': const Color(0xFF081410),
        };
      case PlatformBadge.rtvePlay:
        return {
          'name': 'RTVE Play',
          'subtag': 'Cine español, series históricas y documentales',
          'primaryColor': const Color(0xFFFF6B00),
          'backgroundColor': const Color(0xFF120B04),
        };
      default:
        return {
          'name': widget.platform.label,
          'subtag': 'Catálogo de cine y series en Castellano',
          'primaryColor': AppTheme.primary,
          'backgroundColor': const Color(0xFF121212),
        };
    }
  }

  List<MediaEntity> _getCuratedCatalog() {
    switch (widget.platform) {
      case PlatformBadge.netflix:
        return ref.read(netflixCatalogProvider);
      case PlatformBadge.primeVideo:
        return ref.read(primeVideoCatalogProvider);
      case PlatformBadge.hboMax:
        return ref.read(hboMaxCatalogProvider);
      case PlatformBadge.crunchyroll:
        return ref.read(crunchyrollCatalogProvider);
      case PlatformBadge.disneyPlus:
        return ref.read(disneyPlusCatalogProvider);
      default:
        return const [];
    }
  }

  Future<void> _initCatalog() async {
    final curated = MediaDeduplicator.deduplicate(_getCuratedCatalog());
    final initialClaimed = <String>{};
    final seedTop10 = MediaDeduplicator.deduplicate(curated.take(10), claimedKeys: initialClaimed);
    final seedSeries = MediaDeduplicator.enforceTypeFilter(curated, requiredType: MediaType.series, claimedKeys: initialClaimed);
    final seedMovies = MediaDeduplicator.enforceTypeFilter(curated, requiredType: MediaType.movie, claimedKeys: initialClaimed);
    setState(() {
      _gridTitles = List.from(curated);
      _heroItem = curated.isNotEmpty ? curated.first : null;
      _dynamicTop10 = seedTop10;
      _dynamicPopularSeries = seedSeries;
      _dynamicPopularMovies = seedMovies;
      _isLoadingContent = curated.isEmpty;
    });

    final service = ref.read(platformCatalogServiceProvider);
    final isAnime = widget.platform == PlatformBadge.crunchyroll;

    try {
      final futures = await Future.wait([
        service.fetchTotalCatalogCount(widget.platform),
        service.fetchTop10(widget.platform),
        service.fetchPlatformBatch(platform: widget.platform, isMovie: false, startPage: 1, pageCount: 2),
        if (!isAnime)
          service.fetchPlatformBatch(platform: widget.platform, isMovie: true, startPage: 1, pageCount: 2)
        else
          Future.value(const <MediaEntity>[]),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Acción', page: 1),
        service.fetchCombinedGenreCarousel(
          platform: widget.platform,
          genre: isAnime ? 'Anime' : 'Ciencia Ficción',
          page: 1,
        ),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Comedia', page: 1),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Terror', page: 1),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Suspense', page: 1),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Drama', page: 1),
        isAnime
            ? service.fetchPlatformTitles(platform: widget.platform, isMovie: false, page: 1, genre: 'Anime')
            : Future.value(const <MediaEntity>[]),
        service.fetchCombinedGenreCarousel(platform: widget.platform, genre: 'Documental', page: 1),
      ]);

      if (!mounted) return;

      final totalCount = futures[0] as int;
      final rawTop10 = futures[1] as List<MediaEntity>;
      final rawSeries = (futures[2] as List<MediaEntity>).where((m) => m.isSeries).toList();
      final rawMovies = (futures[3] as List<MediaEntity>).where((m) => m.isMovie).toList();

      // Deduplicación estricta entre carruseles de esta pantalla (cero títulos repetidos)
      final screenClaimed = <String>{};
      final top10 = MediaDeduplicator.deduplicate(
        rawTop10.isNotEmpty ? rawTop10 : curated.take(10),
        claimedKeys: screenClaimed,
      );
      final popSeries = MediaDeduplicator.enforceTypeFilter(
        rawSeries,
        requiredType: MediaType.series,
        claimedKeys: screenClaimed,
      );
      final popMovies = MediaDeduplicator.enforceTypeFilter(
        rawMovies,
        requiredType: MediaType.movie,
        claimedKeys: screenClaimed,
      );

      final action = MediaDeduplicator.deduplicate(futures[4] as List<MediaEntity>, claimedKeys: screenClaimed);
      final scifi = MediaDeduplicator.deduplicate(futures[5] as List<MediaEntity>, claimedKeys: screenClaimed);
      final comedy = MediaDeduplicator.deduplicate(futures[6] as List<MediaEntity>, claimedKeys: screenClaimed);
      final horror = MediaDeduplicator.deduplicate(futures[7] as List<MediaEntity>, claimedKeys: screenClaimed);
      final thriller = MediaDeduplicator.deduplicate(futures[8] as List<MediaEntity>, claimedKeys: screenClaimed);
      final drama = MediaDeduplicator.deduplicate(futures[9] as List<MediaEntity>, claimedKeys: screenClaimed);
      final anime = MediaDeduplicator.deduplicate(futures[10] as List<MediaEntity>, claimedKeys: screenClaimed);
      final doc = MediaDeduplicator.deduplicate(futures[11] as List<MediaEntity>, claimedKeys: screenClaimed);

      _gridSeenKeys.clear();
      final combinedGrid = MediaDeduplicator.deduplicate(
        [
          ...curated,
          ...rawTop10,
          ...rawSeries,
          ...rawMovies,
          ...(futures[4] as List<MediaEntity>),
          ...(futures[5] as List<MediaEntity>),
          ...(futures[6] as List<MediaEntity>),
          ...(futures[7] as List<MediaEntity>),
          ...(futures[8] as List<MediaEntity>),
          ...(futures[9] as List<MediaEntity>),
          ...(futures[10] as List<MediaEntity>),
          ...(futures[11] as List<MediaEntity>),
        ],
        claimedKeys: _gridSeenKeys,
      );

      final chosenHero = _heroItem ??
          (top10.isNotEmpty ? top10.first : (combinedGrid.isNotEmpty ? combinedGrid.first : null));

      setState(() {
        _totalOfficialCount = totalCount;
        _heroItem = chosenHero;
        _dynamicTop10 = top10;
        _dynamicPopularSeries = popSeries;
        _dynamicPopularMovies = popMovies;
        _dynamicActionTitles = action;
        _dynamicSciFiTitles = scifi;
        _dynamicComedyTitles = comedy;
        _dynamicHorrorTitles = horror;
        _dynamicThrillerTitles = thriller;
        _dynamicDramaTitles = drama;
        _dynamicAnimeTitles = anime;
        _dynamicDocTitles = doc;
        _gridTitles = combinedGrid;
        _isLoadingContent = false;
      });

      if (chosenHero != null) {
        final clearLogo = await service.fetchClearLogoUrl(chosenHero);
        if (mounted && clearLogo != null) {
          setState(() => _heroClearLogoUrl = clearLogo);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingContent = false);
    }
  }

  Future<void> _onFilterSelected(String label) async {
    setState(() {
      _selectedFilter = label;
      _gridPage = 1;
      _hasMoreGridPages = true;
      _isGridView = label != 'Todo';
    });
    if (_isGridView && label != 'Top 10') {
      await _fetchPageForFilter(reset: true);
    }
  }

  Future<void> _fetchPageForFilter({bool reset = false}) async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    if (reset) {
      _gridPage = 1;
    } else {
      _gridPage += 2;
    }

    final service = ref.read(platformCatalogServiceProvider);
    final isAnime = widget.platform == PlatformBadge.crunchyroll;
    final genreParam = (_selectedFilter != 'Todo' &&
            _selectedFilter != 'Series' &&
            _selectedFilter != 'Películas' &&
            _selectedFilter != 'Top 10')
        ? _selectedFilter
        : null;

    final fetchSeries = _selectedFilter != 'Películas';
    final fetchMovies = !isAnime && _selectedFilter != 'Series';

    try {
      final results = await Future.wait([
        if (fetchSeries)
          service.fetchPlatformBatch(
            platform: widget.platform,
            isMovie: false,
            startPage: _gridPage,
            pageCount: 2,
            genre: genreParam,
          )
        else
          Future.value(const <MediaEntity>[]),
        if (fetchMovies)
          service.fetchPlatformBatch(
            platform: widget.platform,
            isMovie: true,
            startPage: _gridPage,
            pageCount: 2,
            genre: genreParam,
          )
        else
          Future.value(const <MediaEntity>[]),
      ]);

      if (!mounted) return;
      final series = results[0];
      final movies = results[1];
      if (series.isEmpty && movies.isEmpty) {
        setState(() {
          _hasMoreGridPages = false;
          _isLoadingMore = false;
        });
        return;
      }

      if (reset) {
        _gridSeenKeys.clear();
        final fresh = MediaDeduplicator.interleaveUnique(series, movies, claimedKeys: _gridSeenKeys);
        setState(() {
          _gridTitles = fresh;
          _isLoadingMore = false;
        });
      } else {
        final newItems = MediaDeduplicator.interleaveUnique(series, movies, claimedKeys: _gridSeenKeys);
        setState(() {
          _gridTitles = [..._gridTitles, ...newItems];
          _isLoadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _loadMoreGridTitles() => _fetchPageForFilter(reset: false);

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    setState(() => _isSearching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      final trimmed = query.trim();
      final results = await ref.read(platformCatalogServiceProvider).searchPlatformCatalog(
            platform: widget.platform,
            query: trimmed,
          );
      if (!mounted || _searchQuery.trim() != trimmed) return;
      setState(() {
        _searchResults = MediaDeduplicator.deduplicate(results);
        _isSearching = false;
      });
    });
  }

  String _extractImdbId(MediaEntity media) =>
      CuratedImdbDirectory.extractDirect(media);

  bool _isRealDirectStream(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final lower = url.toLowerCase().trim();
    const blocked = [
      'vm7nh0kl', 'cph-p2p-msl', 'tears-of-steel', 'test/master.m3u8',
      'vidsrc', 'vidlink', 'autoembed', 'multiembed', '/embed/',
    ];
    if (blocked.any(lower.contains)) return false;
    return lower.contains('.m3u8') || lower.contains('.mp4') || lower.contains('.ts');
  }

  void _playMediaDirect(MediaEntity media) async {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    await PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
      navigator,
      () async {
        final directUrl = _isRealDirectStream(media.streamUrl)
            ? media.streamUrl
            : (media.isSeries && media.seasons.isNotEmpty && media.seasons.first.episodes.isNotEmpty
                ? (_isRealDirectStream(media.seasons.first.episodes.first.streamUrl)
                    ? media.seasons.first.episodes.first.streamUrl
                    : null)
                : null);

        if (directUrl != null) {
          return MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(
              title: media.title,
              sources: [
                StreamSource(label: 'Servidor Ultra HD', url: directUrl, headerProfile: HeaderProfile.standard),
              ],
              logoUrl: media.logoUrl,
              posterUrl: media.posterUrl ?? media.backdropUrl,
              seriesImdbId: _extractImdbId(media),
            ),
          );
        }

        var imdbId = _extractImdbId(media);
        if (imdbId.isEmpty) {
          imdbId = await ref.read(platformCatalogServiceProvider).resolveImdbId(media);
        }
        if (imdbId.isEmpty) {
          if (mounted) {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailsScreen(media: media)));
          }
          return null;
        }
        return MaterialPageRoute<void>(
          builder: (_) => VodPlayerScreen(
            title: media.title,
            imdbId: imdbId,
            seasonNumber: media.isSeries ? 1 : null,
            episodeNumber: media.isSeries ? 1 : null,
            preferredLanguage: 'es',
            posterUrl: media.posterUrl,
            backdropUrl: media.backdropUrl,
          ),
        );
      },
    );
  }

  void _openDetails(MediaEntity media) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailsScreen(media: media)));
  }

  void _openTrailer(MediaEntity media) {
    TrailerDialog.show(
      context,
      title: media.title,
      youtubeKey: media.trailerYoutubeKey,
      imdbId: _extractImdbId(media),
      mediaId: media.id,
      isSeries: media.isSeries,
    );
  }

  List<MediaEntity> _getFilteredGridTitles() {
    if (_selectedFilter == 'Series') return _gridTitles.where((m) => m.isSeries).toList();
    if (_selectedFilter == 'Películas') return _gridTitles.where((m) => m.isMovie).toList();
    if (_selectedFilter == 'Top 10') return _dynamicTop10;
    return _gridTitles;
  }

  @override
  Widget build(BuildContext context) {
    final themeConfig = ref.watch(themeConfigProvider);
    final config = _platformConfig;
    final primaryColor = config['primaryColor'] as Color;
    final bg = themeConfig.oledPureBlack ? AppColors.oledBlack : config['backgroundColor'] as Color;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildTopAppBar(config, primaryColor, bg),
            Expanded(child: _buildBody(config, primaryColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(Map<String, dynamic> config, Color primaryColor, Color bg) {
    return Container(
      color: bg,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 6, left: 12, right: 12, bottom: 6),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () => Navigator.of(context).pop(),
          ),
          if (widget.platform.logoUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: OptimizedNetworkImage(
                imageUrl: widget.platform.logoUrl!,
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config['name'] as String,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${_formatCount(_totalOfficialCount)} títulos España • Castellano',
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                  maxLines: 1,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(_isGridView ? Icons.view_carousel_rounded : Icons.grid_view_rounded, color: Colors.white),
            tooltip: _isGridView ? 'Ver Carruseles' : 'Ver Cuadrícula',
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(Map<String, dynamic> config, Color primaryColor) {
    final filters = widget.platform == PlatformBadge.crunchyroll
        ? const ['Todo', 'Top 10', 'Series', 'Acción', 'Comedia', 'Terror', 'Suspense', 'Drama']
        : const [
            'Todo', 'Series', 'Películas', 'Top 10', 'Acción',
            'Comedia', 'Terror', 'Suspense', 'Ciencia Ficción', 'Drama', 'Documental',
          ];

    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Buscar en ${config['name']}...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 18),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
          ),
        ),
        if (_searchQuery.isEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: filters.map((label) {
                  final selected = _selectedFilter == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.white70, fontSize: 11)),
                      selected: selected,
                      selectedColor: primaryColor,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      onSelected: (_) => _onFilterSelected(label),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        if (_isLoadingContent)
          const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.all(50), child: Center(child: CircularProgressIndicator())),
          )
        else if (_searchQuery.isNotEmpty) ...[
          if (_isSearching)
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
            )
          else
            PlatformHubCatalogGrid(items: _searchResults, primaryColor: primaryColor, onItemTap: _playMediaDirect),
        ] else if (_isGridView) ...[
          PlatformHubCatalogGrid(
            items: _getFilteredGridTitles(),
            primaryColor: primaryColor,
            onItemTap: _playMediaDirect,
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator())),
            ),
        ] else ...[
          if (_heroItem != null)
            SliverToBoxAdapter(
              child: PlatformHubHeroBillboard(
                item: _heroItem!,
                clearLogoUrl: _heroClearLogoUrl,
                platform: widget.platform,
                subtag: config['subtag'] as String,
                primaryColor: primaryColor,
                onPlay: () => _playMediaDirect(_heroItem!),
                onTrailer: () => _openTrailer(_heroItem!),
                onDetails: () => _openDetails(_heroItem!),
              ),
            ),
          SliverToBoxAdapter(
            child: PlatformHubTop10Row(items: _dynamicTop10, primaryColor: primaryColor, onItemTap: _playMediaDirect),
          ),
          for (final rail in [
            ('Series Más Vistas en España', _dynamicPopularSeries),
            ('Películas Destacadas', _dynamicPopularMovies),
            ('Acción y Aventura', _dynamicActionTitles),
            ('Suspense y Thriller', _dynamicThrillerTitles),
            ('Comedias y Humor', _dynamicComedyTitles),
            ('Terror y Misterio', _dynamicHorrorTitles),
            (widget.platform == PlatformBadge.crunchyroll ? 'Sagas Shonen y Seinen' : 'Ciencia Ficción y Fantasía', _dynamicSciFiTitles),
            ('Dramas Aclamados', _dynamicDramaTitles),
            if (widget.platform == PlatformBadge.crunchyroll)
              ('Anime y Animación', _dynamicAnimeTitles),
            ('Documentales', _dynamicDocTitles),
          ])
            if (rail.$2.isNotEmpty)
              SliverToBoxAdapter(
                child: PlatformHubThematicCarousel(
                  title: rail.$1,
                  items: rail.$2,
                  primaryColor: primaryColor,
                  onItemTap: _playMediaDirect,
                ),
              ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _isGridView = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.grid_view_rounded, size: 18),
                label: Text('Ver Catálogo Completo (${_formatCount(_totalOfficialCount)} títulos)'),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
