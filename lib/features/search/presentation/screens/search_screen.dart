import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../../../vod/presentation/screens/details_screen.dart';
import '../../domain/entities/search_result_item.dart';
import '../providers/search_notifier.dart';
import '../providers/unified_search_notifier.dart';
import '../providers/unified_search_state.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    ref.read(unifiedSearchNotifierProvider.notifier).onQueryChanged(query);
    ref.read(searchNotifierProvider.notifier).onQueryChanged(query);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(unifiedSearchNotifierProvider.notifier).clear();
    ref.read(searchNotifierProvider.notifier).clear();
  }

  void _playChannel(ChannelEntity channel) {
    PlayerLaunchCoordinator.instance.pushPlayerRoute(
      Navigator.of(context),
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerScreen(
          title: channel.name,
          sources: [
            StreamSource(
              label: 'Señal en Directo',
              url: channel.urlStream,
            ),
          ],
          logoUrl: channel.urlLogo,
          posterUrl: channel.urlLogo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isQueryEmpty =
        ref.watch(searchNotifierProvider.select((s) => s.isEmpty));
    final isLoading =
        ref.watch(searchNotifierProvider.select((s) => s.isLoading));
    final matchedChannels =
        ref.watch(searchNotifierProvider.select((s) => s.matchedChannels));
    final matchedVod =
        ref.watch(searchNotifierProvider.select((s) => s.matchedVod));
    final selectedTab =
        ref.watch(unifiedSearchNotifierProvider.select((s) => s.selectedTab));
    final epgResults =
        ref.watch(unifiedSearchNotifierProvider.select((s) => s.epgResults));
    final sportsResults =
        ref.watch(unifiedSearchNotifierProvider.select((s) => s.sportsResults));

    final totalMatches = matchedChannels.length + matchedVod.length;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181818),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Buscar canales, fútbol, F1, películas...',
            hintStyle: TextStyle(color: Colors.white38),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white70),
              onPressed: _clearSearch,
            ),
        ],
      ),
      body: isQueryEmpty
          ? _buildEmptyPrompt()
          : isLoading && totalMatches == 0
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                )
              : totalMatches == 0 &&
                      epgResults.isEmpty &&
                      sportsResults.isEmpty
                  ? _buildNoResults()
                  : _buildResultsView(
                      selectedTab: selectedTab,
                      totalMatches: totalMatches,
                      matchedVod: matchedVod,
                      matchedChannels: matchedChannels,
                      epgResults: epgResults,
                      sportsResults: sportsResults,
                    ),
    );
  }

  Widget _buildEmptyPrompt() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, size: 64, color: Colors.white12),
          SizedBox(height: 12),
          Text(
            'Escribe para buscar en series, películas, fútbol, F1 y canales',
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sentiment_dissatisfied, size: 54, color: Colors.white24),
          SizedBox(height: 12),
          Text(
            'No se encontraron coincidencias',
            style: TextStyle(color: Colors.white60, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView({
    required SearchTab selectedTab,
    required int totalMatches,
    required List<MediaEntity> matchedVod,
    required List<ChannelEntity> matchedChannels,
    required List<SearchResultItem> epgResults,
    required List<SearchResultItem> sportsResults,
  }) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _buildCategoryTabs(
            selectedTab: selectedTab,
            totalCount: totalMatches,
            vodCount: matchedVod.length,
            channelCount: matchedChannels.length,
            epgCount: epgResults.length,
            sportsCount: sportsResults.length,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Text(
              'Resultados encontrados ($totalMatches)',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        if ((selectedTab == SearchTab.all || selectedTab == SearchTab.vod) &&
            matchedVod.isNotEmpty) ...[
          _buildSectionHeader('PELÍCULAS & SERIES (VOD)', AppTheme.primary),
          _buildVodList(matchedVod),
          const SliverToBoxAdapter(
            child: Divider(color: Colors.white12, height: 24),
          ),
        ],
        if ((selectedTab == SearchTab.all ||
                selectedTab == SearchTab.channels) &&
            matchedChannels.isNotEmpty) ...[
          _buildSectionHeader('CANALES EN DIRECTO & DEPORTES', Colors.greenAccent),
          _buildChannelsList(matchedChannels),
          const SliverToBoxAdapter(
            child: Divider(color: Colors.white12, height: 24),
          ),
        ],
        if ((selectedTab == SearchTab.all || selectedTab == SearchTab.epg) &&
            epgResults.isNotEmpty) ...[
          _buildSectionHeader('GUÍA TV (EPG)', Colors.amberAccent),
          _buildEpgList(epgResults),
          const SliverToBoxAdapter(
            child: Divider(color: Colors.white12, height: 24),
          ),
        ],
        if ((selectedTab == SearchTab.all ||
                selectedTab == SearchTab.sports) &&
            sportsResults.isNotEmpty) ...[
          _buildSectionHeader('EVENTOS DEPORTIVOS', Colors.redAccent),
          _buildSportsList(sportsResults),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 12,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs({
    required SearchTab selectedTab,
    required int totalCount,
    required int vodCount,
    required int channelCount,
    required int epgCount,
    required int sportsCount,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          _buildFilterChip('Todos ($totalCount)', SearchTab.all, selectedTab),
          const SizedBox(width: 8),
          _buildFilterChip('VOD ($vodCount)', SearchTab.vod, selectedTab),
          const SizedBox(width: 8),
          _buildFilterChip(
              'Canales ($channelCount)', SearchTab.channels, selectedTab),
          const SizedBox(width: 8),
          _buildFilterChip('EPG ($epgCount)', SearchTab.epg, selectedTab),
          const SizedBox(width: 8),
          _buildFilterChip(
              'Deportes ($sportsCount)', SearchTab.sports, selectedTab),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    SearchTab tab,
    SearchTab activeSelectedTab,
  ) {
    final isSelected = tab == activeSelectedTab;
    return GestureDetector(
      onTap: () {
        ref.read(unifiedSearchNotifierProvider.notifier).selectTab(tab);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : const Color(0xFF222222),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.white12,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildVodList(List<MediaEntity> matchedVod) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final media = matchedVod[index];
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: media.posterUrl != null
                  ? OptimizedNetworkImage(
                      imageUrl: media.posterUrl!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.movie, color: Colors.white24),
            ),
            title: Text(
              media.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${media.platform.label} • ${media.genre} • ${media.releaseYear ?? ""}',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
            trailing:
                const Icon(Icons.chevron_right, color: Colors.white54),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailsScreen(media: media),
                ),
              );
            },
          );
        },
        childCount: matchedVod.length,
      ),
    );
  }

  Widget _buildChannelsList(List<ChannelEntity> matchedChannels) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final channel = matchedChannels[index];
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: channel.urlLogo != null && channel.urlLogo!.isNotEmpty
                  ? OptimizedNetworkImage(
                      imageUrl: channel.urlLogo!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      fallbackIcon: Icons.tv,
                    )
                  : const Icon(Icons.tv, color: Colors.white24),
            ),
            title: Text(
              channel.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              channel.currentProgramme != null
                  ? '🔴 ${channel.currentProgramme!.title}'
                  : channel.category,
              style: TextStyle(
                color: channel.currentProgramme != null
                    ? const Color(0xFF00E676)
                    : Colors.white54,
                fontSize: 12,
              ),
            ),
            trailing: const Icon(Icons.play_circle_fill,
                color: AppTheme.primary, size: 28),
            onTap: () => _playChannel(channel),
          );
        },
        childCount: matchedChannels.length,
      ),
    );
  }

  Widget _buildEpgList(List<SearchResultItem> epgResults) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = epgResults[index];
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? OptimizedNetworkImage(
                      imageUrl: item.imageUrl!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      fallbackIcon: Icons.schedule,
                    )
                  : const Icon(Icons.schedule, color: Colors.amberAccent),
            ),
            title: Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              item.subtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
            trailing: item.channel != null
                ? const Icon(Icons.play_circle_fill,
                    color: AppTheme.primary, size: 28)
                : null,
            onTap: () {
              if (item.channel != null) {
                _playChannel(item.channel!);
              }
            },
          );
        },
        childCount: epgResults.length,
      ),
    );
  }

  Widget _buildSportsList(List<SearchResultItem> sportsResults) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = sportsResults[index];
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? OptimizedNetworkImage(
                      imageUrl: item.imageUrl!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      fallbackIcon: Icons.sports_soccer,
                    )
                  : const Icon(Icons.sports_soccer, color: Colors.redAccent),
            ),
            title: Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              item.subtitle,
              style: TextStyle(
                color: item.subtitle.contains('EN VIVO')
                    ? const Color(0xFF00E676)
                    : Colors.white54,
                fontSize: 12,
              ),
            ),
            trailing: const Icon(Icons.sports, color: Colors.white38, size: 24),
          );
        },
        childCount: sportsResults.length,
      ),
    );
  }
}
