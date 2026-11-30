import 'package:flutter/material.dart';

/// Barra horizontal de chips de género para filtrar el catálogo y calendario de estrenos.
class CinemaGenreFilterBar extends StatelessWidget {
  final String? selectedGenre;
  final ValueChanged<String?> onGenreSelected;

  static const List<String> defaultGenres = [
    'Todos',
    'Acción',
    'Ciencia Ficción',
    'Terror',
    'Animación',
    'Comedia',
    'Drama',
    'Aventura',
    'Fantasía',
    'Suspense',
    'Documental',
  ];

  const CinemaGenreFilterBar({
    super.key,
    required this.selectedGenre,
    required this.onGenreSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: defaultGenres.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = defaultGenres[index];
          final isSelected = (selectedGenre == null && genre == 'Todos') ||
              (selectedGenre == genre);

          return _buildFilterChip(genre, isSelected);
        },
      ),
    );
  }

  Widget _buildFilterChip(String genre, bool isSelected) {
    return GestureDetector(
      onTap: () {
        if (genre == 'Todos') {
          onGenreSelected(null);
        } else {
          onGenreSelected(genre);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE50914)
              : const Color(0xFF161616),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE50914)
                : Colors.white.withValues(alpha: 0.12),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFE50914).withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          genre,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
