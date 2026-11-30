import 'package:flutter/material.dart';
import '../../domain/entities/cinema_release_status.dart';
import 'cinema_movie_card.dart';

/// Estantería horizontal virtualizada para secciones del Cinema Hub.
class CinemaSectionShelf extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<CinemaMovie> movies;
  final Set<String> activeReminderIds;
  final ValueChanged<CinemaMovie> onMovieTap;
  final ValueChanged<CinemaMovie> onToggleReminder;

  const CinemaSectionShelf({
    super.key,
    required this.title,
    this.subtitle,
    required this.movies,
    required this.activeReminderIds,
    required this.onMovieTap,
    required this.onToggleReminder,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildHorizontalList(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: 8),
            Text(
              subtitle!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 12,
              ),
            ),
          ],
          const Spacer(),
          Text(
            '${movies.length}',
            style: const TextStyle(
              color: Color(0xFFE50914),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalList() {
    return SizedBox(
      height: 250,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final movie = movies[index];
          final hasReminder = activeReminderIds.contains(movie.id);

          return CinemaMovieCard(
            movie: movie,
            hasReminder: hasReminder,
            onTap: () => onMovieTap(movie),
            onToggleReminder: () => onToggleReminder(movie),
          );
        },
      ),
    );
  }
}
