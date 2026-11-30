import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/header_profile.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_typography.dart';
import '../../../ai_core/presentation/providers/ai_controller_provider.dart';
import '../../../ai_core/presentation/screens/ai_control_center_screen.dart';
import '../../../cast/data/services/cast_service.dart';
import '../../../cast/presentation/widgets/cast_dialog.dart';
import '../../../cast/presentation/widgets/cast_remote_control_sheet.dart';
import '../../../personalization/presentation/widgets/app_personalization_sheet.dart';
import '../../../extensions/presentation/providers/addon_auto_update_providers.dart';
import '../../../extensions/presentation/widgets/addon_update_review_dialog.dart';
import '../../../extensions/presentation/widgets/subtle_update_banner.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../../../favorites/presentation/providers/watch_progress_providers.dart';
import '../../../iptv/data/datasources/channel_categorizer.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/presentation/providers/epg_providers.dart';
import '../../../iptv/presentation/providers/iptv_providers.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../profiles/presentation/screens/profile_selection_screen.dart';
import '../../../state_persistence/presentation/providers/recovery_session_providers.dart';
import '../../../state_persistence/presentation/widgets/playback_resume_floating_banner.dart';
import '../../../sync/presentation/widgets/handoff_banner.dart';
import '../../../theme/presentation/providers/theme_providers.dart';
import '../../../vod/domain/entities/media_entity.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../../vod/domain/services/media_deduplicator.dart';
import '../../../vod/data/services/platform_catalog_service.dart';
import '../../../vod/presentation/helpers/player_launch_coordinator.dart';
import '../../../vod/presentation/providers/vod_providers.dart';
import '../../../vod/presentation/widgets/vod_carousel.dart';
import '../widgets/category_carousel.dart';
import '../widgets/command_bar/linear_command_bar.dart';
import '../widgets/continue_watching_carousel.dart';
import '../widgets/dock/quick_action_dock.dart';
import '../widgets/drawer/home_navigation_drawer.dart';
import '../widgets/hero_banner.dart';
import '../widgets/home_skeleton_view.dart';
import '../widgets/live_events_carousel.dart';
import '../widgets/minimal_platform_pills.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final Map<String, List<ChannelEntity>> _cachedFallbackGrouped =
      ChannelCategorizer.groupAndSort(defaultFallbackChannels);

  ChannelEntity? _heroChannel;

  @override
  void initState() {
    super.initState();
    _heroChannel = _pickRandomHero(_cachedFallbackGrouped);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recoverySessionNotifierProvider.notifier).loadUnfinishedSession();
    });
  }

  ChannelEntity? _pickRandomHero(Map<String, List<ChannelEntity>> groupedMap) {
    final allChannels = groupedMap.values.expand((e) => e).toList();
    if (allChannels.isEmpty) return null;
    final cleanLogos = allChannels.where((c) {
      final url = (c.urlLogo ?? '').trim().toLowerCase();
      return url.isNotEmpty &&
          !url.contains('imgur.com') &&
          !url.contains('metahub.space') &&
          !url.contains('wikimedia.org');
    }).toList();
    final flagship = cleanLogos.where((c) {
      final n = c.name.toLowerCase();
      return n.contains('la 1') ||
          n.contains('antena 3') ||
          n.contains('lasexta') ||
          n.contains('teledeporte') ||
          n.contains('real madrid') ||
          n.contains('dazn') ||
          n.contains('red bull');
    }).toList();
    final pool = flagship.isNotEmpty
        ? flagship
        : (cleanLogos.isNotEmpty ? cleanLogos : allChannels);
    return pool[Random().nextInt(pool.length)];
  }

  Future<void> _playChannel(BuildContext context, ChannelEntity channel) async {
    final isSports = channel.category.toLowerCase().contains('deport') ||
        channel.category.toLowerCase().contains('sport') ||
        channel.name.toLowerCase().contains('f1') ||
        channel.name.toLowerCase().contains('motogp') ||
        channel.name.toLowerCase().contains('liga') ||
        channel.name.toLowerCase().contains('fútbol') ||
        channel.name.toLowerCase().contains('futbol');

    final headerProfile =
        isSports ? HeaderProfile.sportsLive : HeaderProfile.standard;

    // Solo usar fuentes que pertenecen realmente a este canal (nunca redirigir
    // a otro canal distinto como La 1 o Real Madrid TV cuando la señal falle).
    final sources = <StreamSource>[
      if (channel.urlStream.isNotEmpty)
        StreamSource(
          label: '${channel.name} (Directo)',
          url: channel.urlStream,
          headerProfile: headerProfile,
        ),
      for (final extra in channel.sources)
        if (extra.url.isNotEmpty && extra.url != channel.urlStream)
          StreamSource(
            label: extra.label ?? '${channel.name} (${extra.quality.displayName})',
            url: extra.url,
            headerProfile: headerProfile,
          ),
    ];

    final navigator = Navigator.of(context);
    await PlayerLaunchCoordinator.instance.resolveAndPushPlayer<void>(
      navigator,
      () async {
        final savedProgress = await ref
            .read(watchProgressProvider.notifier)
            .getProgress(channel.urlStream);

        if (!context.mounted) return null;

        return MaterialPageRoute<void>(
          builder: (_) => VideoPlayerScreen(
            title: channel.name,
            sources: sources,
            initialPositionInSeconds: savedProgress?.positionInSeconds ?? 0,
            logoUrl: channel.urlLogo,
            posterUrl: channel.urlLogo,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar reactivamente actualizaciones de canales remotos sin mutar en build()
    ref.listen<AsyncValue<Map<String, List<ChannelEntity>>>>(
      enrichedGroupedChannelsProvider,
      (previous, next) {
        final newMap = next.asData?.value;
        if (newMap != null && newMap.isNotEmpty) {
          final candidate = _pickRandomHero(newMap);
          if (candidate != null && mounted) {
            setState(() => _heroChannel = candidate);
          }
        }
      },
    );

    final groupedAsync = ref.watch(enrichedGroupedChannelsProvider);
    final liveSports = ref.watch(liveSportsEventsProvider).asData?.value ?? [];
    final favorites = ref.watch(favoritesProvider).asData?.value ?? [];

    final homeSeenKeys = <String>{};
    final netflixCatalog = MediaDeduplicator.deduplicate(ref.watch(netflixCatalogProvider), claimedKeys: homeSeenKeys);
    final primeCatalog = MediaDeduplicator.deduplicate(ref.watch(primeVideoCatalogProvider), claimedKeys: homeSeenKeys);
    final hboCatalog = MediaDeduplicator.deduplicate(ref.watch(hboMaxCatalogProvider), claimedKeys: homeSeenKeys);
    final crunchyCatalog = MediaDeduplicator.deduplicate(ref.watch(crunchyrollCatalogProvider), claimedKeys: homeSeenKeys);
    final disneyCatalog = MediaDeduplicator.deduplicate(ref.watch(disneyPlusCatalogProvider), claimedKeys: homeSeenKeys);
    final daznCatalog = MediaDeduplicator.deduplicate(ref.watch(daznVodCatalogProvider), claimedKeys: homeSeenKeys);
    final recoveryState = ref.watch(recoverySessionNotifierProvider);
    final pendingAddonUpdates = ref.watch(pendingCriticalUpdatesProvider);

    final groupedMap = groupedAsync.asData?.value ?? _cachedFallbackGrouped;

    if (groupedMap.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const HomeSkeletonView(),
      );
    }

    final activeHero = _heroChannel ?? _pickRandomHero(groupedMap);
    final categories = groupedMap.keys.toList();

    return Focus(
      autofocus: false,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          final isCmdOrCtrl = HardwareKeyboard.instance.isMetaPressed ||
              HardwareKeyboard.instance.isControlPressed;
          if (isCmdOrCtrl && event.logicalKey == LogicalKeyboardKey.keyK) {
            LinearCommandBar.show(context);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        drawer: const HomeNavigationDrawer(),
        body: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                const _HomeSliverAppBar(),
                const SliverToBoxAdapter(child: HandoffBanner()),
                SliverToBoxAdapter(
                  child: HeroBanner(
                    channel: activeHero,
                    onPlay: () {
                      if (activeHero != null) _playChannel(context, activeHero);
                    },
                    onAddToList: () {
                      if (activeHero != null) {
                        ref.read(favoritesProvider.notifier).toggleFavorite(activeHero);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Mi Lista actualizada: ${activeHero.name}'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: MinimalPlatformPills()),
                if (pendingAddonUpdates.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SubtleUpdateBanner(
                      updates: pendingAddonUpdates,
                      onReview: (update) => AddonUpdateReviewDialog.show(
                        context,
                        update: update,
                        onApprove: () async {
                          final success = await ref
                              .read(addonAutoUpdateProvider.notifier)
                              .approveCriticalUpdate(update.addonId);
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Complemento ${update.addonName} actualizado con éxito',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        onDismiss: () => ref
                            .read(addonAutoUpdateProvider.notifier)
                            .dismissCriticalUpdate(update.addonId),
                      ),
                      onDismiss: (update) => ref
                          .read(addonAutoUpdateProvider.notifier)
                          .dismissCriticalUpdate(update.addonId),
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: ContinueWatchingCarousel(),
                  ),
                ),
                if (favorites.isNotEmpty)
                  SliverToBoxAdapter(
                    child: CategoryCarousel(
                      category: 'Mi Lista (Favoritos)',
                      channels: favorites
                          .map((f) => ChannelEntity(
                                id: f.channelId,
                                name: f.name,
                                urlStream: f.streamUrl,
                                urlLogo: f.logoUrl,
                                category: f.category ?? 'Favoritos',
                              ))
                          .toList(),
                      onChannelSelected: (ch) => _playChannel(context, ch),
                    ),
                  ),
                if (liveSports.isNotEmpty)
                  SliverToBoxAdapter(
                    child: LiveEventsCarousel(
                      events: liveSports,
                      onEventSelected: (ch) => _playChannel(context, ch),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'Originales de Netflix',
                    platform: PlatformBadge.netflix,
                    items: netflixCatalog,
                  ),
                ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'Amazon Prime Video',
                    platform: PlatformBadge.primeVideo,
                    items: primeCatalog,
                  ),
                ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'HBO Max Exclusivos',
                    platform: PlatformBadge.hboMax,
                    items: hboCatalog,
                  ),
                ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'Crunchyroll Anime & Simulcast',
                    platform: PlatformBadge.crunchyroll,
                    items: crunchyCatalog,
                  ),
                ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'Disney+ & Star Exclusivos',
                    platform: PlatformBadge.disneyPlus,
                    items: disneyCatalog,
                  ),
                ),
                SliverToBoxAdapter(
                  child: VodCarousel(
                    title: 'DAZN Sports & Exclusivos',
                    platform: PlatformBadge.dazn,
                    items: daznCatalog,
                  ),
                ),
                const _LivePlatformCarouselSliver(
                  title: 'Apple TV+ Originales',
                  platform: PlatformBadge.appleTv,
                ),
                const _LivePlatformCarouselSliver(
                  title: 'SkyShowtime Exclusivos',
                  platform: PlatformBadge.skyShowtime,
                ),
                const _LivePlatformCarouselSliver(
                  title: 'Movistar Plus+ Cine y Series',
                  platform: PlatformBadge.movistarPlus,
                ),
                const _LivePlatformCarouselSliver(
                  title: 'Filmin Selección',
                  platform: PlatformBadge.filmin,
                ),
                const _LivePlatformCarouselSliver(
                  title: 'Atresplayer Originales',
                  platform: PlatformBadge.atresplayer,
                ),
                const _LivePlatformCarouselSliver(
                  title: 'RTVE Play Cine y Series',
                  platform: PlatformBadge.rtvePlay,
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final category = categories[index];
                      final channels = groupedMap[category] ?? [];
                      return CategoryCarousel(
                        category: category,
                        channels: channels,
                        onChannelSelected: (ch) => _playChannel(context, ch),
                      );
                    },
                    childCount: categories.length,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ),
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: QuickActionDock(),
            ),
            if (recoveryState.hasRecoverySession && recoveryState.session != null)
              Positioned(
                bottom: 96,
                left: 16,
                right: 16,
                child: PlaybackResumeFloatingBanner(
                  session: recoveryState.session!,
                  onResume: () async {
                    final session = await ref
                        .read(recoverySessionNotifierProvider.notifier)
                        .consumeRecovery();
                    if (session != null && context.mounted) {
                      final isDirect = _isRealDirectStream(session.streamUrl);
                      if (session.streamUrl.trim().isEmpty || !isDirect) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Esta sesión es contenido VOD o la señal temporal expiró. Selecciona el título desde el catálogo.'),
                            duration: Duration(seconds: 3),
                          ),
                        );
                        return;
                      }
                      PlayerLaunchCoordinator.instance.pushPlayerRoute(
                        Navigator.of(context),
                        MaterialPageRoute<void>(
                          builder: (_) => VideoPlayerScreen(
                            title: session.title,
                            sources: [
                              StreamSource(
                                label: 'Stream Recuperado',
                                url: session.streamUrl,
                              ),
                            ],
                            initialPositionInSeconds: session.positionInSeconds,
                            posterUrl: session.posterUrl,
                          ),
                        ),
                      );
                    }
                  },
                  onDismiss: () {
                    ref
                        .read(recoverySessionNotifierProvider.notifier)
                        .dismissRecovery();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isRealDirectStream(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final lower = url.toLowerCase().trim();
    const blocked = ['vm7nh0kl', 'cph-p2p-msl', 'tears-of-steel', 'test/master.m3u8', 'vidsrc', 'vidlink', 'autoembed', 'multiembed', '/embed/'];
    if (blocked.any((b) => lower.contains(b))) return false;
    return lower.contains('.m3u8') || lower.contains('.mp4') || lower.contains('.ts');
  }
}

/// Barra de navegación superior desacoplada con diseño responsivo anti-overflow y Command Bar 1-tap
class _HomeSliverAppBar extends ConsumerWidget {
  const _HomeSliverAppBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final castState = ref.watch(castServiceProvider);
    final currentProfile = ref.watch(currentProfileProvider);
    final themeConfig = ref.watch(themeConfigProvider);
    final primaryAccent = themeConfig.neonAccent.color;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return SliverAppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.85),
      floating: true,
      pinned: true,
      elevation: 0,
      titleSpacing: 8,
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
          tooltip: 'Menú principal',
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: primaryAccent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(ConcentricRadii.xs),
          border: Border.all(
            color: primaryAccent.withValues(alpha: 0.40),
            width: 1.0,
          ),
        ),
        child: Text(
          'STREAMPULSE',
          style: AppTypography.labelSmall.copyWith(
            color: primaryAccent,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      actions: [
        // 1-Tap Linear Speed / Command Bar pill
        GestureDetector(
          onTap: () => LinearCommandBar.show(context),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(ConcentricRadii.sm),
              border: Border.all(color: AppColors.borderSubtle, width: 1.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 16, color: primaryAccent),
                if (screenWidth >= 480) ...[
                  const SizedBox(width: 6),
                  const Text('Comandos', style: AppTypography.bodySmall),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text('⌘K', style: TextStyle(fontSize: 10, color: AppColors.textTertiary)),
                  ),
                ],
              ],
            ),
          ),
        ),
        IconButton(
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: const EdgeInsets.all(6),
          icon: Icon(
            castState.connectedDevice != null
                ? Icons.cast_connected
                : Icons.cast,
            color: castState.connectedDevice != null
                ? primaryAccent
                : Colors.white,
            size: 20,
          ),
          tooltip: castState.connectedDevice != null
              ? 'Control Remoto (${castState.connectedDevice!.name})'
              : 'Transmitir a pantalla',
          onPressed: () {
            if (castState.connectedDevice != null) {
              CastRemoteControlSheet.show(context);
            } else {
              CastDialog.show(context);
            }
          },
        ),
        // Centro de Control de IA Autónoma Local & Auto-Sanación
        Consumer(
          builder: (context, ref, _) {
            final isHealing = ref.watch(streamPulseAiControllerProvider.select((s) => s.isHealing));
            final isOnline = ref.watch(streamPulseAiControllerProvider.select((s) => s.isNetworkOnline));
            return IconButton(
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: const EdgeInsets.all(6),
              tooltip: 'IA Local & Auto-Sanación',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AiControlCenterScreen()),
                );
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    color: isHealing ? Colors.amberAccent : const Color(0xFF00FFA3),
                    size: 21,
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: !isOnline
                            ? Colors.redAccent
                            : (isHealing ? Colors.amberAccent : const Color(0xFF00E676)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        // Personalización Completa & Neon Accent Picker quick 1-tap button
        IconButton(
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: const EdgeInsets.all(6),
          icon: Icon(Icons.tune_rounded, color: primaryAccent, size: 20),
          tooltip: 'Personalización de la App',
          onPressed: () => AppPersonalizationSheet.show(context),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileSelectionScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: CircleAvatar(
              radius: 13,
              backgroundColor: Color(currentProfile?.avatarColor ?? 0xFFE50914),
              child: Text(
                (currentProfile?.name.isNotEmpty ?? false)
                    ? currentProfile!.name[0].toUpperCase()
                    : 'P',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// Sliver aislado de carga reactiva por plataforma en vivo.
/// Evita rebuilds masivos de HomeScreen en el hilo de UI principal al arrancar.
class _LivePlatformCarouselSliver extends ConsumerWidget {
  final String title;
  final PlatformBadge platform;

  const _LivePlatformCarouselSliver({
    required this.title,
    required this.platform,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(livePlatformCatalogProvider(platform));
    final items = catalogAsync.asData?.value ?? const <MediaEntity>[];
    if (items.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: VodCarousel(
        title: title,
        platform: platform,
        items: items,
      ),
    );
  }
}
