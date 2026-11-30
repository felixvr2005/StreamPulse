import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/actionable_state_view.dart';

/// Overlay de controles superiores para el reproductor VOD.
class VodControlsOverlay extends StatelessWidget {
  final bool isVisible;
  final String title;
  final String serverShortName;
  final String activeLanguageFlag;
  final String activeLanguageCodeUpper;
  final String? nativeStreamUrl;
  final int currentServerIndex;
  final List<Map<String, String>> servers;
  final VoidCallback onBack;
  final ValueChanged<String> onLanguageSelected;
  final VoidCallback? onOpenNativePlayer;
  final VoidCallback onForcePlay;
  final VoidCallback onOpenSubtitles;
  final String? aspectRatioLabel;
  final VoidCallback? onToggleAspectRatio;
  final VoidCallback? onToggleSharpness;
  final bool isSharpnessActive;
  final ValueChanged<int> onServerSelected;
  final VoidCallback onNextServer;
  final VoidCallback onOpenExternal;
  final VoidCallback onReload;
  final VoidCallback? onAiOptimize;

  const VodControlsOverlay({
    super.key,
    required this.isVisible,
    required this.title,
    required this.serverShortName,
    required this.activeLanguageFlag,
    required this.activeLanguageCodeUpper,
    this.nativeStreamUrl,
    required this.currentServerIndex,
    required this.servers,
    required this.onBack,
    required this.onLanguageSelected,
    this.onOpenNativePlayer,
    required this.onForcePlay,
    required this.onOpenSubtitles,
    this.aspectRatioLabel,
    this.onToggleAspectRatio,
    this.onToggleSharpness,
    this.isSharpnessActive = false,
    required this.onServerSelected,
    required this.onNextServer,
    required this.onOpenExternal,
    required this.onReload,
    this.onAiOptimize,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topSafe = math.max(mediaQuery.padding.top, 50.0);
    final leftSafe = math.max(mediaQuery.padding.left, mediaQuery.viewPadding.left);
    final rightSafe = math.max(mediaQuery.padding.right, mediaQuery.viewPadding.right);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 250),
      top: isVisible ? (topSafe > 0 ? topSafe + 4.0 : 16.0) : -120.0,
      left: leftSafe > 0 ? leftSafe + 8.0 : 8.0,
      right: rightSafe > 0 ? rightSafe + 8.0 : 8.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              tooltip: 'Volver',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: onBack,
            ),
            const SizedBox(width: 2),
            Expanded(child: _buildTitleAndBadge()),
            const SizedBox(width: 2),
            _buildLanguageSelector(),
            const SizedBox(width: 2),
            _buildServerSelector(),
            const SizedBox(width: 2),
            IconButton(
              icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 20),
              tooltip: 'Reanudar Play',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              onPressed: onForcePlay,
            ),
            const SizedBox(width: 2),
            _buildMoreOptionsMenu(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreOptionsMenu(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Más opciones de reproducción',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: const Color(0xFF1E1E1E),
      icon: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white24),
        ),
        child: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 18),
      ),
      onSelected: (value) {
        switch (value) {
          case 'native':
            onOpenNativePlayer?.call();
            break;
          case 'subtitles':
            onOpenSubtitles();
            break;
          case 'aspect':
            onToggleAspectRatio?.call();
            break;
          case 'sharpness':
            onToggleSharpness?.call();
            break;
          case 'next_server':
            onNextServer();
            break;
          case 'ai_optimize':
            onAiOptimize?.call();
            break;
          case 'safari':
            onOpenExternal();
            break;
          case 'reload':
            onReload();
            break;
        }
      },
      itemBuilder: (context) => [
        if (nativeStreamUrl != null && nativeStreamUrl!.isNotEmpty)
          const PopupMenuItem(
            value: 'native',
            child: Row(
              children: [
                Icon(Icons.hd_rounded, color: Colors.amberAccent, size: 20),
                SizedBox(width: 10),
                Text('Reproductor Nativo HD', style: TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'subtitles',
          child: Row(
            children: [
              Icon(Icons.subtitles_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Subtítulos (OpenSubtitles)', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        if (onToggleAspectRatio != null)
          PopupMenuItem(
            value: 'aspect',
            child: Row(
              children: [
                const Icon(Icons.aspect_ratio_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text('Aspecto (${aspectRatioLabel ?? "Ajustar"})',
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        if (onToggleSharpness != null)
          PopupMenuItem(
            value: 'sharpness',
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: isSharpnessActive ? const Color(0xFF8C52FF) : Colors.white60,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  isSharpnessActive ? 'Nitidez IA: Activa' : 'Activar Nitidez IA',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'next_server',
          child: Row(
            children: [
              Icon(Icons.skip_next_rounded, color: Colors.amberAccent, size: 20),
              SizedBox(width: 10),
              Text('Siguiente Servidor', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        if (onAiOptimize != null)
          const PopupMenuItem(
            value: 'ai_optimize',
            child: Row(
              children: [
                Icon(Icons.psychology_rounded, color: Color(0xFF00FFA3), size: 20),
                SizedBox(width: 10),
                Text('Sanar y Optimizar con IA', style: TextStyle(color: Color(0xFF00FFA3), fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'safari',
          child: Row(
            children: [
              Icon(Icons.open_in_browser, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Abrir en Safari', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'reload',
          child: Row(
            children: [
              Icon(Icons.refresh, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Recargar Stream', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitleAndBadge() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shield_rounded, color: Colors.greenAccent, size: 12),
              const SizedBox(width: 4),
              const Text(
                'Sin Anuncios • ',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                serverShortName,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageSelector() {
    return PopupMenuButton<String>(
      tooltip: 'Idioma de Audio y Subtítulos',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(activeLanguageFlag, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 2),
            Text(
              activeLanguageCodeUpper,
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 14),
          ],
        ),
      ),
      color: const Color(0xFF1E1E1E),
      onSelected: onLanguageSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'es',
          child: Text('🇪🇸 Español (España • Castellano)', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'en',
          child: Text('🇬🇧 English (V.O.)', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'fr',
          child: Text('🇫🇷 Français', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'de',
          child: Text('🇩🇪 Deutsch', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'it',
          child: Text('🇮🇹 Italiano', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'pt',
          child: Text('🇵🇹 Português', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
        PopupMenuItem(
          value: 'ja',
          child: Text('🇯🇵 日本語 (Anime / V.O.)', style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildServerSelector() {
    return PopupMenuButton<int>(
      tooltip: 'Cambiar Servidor',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.dns_rounded, color: AppTheme.primary, size: 14),
            const SizedBox(width: 3),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 72),
              child: Text(
                serverShortName,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 14),
          ],
        ),
      ),
      color: const Color(0xFF1E1E1E),
      onSelected: onServerSelected,
      itemBuilder: (context) {
        return List.generate(servers.length, (idx) {
          final s = servers[idx];
          final isSelected = idx == currentServerIndex;
          return _buildServerMenuItem(idx, s, isSelected);
        });
      },
    );
  }

  PopupMenuItem<int> _buildServerMenuItem(int idx, Map<String, String> s, bool isSelected) {
    return PopupMenuItem<int>(
      value: idx,
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.check_circle : Icons.circle_outlined,
            color: isSelected ? AppTheme.primary : Colors.white38,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s['name'] ?? '',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
                if (s['desc'] != null)
                  Text(
                    s['desc']!,
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlay de carga estilizado con AdShield + Asistente IA activo (cero pantalla negra).
class VodLoadingOverlay extends StatelessWidget {
  final String serverShortName;
  final String serverDesc;
  final String activeLanguageFlag;
  final String currentLanguageName;
  final String? backdropUrl;
  final String? statusHint;

  const VodLoadingOverlay({
    super.key,
    required this.serverShortName,
    required this.serverDesc,
    required this.activeLanguageFlag,
    required this.currentLanguageName,
    this.backdropUrl,
    this.statusHint,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backdropUrl != null && backdropUrl!.isNotEmpty)
            Opacity(
              opacity: 0.35,
              child: Image.network(
                backdropUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Container(
            color: Colors.black.withValues(alpha: backdropUrl != null ? 0.68 : 0.88),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 38,
                      height: 38,
                      child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      statusHint ?? 'Conectando a $serverShortName...',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        serverDesc,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildBadge(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(activeLanguageFlag, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Audio/Subs: $currentLanguageName • AdShield Activo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlay de error en caso de fallo del marco principal utilizando ActionableStateView.
class VodErrorOverlay extends StatelessWidget {
  final String serverShortName;
  final int currentServerIndex;
  final int totalServers;
  final String? nativeStreamUrl;
  final VoidCallback onRetry;
  final VoidCallback onNextServer;
  final VoidCallback? onOpenNativePlayer;

  const VodErrorOverlay({
    super.key,
    required this.serverShortName,
    required this.currentServerIndex,
    required this.totalServers,
    this.nativeStreamUrl,
    required this.onRetry,
    required this.onNextServer,
    this.onOpenNativePlayer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.92),
      child: ActionableStateView(
        icon: Icons.wifi_off_rounded,
        iconColor: Colors.amberAccent,
        title: 'El servidor "$serverShortName" no respondió a tiempo',
        message:
            'Puedes intentar reintentar la conexión o conmutar a otro servidor de alta disponibilidad.',
        primaryActionLabel: 'Reintentar conexión',
        onPrimaryAction: onRetry,
        secondaryActionLabel: 'Siguiente servidor',
        onSecondaryAction: onNextServer,
        trailing: nativeStreamUrl != null && nativeStreamUrl!.isNotEmpty
            ? TextButton.icon(
                onPressed: onOpenNativePlayer,
                icon: const Icon(Icons.hd_rounded, color: Colors.amberAccent, size: 16),
                label: const Text(
                  'Abrir en Reproductor Nativo HD',
                  style: TextStyle(color: Colors.amberAccent, fontSize: 12),
                ),
              )
            : null,
      ),
    );
  }
}

/// Hint informativo inferior animado.
class VodBottomHintOverlay extends StatelessWidget {
  final bool isVisible;

  const VodBottomHintOverlay({
    super.key,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 250),
      bottom: isVisible ? 10 : -60,
      left: 0,
      right: 0,
      child: SafeArea(
        top: false,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: const Text(
              'Pulsa Play en pantalla o ▶ arriba para iniciar • Cambia de Servidor o Idioma si lo deseas',
              style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón flotante compacto para desplegar el menú de controles cuando están ocultos.
class VodCollapsedMenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const VodCollapsedMenuButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topSafe = math.max(mediaQuery.padding.top, 50.0);
    final rightSafe = math.max(mediaQuery.padding.right, mediaQuery.viewPadding.right);

    return Positioned(
      top: topSafe > 0 ? topSafe + 4.0 : 16.0,
      right: rightSafe > 0 ? rightSafe + 8.0 : 8.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded, color: Colors.amberAccent, size: 16),
                SizedBox(width: 4),
                Text(
                  'Menú',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Overlay para títulos sin señal o no estrenados comercialmente aún.
class VodComingSoonOverlay extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onWatchTrailer;

  const VodComingSoonOverlay({
    super.key,
    required this.title,
    required this.onBack,
    this.onWatchTrailer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D0D12),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E28).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.4), width: 1.5),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 20),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amberAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.movie_creation_outlined, color: Colors.amberAccent, size: 44),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                ),
                child: const Text(
                  'Próximamente en Cines / Streaming',
                  style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Este título está anunciado o en cartelera oficial. Aún no cuenta con emisiones públicas para streaming.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Volver'),
                  ),
                  if (onWatchTrailer != null) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50914),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: onWatchTrailer,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text('Ver Tráiler', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
