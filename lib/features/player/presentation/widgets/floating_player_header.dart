import 'package:flutter/material.dart';

import '../../../cast/presentation/widgets/cast_dialog.dart';
import '../../domain/entities/stream_source.dart';
import 'player_customization_sheet.dart';

/// Barra superior flotante rediseñada, simétrica y limpia sin recortes ni colisiones (Prompt 5).
class FloatingPlayerHeader extends StatelessWidget {
  final String title;
  final List<StreamSource> sources;
  final int currentSourceIndex;
  final bool isHdrActive;
  final bool isStatsVisible;
  final bool isQuickSubtitleSyncVisible;
  final bool isQuickAudioSyncVisible;
  final VoidCallback onBack;
  final VoidCallback onOpenServerSelector;
  final VoidCallback? onOpenAudioSheet;
  final VoidCallback? onOpenSubtitleSheet;
  final VoidCallback? onOpenDisplaySheet;
  final VoidCallback onToggleStats;
  final VoidCallback? onToggleQuickSubtitleSync;
  final VoidCallback? onToggleQuickAudioSync;
  final VoidCallback? onTogglePip;
  final VoidCallback? onToggleLock;
  final VoidCallback? onOpenAlternativeSignals;
  final VoidCallback? onOpenCustomization;
  final VoidCallback? onOpenCast;
  final String? activeSignalTierLabel;
  final Color accentColor;
  final double controlsBackgroundOpacity;
  final double buttonSizeScale;

  const FloatingPlayerHeader({
    super.key,
    required this.title,
    required this.sources,
    required this.currentSourceIndex,
    required this.isHdrActive,
    required this.isStatsVisible,
    this.isQuickSubtitleSyncVisible = false,
    this.isQuickAudioSyncVisible = false,
    required this.onBack,
    required this.onOpenServerSelector,
    this.onOpenAudioSheet,
    this.onOpenSubtitleSheet,
    this.onOpenDisplaySheet,
    required this.onToggleStats,
    this.onToggleQuickSubtitleSync,
    this.onToggleQuickAudioSync,
    this.onTogglePip,
    this.onToggleLock,
    this.onOpenAlternativeSignals,
    this.onOpenCustomization,
    this.onOpenCast,
    this.activeSignalTierLabel,
    this.accentColor = const Color(0xFF00E676),
    this.controlsBackgroundOpacity = 0.75,
    this.buttonSizeScale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final scale = buttonSizeScale;
    final opacity = controlsBackgroundOpacity;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: opacity),
              Colors.black.withValues(alpha: opacity * 0.45),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                  tooltip: 'Atrás',
                  scale: scale,
                ),
                const SizedBox(width: 8),
                Expanded(child: _buildTitleAndBadges(accentColor, scale)),
                const SizedBox(width: 6),
                ..._buildActionIcons(context, accentColor, scale),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleAndBadges(Color accentColor, double scale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.5 * scale.clamp(0.9, 1.1),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (sources.isNotEmpty) ...[
                _buildServerPill(accentColor),
                const SizedBox(width: 6),
              ],
              if (activeSignalTierLabel != null) ...[
                _buildSignalPill(),
                const SizedBox(width: 6),
              ],
              if (isHdrActive) ...[
                _buildHdrPill(),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildActionIcons(
    BuildContext context,
    Color accentColor,
    double scale,
  ) {
    return [
      _buildIconButton(
        icon: Icons.palette_rounded,
        color: accentColor,
        onPressed: onOpenCustomization ?? () => PlayerCustomizationSheet.show(context),
        tooltip: 'Personalizar reproductor',
        scale: scale,
      ),
      _buildIconButton(
        icon: Icons.speed_rounded,
        color: isStatsVisible ? accentColor : Colors.white,
        onPressed: onToggleStats,
        tooltip: 'Telemetría',
        scale: scale,
      ),
      if (onTogglePip != null)
        _buildIconButton(
          icon: Icons.picture_in_picture_alt_rounded,
          onPressed: onTogglePip!,
          tooltip: 'Picture-in-Picture',
          scale: scale,
        ),
      if (onToggleLock != null)
        _buildIconButton(
          icon: Icons.lock_outline_rounded,
          onPressed: onToggleLock!,
          tooltip: 'Bloquear controles táctiles',
          scale: scale,
        ),
      _buildIconButton(
        icon: Icons.cast_rounded,
        onPressed: onOpenCast ??
            () => CastDialog.show(
                  context,
                  mediaUrl: sources.isNotEmpty ? sources[currentSourceIndex].url : '',
                  mediaTitle: title,
                ),
        tooltip: 'Transmitir pantalla',
        scale: scale,
      ),
    ];
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    Color color = Colors.white,
    double scale = 1.0,
  }) {
    final effectiveSize = (22.0 * scale).clamp(18.0, 26.0);
    final targetSize = (44.0 * scale).clamp(44.0, 56.0);

    return IconButton(
      icon: Icon(icon, color: color, size: effectiveSize),
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(8),
      constraints: BoxConstraints(minWidth: targetSize, minHeight: targetSize),
    );
  }

  Widget _buildServerPill(Color accentColor) {
    return GestureDetector(
      onTap: onOpenServerSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.55),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.dns_rounded, color: accentColor, size: 11),
            const SizedBox(width: 4),
            Text(
              'Espejo ${currentSourceIndex + 1}/${sources.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalPill() {
    return GestureDetector(
      onTap: onOpenAlternativeSignals,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF2979FF).withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF2979FF).withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
        child: Text(
          activeSignalTierLabel!,
          style: const TextStyle(
            color: Color(0xFF82B1FF),
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHdrPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF00E676).withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF00E676).withValues(alpha: 0.5),
          width: 0.8,
        ),
      ),
      child: const Text(
        'HDR 10-bit',
        style: TextStyle(
          color: Color(0xFF00E676),
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
