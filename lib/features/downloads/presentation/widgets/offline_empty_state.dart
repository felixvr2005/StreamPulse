import 'package:flutter/material.dart';

/// Estado visual cuando no hay descargas offline almacenadas.
class OfflineEmptyState extends StatelessWidget {
  final VoidCallback? onExplore;

  const OfflineEmptyState({
    super.key,
    this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1E2B),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF262A3B), width: 2),
              ),
              child: const Icon(
                Icons.download_for_offline_rounded,
                size: 64,
                color: Color(0xFF00E5FF),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sin descargas offline',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Descarga películas y series para disfrutar de reproducción instantánea sin conexión a internet, protegidas con cifrado DRM de grado militar.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white60,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
