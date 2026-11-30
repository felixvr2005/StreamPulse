import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dazn_hub_notifier.dart';
import '../widgets/dazn_channels_carousel.dart';
import '../widgets/dazn_event_card.dart';
import '../widgets/dazn_filter_chips_bar.dart';
import '../widgets/dazn_hero_banner.dart';
import '../widgets/dazn_vod_card.dart';

class DaznHubScreen extends ConsumerStatefulWidget {
  const DaznHubScreen({super.key});

  @override
  ConsumerState<DaznHubScreen> createState() => _DaznHubScreenState();
}

class _DaznHubScreenState extends ConsumerState<DaznHubScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daznState = ref.watch(daznHubNotifierProvider);
    final heroEvent = daznState.heroEvent;
    final channels = daznState.channels;
    final events = daznState.filteredEvents;
    final vodItems = daznState.filteredVodItems;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: const Color(0xFF000000),
            floating: true,
            pinned: true,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    cursorColor: const Color(0xFFF5E400),
                    decoration: InputDecoration(
                      hintText: 'Buscar eventos, equipos, deportes...',
                      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(daznHubNotifierProvider.notifier).setSearchQuery('');
                        },
                      ),
                    ),
                    onChanged: (query) {
                      ref.read(daznHubNotifierProvider.notifier).setSearchQuery(query);
                    },
                  )
                : Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5E400),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'DAZN',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'SPORTS HUB',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
            actions: [
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
                  color: const Color(0xFFF5E400),
                ),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      ref.read(daznHubNotifierProvider.notifier).setSearchQuery('');
                    }
                  });
                },
              ),
            ],
          ),

          // Filter chips
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: DaznFilterChipsBar(),
            ),
          ),

          // Hero Event Banner
          if (heroEvent != null)
            SliverToBoxAdapter(
              child: DaznHeroBanner(heroEvent: heroEvent),
            ),

          // Linear Channels Carousel
          if (channels.isNotEmpty && daznState.searchQuery.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: DaznChannelsCarousel(channels: channels),
              ),
            ),

          // Events Section
          if (events.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, color: Color(0xFFF5E400), size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Directos y Próximos Eventos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 195,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    return DaznEventCard(event: events[index]);
                  },
                ),
              ),
            ),
          ] else if (daznState.searchQuery.isNotEmpty && vodItems.isEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
                child: Column(
                  children: [
                    const Icon(Icons.sports_rounded, size: 48, color: Colors.white24),
                    const SizedBox(height: 12),
                    Text(
                      'No se encontraron eventos para "${daznState.searchQuery}"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white54, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // VOD & Documentaries Section
          if (vodItems.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.video_library_rounded, color: Color(0xFFF5E400), size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Documentales y Repeticiones VOD',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 175,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: vodItems.length,
                  itemBuilder: (context, index) {
                    return DaznVodCard(item: vodItems[index]);
                  },
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(
            child: SizedBox(height: 48),
          ),
        ],
      ),
    );
  }
}
