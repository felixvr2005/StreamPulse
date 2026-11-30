import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/header_profile.dart';
import '../../../../core/performance/scroll_performance_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/actionable_state_view.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../../domain/entities/channel_entity.dart';
import '../../domain/services/protected_stream_resolver_service.dart';
import '../providers/iptv_providers.dart';
import '../widgets/channel_logo_badge.dart';
import 'addons_and_sources_screen.dart';

class ChannelCatalogScreen extends ConsumerStatefulWidget {
  const ChannelCatalogScreen({super.key});

  @override
  ConsumerState<ChannelCatalogScreen> createState() =>
      _ChannelCatalogScreenState();
}

class _ChannelCatalogScreenState extends ConsumerState<ChannelCatalogScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      ref.read(paginatedChannelsProvider.notifier).loadMore();
    }
  }

  void _playChannel(ChannelEntity channel) {
    const resolver = ProtectedStreamResolverService();
    final isSports = channel.category.toLowerCase().contains('deport') ||
        channel.category.toLowerCase().contains('sport') ||
        channel.name.toLowerCase().contains('liga') ||
        channel.name.toLowerCase().contains('f1');

    final List<StreamSource> playerSources;
    if (channel.sources.isNotEmpty) {
      playerSources = channel.sources.map((s) {
        final profile =
            isSports ? HeaderProfile.sportsLive : resolver.detectProfile(s.url);
        return StreamSource(
          label: s.label ?? s.quality.displayName,
          url: s.url,
          headerProfile: profile,
        );
      }).toList();
    } else {
      final profile = isSports
          ? HeaderProfile.sportsLive
          : resolver.detectProfile(channel.urlStream);
      playerSources = [
        StreamSource(
          label: 'Señal Principal',
          url: channel.urlStream,
          headerProfile: profile,
        ),
      ];
    }

    PlayerLaunchCoordinator.instance.pushPlayerRoute(
      Navigator.of(context),
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerScreen(
          title: channel.name,
          sources: playerSources,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paginated = ref.watch(paginatedChannelsProvider);
    final categoriesAsync = ref.watch(iptvCategoriesProvider);
    final categories = ['Todos', ...(categoriesAsync.asData?.value ?? [])];

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181818),
        title: Text(
          context.tr('channels.title'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final hideOffline = ref.watch(hideOfflineChannelsProvider);
              return IconButton(
                tooltip: hideOffline
                    ? context.tr('channels.show_all')
                    : context.tr('channels.hide_offline'),
                icon: Icon(
                  hideOffline
                      ? Icons.health_and_safety
                      : Icons.health_and_safety_outlined,
                  color:
                      hideOffline ? const Color(0xFF00E676) : Colors.white54,
                ),
                onPressed: () {
                  ref.read(hideOfflineChannelsProvider.notifier).toggle();
                },
              );
            },
          ),
          ExcludeFocus(
            child: IconButton(
              tooltip: 'Gestor de Listas M3U & Addons',
              icon: const Icon(Icons.playlist_add_check_circle,
                  color: Color(0xFF8A2BE2)),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddonsAndSourcesScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda rápida
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              onChanged: (val) {
                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 300), () {
                  ref.read(paginatedChannelsProvider.notifier).setSearchQuery(val);
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                hintText: 'Filtrar por nombre de canal...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () {
                          _searchDebounce?.cancel();
                          _searchController.clear();
                          ref
                              .read(paginatedChannelsProvider.notifier)
                              .setSearchQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Chips horizontales de categorías
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = paginated.selectedCategory == cat;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.primary,
                    backgroundColor: const Color(0xFF222222),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        ref
                            .read(paginatedChannelsProvider.notifier)
                            .selectCategory(cat);
                      }
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Lista infinita con Lazy Loading (Prompt 35)
          Expanded(
            child: paginated.channels.isEmpty
                ? ActionableStateView(
                    icon: Icons.tv_off_rounded,
                    title: 'No se encontraron canales',
                    message: paginated.searchQuery.isNotEmpty
                        ? 'No hay resultados que coincidan con "${paginated.searchQuery}".'
                        : 'No hay canales disponibles en "${paginated.selectedCategory}".',
                    primaryActionLabel: 'Restablecer filtros',
                    onPrimaryAction: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      ref.read(paginatedChannelsProvider.notifier).setSearchQuery('');
                      ref.read(paginatedChannelsProvider.notifier).selectCategory('Todos');
                    },
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemExtent: ScrollPerformanceConfig.itemExtentChannelTile,
                    scrollCacheExtent:
                        ScrollPerformanceConfig.scrollCacheExtentVertical,
                    addRepaintBoundaries: true,
                    addAutomaticKeepAlives: false,
                    itemCount: paginated.channels.length +
                        (paginated.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == paginated.channels.length) {
                        return const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppTheme.primary,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      }

                      final channel = paginated.channels[index];
                      return Focus(
                        child: Builder(
                          builder: (focusContext) {
                            final isFocused = Focus.of(focusContext).hasFocus;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              child: Material(
                                color: isFocused
                                    ? AppTheme.primary.withValues(alpha: 0.15)
                                    : const Color(0xFF1A1A1A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isFocused
                                        ? AppTheme.primary
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: ListTile(
                                  leading: ChannelLogoBadge(
                                    channelName: channel.name,
                                    logoUrl: channel.urlLogo,
                                    width: 44,
                                    height: 44,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  title: Text(
                                    channel.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    channel.category,
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.play_circle_fill,
                                    color: AppTheme.primary,
                                    size: 28,
                                  ),
                                  onTap: () => _playChannel(channel),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
