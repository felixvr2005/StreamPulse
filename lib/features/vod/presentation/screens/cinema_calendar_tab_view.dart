import 'package:flutter/material.dart';
import '../../../../core/image/domain/entities/image_dimension_tier.dart';
import '../../../../core/widgets/optimized_network_image.dart';
import '../../domain/entities/cinema_release_status.dart';
import '../widgets/cinema_countdown_badge.dart';
import '../widgets/cinema_genre_filter_bar.dart';
import '../widgets/cinema_reminder_button.dart';

/// Vista de Calendario de Estrenos agrupada por mes/semana con filtros de género.
class CinemaCalendarTabView extends StatelessWidget {
  final List<CinemaMovie> upcomingMovies;
  final String? selectedGenre;
  final Set<String> activeReminderIds;
  final ValueChanged<String?> onGenreSelected;
  final ValueChanged<CinemaMovie> onMovieTap;
  final ValueChanged<CinemaMovie> onWatchTrailer;
  final ValueChanged<CinemaMovie> onToggleReminder;

  const CinemaCalendarTabView({
    super.key,
    required this.upcomingMovies,
    required this.selectedGenre,
    required this.activeReminderIds,
    required this.onGenreSelected,
    required this.onMovieTap,
    required this.onWatchTrailer,
    required this.onToggleReminder,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = _groupMoviesByMonth(upcomingMovies);

    return Column(
      children: [
        const SizedBox(height: 12),
        CinemaGenreFilterBar(
          selectedGenre: selectedGenre,
          onGenreSelected: onGenreSelected,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: grouped.isEmpty
              ? _buildEmptyState()
              : _buildGroupedList(grouped),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.event_busy_rounded, color: Colors.white24, size: 48),
          const SizedBox(height: 12),
          Text(
            selectedGenre != null
                ? 'No hay estrenos de "$selectedGenre" programados'
                : 'No se encontraron próximos estrenos',
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(Map<String, List<CinemaMovie>> grouped) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final monthKey = grouped.keys.elementAt(index);
        final moviesInMonth = grouped[monthKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(monthKey, moviesInMonth.length),
            const SizedBox(height: 10),
            ...moviesInMonth.map((m) => _buildCalendarMovieRow(m)),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildMonthHeader(String title, int count) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFFE50914),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Text(
          '$count títulos',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarMovieRow(CinemaMovie movie) {
    final hasReminder = activeReminderIds.contains(movie.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06), width: 1),
      ),
      child: Row(
        children: [
          _buildPosterThumbnail(movie),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CinemaCountdownBadge(
                  status: movie.status,
                  daysUntilRelease: movie.daysUntilRelease,
                ),
                const SizedBox(height: 4),
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatReleaseDate(movie.releaseDate),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => onWatchTrailer(movie),
            icon: const Icon(Icons.play_circle_outline_rounded, color: Colors.white),
            tooltip: 'Ver Tráiler',
          ),
          CinemaReminderButton(
            hasReminder: hasReminder,
            onToggle: () => onToggleReminder(movie),
            compact: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPosterThumbnail(CinemaMovie movie) {
    return Container(
      width: 48,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(6),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: movie.posterUrl != null && movie.posterUrl!.isNotEmpty
            ? OptimizedNetworkImage(
                imageUrl: movie.posterUrl!,
                fit: BoxFit.cover,
                tier: ImageDimensionTier.thumbnail,
              )
            : const Icon(Icons.movie_outlined, color: Colors.white24, size: 20),
      ),
    );
  }

  Map<String, List<CinemaMovie>> _groupMoviesByMonth(List<CinemaMovie> list) {
    final map = <String, List<CinemaMovie>>{};
    for (final movie in list) {
      if (movie.releaseDate == null) continue;
      final key = _formatMonthYear(movie.releaseDate!);
      map.putIfAbsent(key, () => []).add(movie);
    }
    return map;
  }

  static String _formatMonthYear(DateTime date) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  static String _formatReleaseDate(DateTime? date) {
    if (date == null) return 'Fecha por confirmar';
    return 'Estreno: ${date.day}/${date.month}/${date.year}';
  }
}
