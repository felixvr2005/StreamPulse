import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/cinema_release_status.dart';
import '../providers/cinema_hub_notifier.dart';
import '../widgets/cinema_hero_banner.dart';
import '../widgets/cinema_section_shelf.dart';
import '../widgets/trailer_dialog.dart';
import 'cinema_calendar_tab_view.dart';
import 'details_screen.dart';

/// Pantalla principal OLED True Black del Hub de Cine (Cartelera, Estrenos y VOD).
class CinemaHubScreen extends ConsumerWidget {
  const CinemaHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cinemaHubNotifierProvider);
    final notifier = ref.read(cinemaHubNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(context, state, notifier),
      body: _buildBody(context, state, notifier),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    CinemaHubState state,
    CinemaHubNotifier notifier,
  ) {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      centerTitle: false,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE50914),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              context.tr('cinema.badge'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.tr('cinema.title'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => notifier.loadHub(),
          icon: state.isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFE50914),
                  ),
                )
              : const Icon(Icons.refresh_rounded, color: Colors.white70),
          tooltip: context.tr('cinema.refresh_tooltip'),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: _buildTabBar(context, state, notifier),
      ),
    );
  }

  Widget _buildTabBar(
    BuildContext context,
    CinemaHubState state,
    CinemaHubNotifier notifier,
  ) {
    final isBillboard = state.selectedTab == CinemaHubTab.billboard;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: context.tr('cinema.tab_billboard'),
              icon: Icons.movie_filter_rounded,
              isSelected: isBillboard,
              onTap: () => notifier.selectTab(CinemaHubTab.billboard),
            ),
          ),
          Expanded(
            child: _buildTabButton(
              title: context.tr('cinema.tab_calendar'),
              icon: Icons.calendar_month_rounded,
              isSelected: !isBillboard,
              onTap: () => notifier.selectTab(CinemaHubTab.calendar),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF222222) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? const Color(0xFFE50914) : Colors.white60,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CinemaHubState state,
    CinemaHubNotifier notifier,
  ) {
    if (state.isLoading && state.nowPlaying.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }

    if (state.selectedTab == CinemaHubTab.calendar) {
      return CinemaCalendarTabView(
        upcomingMovies: state.upcomingCalendar,
        selectedGenre: state.selectedGenre,
        activeReminderIds: state.activeReminderIds,
        onGenreSelected: notifier.selectGenre,
        onMovieTap: (m) => _handleMovieTap(context, m),
        onWatchTrailer: (m) => _openTrailer(context, m),
        onToggleReminder: (m) => _toggleReminder(context, notifier, m),
      );
    }

    final isAllEmpty = state.nowPlaying.isEmpty &&
        state.digitalReleases.isEmpty &&
        state.trendingWeekly.isEmpty &&
        state.upcoming.isEmpty;

    if (isAllEmpty && !state.isLoading && !state.isRefreshing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.theaters_rounded, color: Colors.white38, size: 56),
              const SizedBox(height: 16),
              Text(
                state.errorMessage != null
                    ? 'No se pudo cargar la cartelera'
                    : 'No hay películas disponibles en cartelera ahora mismo',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => notifier.loadHub(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE50914),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFFE50914),
      backgroundColor: const Color(0xFF161616),
      onRefresh: notifier.loadHub,
      child: _buildBillboardView(context, state, notifier),
    );
  }

  Widget _buildBillboardView(
    BuildContext context,
    CinemaHubState state,
    CinemaHubNotifier notifier,
  ) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        if (state.heroPremiere != null)
          SliverToBoxAdapter(
            child: CinemaHeroBanner(
              movie: state.heroPremiere!,
              onPrimaryAction: () => _handleMovieTap(context, state.heroPremiere!),
              onWatchTrailer: () => _openTrailer(context, state.heroPremiere!),
              hasReminder: state.activeReminderIds.contains(state.heroPremiere!.id),
              onToggleReminder: () => _toggleReminder(context, notifier, state.heroPremiere!),
            ),
          ),
        SliverToBoxAdapter(
          child: CinemaSectionShelf(
            title: context.tr('cinema.now_playing'),
            subtitle: context.tr('cinema.now_playing_sub'),
            movies: state.nowPlaying,
            activeReminderIds: state.activeReminderIds,
            onMovieTap: (m) => _handleMovieTap(context, m),
            onToggleReminder: (m) => _toggleReminder(context, notifier, m),
          ),
        ),
        SliverToBoxAdapter(
          child: CinemaSectionShelf(
            title: context.tr('cinema.digital'),
            subtitle: context.tr('cinema.digital_sub'),
            movies: state.digitalReleases,
            activeReminderIds: state.activeReminderIds,
            onMovieTap: (m) => _handleMovieTap(context, m),
            onToggleReminder: (m) => _toggleReminder(context, notifier, m),
          ),
        ),
        SliverToBoxAdapter(
          child: CinemaSectionShelf(
            title: context.tr('cinema.trending'),
            subtitle: context.tr('cinema.trending_sub'),
            movies: state.trendingWeekly,
            activeReminderIds: state.activeReminderIds,
            onMovieTap: (m) => _handleMovieTap(context, m),
            onToggleReminder: (m) => _toggleReminder(context, notifier, m),
          ),
        ),
        SliverToBoxAdapter(
          child: CinemaSectionShelf(
            title: context.tr('cinema.upcoming'),
            subtitle: context.tr('cinema.upcoming_sub'),
            movies: state.upcoming,
            activeReminderIds: state.activeReminderIds,
            onMovieTap: (m) => _handleMovieTap(context, m),
            onToggleReminder: (m) => _toggleReminder(context, notifier, m),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  void _handleMovieTap(BuildContext context, CinemaMovie movie) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailsScreen(media: movie.toMediaEntity()),
      ),
    );
  }

  void _openTrailer(BuildContext context, CinemaMovie movie) {
    TrailerDialog.show(
      context,
      title: movie.title,
      youtubeKey: movie.trailerYoutubeKey,
      mediaId: movie.id,
      imdbId: movie.imdbId,
    );
  }

  Future<void> _toggleReminder(
    BuildContext context,
    CinemaHubNotifier notifier,
    CinemaMovie movie,
  ) async {
    final isNowActive = await notifier.toggleReminder(movie.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E1E1E),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Icon(
              isNowActive
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: isNowActive ? const Color(0xFFFFD600) : Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNowActive
                    ? 'Aviso activado para "${movie.title}"'
                    : 'Aviso cancelado para "${movie.title}"',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
