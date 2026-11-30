import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Vista fallback y centro de control del reproductor VOD para entornos Web (`kIsWeb`).
///
/// Permite reproducir contenido VOD de forma segura en navegador evitando
/// bloqueos de CORS, popups invasivos y excepciones de WebViewController no disponible.
class VodWebPlayerFallback extends StatelessWidget {
  final String title;
  final String serverName;
  final String serverShortName;
  final String serverDesc;
  final String serverUrl;
  final String activeLanguageFlag;
  final String currentLanguageName;
  final String? nativeStreamUrl;
  final VoidCallback onOpenExternal;
  final VoidCallback onOpenNativePlayer;
  final VoidCallback onNextServer;

  const VodWebPlayerFallback({
    super.key,
    required this.title,
    required this.serverName,
    required this.serverShortName,
    required this.serverDesc,
    required this.serverUrl,
    required this.activeLanguageFlag,
    required this.currentLanguageName,
    this.nativeStreamUrl,
    required this.onOpenExternal,
    required this.onOpenNativePlayer,
    required this.onNextServer,
  });

  @override
  Widget build(BuildContext context) {
    final hasNative = nativeStreamUrl != null && nativeStreamUrl!.isNotEmpty;

    return Container(
      color: const Color(0xFF0D0E12),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF161922),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ícono de cine brillante
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primary,
                          AppTheme.primary.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Título del contenido
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Badges: Servidor y Lenguaje
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildChip(
                        icon: Icons.dns_rounded,
                        label: serverShortName,
                        color: Colors.cyanAccent,
                      ),
                      _buildChip(
                        icon: Icons.language_rounded,
                        label: '$activeLanguageFlag $currentLanguageName',
                        color: Colors.amberAccent,
                      ),
                      _buildChip(
                        icon: Icons.shield_rounded,
                        label: 'AdShield Protegido',
                        color: Colors.greenAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Nombre y descripción del servidor
                  Text(
                    serverName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    serverDesc,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (serverUrl.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Origen: ${Uri.tryParse(serverUrl)?.host ?? serverUrl}',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Botón principal de reproducción
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onOpenExternal,
                      icon: const Icon(Icons.open_in_new_rounded, size: 20),
                      label: const Text(
                        'Iniciar Reproducción en Pantalla Completa',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Botón de reproducción nativa (si existe stream directo)
                  if (hasNative) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: onOpenNativePlayer,
                        icon: const Icon(Icons.live_tv_rounded, size: 18),
                        label: const Text('Reproducir vía HLS Directo'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Botón para probar siguiente servidor
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                    ),
                    onPressed: onNextServer,
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Cambiar a Servidor / Espejo Alternativo'),
                  ),
                  const SizedBox(height: 12),

                  // Nota de seguridad y privacidad
                  const Text(
                    'Modo Web: Conexión cifrada y blindada contra redirecciones maliciosas y popups.',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
