import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subtitle_encoding.dart';
import '../../domain/entities/subtitle_style_config.dart';
import 'media_language_preferences_sheet.dart';

/// Modal flotante para selección de subtítulos, sincronización milimétrica
/// y estilizado visual ASS / SRT en tiempo real (Prompt 70).
class SubtitleSettingsSheet extends StatelessWidget {
  final List<SubtitleTrack> tracks;
  final SubtitleTrack? selectedTrack;
  final double currentDelayMs;
  final SubtitleStyleConfig subtitleStyle;
  final ValueChanged<SubtitleTrack> onSelectTrack;
  final ValueChanged<double> onDelayChanged;
  final ValueChanged<SubtitleStyleConfig> onStyleChanged;
  final VoidCallback? onSearchOpenSubtitles;

  const SubtitleSettingsSheet({
    super.key,
    required this.tracks,
    required this.selectedTrack,
    required this.currentDelayMs,
    required this.subtitleStyle,
    required this.onSelectTrack,
    required this.onDelayChanged,
    required this.onStyleChanged,
    this.onSearchOpenSubtitles,
  });

  static void show({
    required BuildContext context,
    required List<SubtitleTrack> tracks,
    required SubtitleTrack? selectedTrack,
    required double currentDelayMs,
    required SubtitleStyleConfig subtitleStyle,
    required ValueChanged<SubtitleTrack> onSelectTrack,
    required ValueChanged<double> onDelayChanged,
    required ValueChanged<SubtitleStyleConfig> onStyleChanged,
    VoidCallback? onSearchOpenSubtitles,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SubtitleSettingsSheet(
        tracks: tracks,
        selectedTrack: selectedTrack,
        currentDelayMs: currentDelayMs,
        subtitleStyle: subtitleStyle,
        onSelectTrack: onSelectTrack,
        onDelayChanged: onDelayChanged,
        onStyleChanged: onStyleChanged,
        onSearchOpenSubtitles: onSearchOpenSubtitles,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E26),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildTitleBar(context),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPreviewCard(),
                    const SizedBox(height: 16),
                    _buildDelaySyncSection(),
                    const SizedBox(height: 16),
                    _buildStyleControls(),
                    const SizedBox(height: 16),
                    _buildTrackSection(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitleBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.subtitles_rounded, color: AppTheme.primary, size: 22),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Subtítulos & Estilo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Color(0xFF00FFA3)),
            tooltip: 'Configurar preferencias globales de idioma y subtítulos',
            onPressed: () {
              Navigator.of(context).pop();
              MediaLanguagePreferencesSheet.show(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    final effectiveAlpha = !subtitleStyle.hasBackgroundBox
        ? 0.0
        : (subtitleStyle.isBackgroundOpaque
            ? 1.0
            : subtitleStyle.backgroundOpacity.clamp(0.0, 1.0));
    final bgColor =
        subtitleStyle.backgroundColor.withValues(alpha: effectiveAlpha);

    return Container(
      width: double.infinity,
      height: 94,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: 4,
            left: 8,
            child: Text(
              'VISTA PREVIA EN VIVO',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Ejemplo de Subtítulo en Pantalla',
              style: TextStyle(
                fontSize: (subtitleStyle.fontSize * 0.45).clamp(14.0, 24.0),
                fontWeight: FontWeight.bold,
                color: subtitleStyle.textColor,
                shadows: [
                  Shadow(
                    color: subtitleStyle.borderColor,
                    offset: const Offset(1.5, 1.5),
                    blurRadius: subtitleStyle.borderSize > 0 ? 3 : 0,
                  ),
                  if (subtitleStyle.shadowOffset > 0)
                    Shadow(
                      color: subtitleStyle.shadowColor,
                      offset: Offset(
                        subtitleStyle.shadowOffset,
                        subtitleStyle.shadowOffset,
                      ),
                      blurRadius: subtitleStyle.shadowOffset * 1.5,
                    ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDelaySyncSection() {
    final statusText = currentDelayMs == 0
        ? 'Sincronizado (0 ms)'
        : currentDelayMs > 0
            ? '+${currentDelayMs.toStringAsFixed(0)} ms (Adelantados)'
            : '${currentDelayMs.toStringAsFixed(0)} ms (Retrasados)';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'SINCRONIZACIÓN',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStepButton(
                  icon: Icons.fast_rewind_rounded,
                  label: '-250 ms',
                  onPressed: () => onDelayChanged(
                    (currentDelayMs - 250.0).clamp(-5000.0, 5000.0),
                  ),
                ),
                const SizedBox(width: 6),
                _buildStepButton(
                  icon: Icons.remove_rounded,
                  label: '-50 ms',
                  onPressed: () => onDelayChanged(
                    (currentDelayMs - 50.0).clamp(-5000.0, 5000.0),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: currentDelayMs == 0 ? null : () => onDelayChanged(0.0),
                  child: const Text('Reset', style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(width: 6),
                _buildStepButton(
                  icon: Icons.add_rounded,
                  label: '+50 ms',
                  onPressed: () => onDelayChanged(
                    (currentDelayMs + 50.0).clamp(-5000.0, 5000.0),
                  ),
                ),
                const SizedBox(width: 6),
                _buildStepButton(
                  icon: Icons.fast_forward_rounded,
                  label: '+250 ms',
                  onPressed: () => onDelayChanged(
                    (currentDelayMs + 250.0).clamp(-5000.0, 5000.0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleControls() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ESTILO VISUAL (ASS & SRT)',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          _buildFontSizeRow(),
          const SizedBox(height: 6),
          _buildTextColorRow(),
          const SizedBox(height: 10),
          _buildShadowRow(),
          const SizedBox(height: 10),
          _buildBackgroundBoxControls(),
          const SizedBox(height: 12),
          _buildEncodingControls(),
        ],
      ),
    );
  }

  Widget _buildFontSizeRow() {
    return Row(
      children: [
        const Text('Tamaño:', style: TextStyle(color: Colors.white70, fontSize: 13)),
        Expanded(
          child: Slider(
            value: subtitleStyle.fontSize,
            min: 24,
            max: 60,
            divisions: 9,
            activeColor: AppTheme.primary,
            inactiveColor: Colors.white12,
            onChanged: (val) => onStyleChanged(
              subtitleStyle.copyWith(fontSize: val),
            ),
          ),
        ),
        Text(
          '${subtitleStyle.fontSize.round()} pt',
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildTextColorRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Text('Color:', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(width: 10),
          _buildColorChip('Blanco', '#FFFFFF', const Color(0xFFFFFFFF)),
          const SizedBox(width: 6),
          _buildColorChip('Amarillo', '#FFEB3B', const Color(0xFFFFEB3B)),
          const SizedBox(width: 6),
          _buildColorChip('Cian', '#00E5FF', const Color(0xFF00E5FF)),
          const SizedBox(width: 6),
          _buildColorChip('Verde', '#69F0AE', const Color(0xFF69F0AE)),
        ],
      ),
    );
  }

  Widget _buildShadowRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Sombra:', style: TextStyle(color: Colors.white70, fontSize: 13)),
            Expanded(
              child: Slider(
                value: subtitleStyle.shadowOffset,
                min: 0.0,
                max: 5.0,
                divisions: 10,
                activeColor: AppTheme.primary,
                inactiveColor: Colors.white12,
                onChanged: (val) => onStyleChanged(
                  subtitleStyle.copyWith(shadowOffset: val),
                ),
              ),
            ),
            Text(
              '${subtitleStyle.shadowOffset.toStringAsFixed(1)} px',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text('Color sombra:', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 8),
              _buildShadowChip('Negro suave', const Color(0xCC000000)),
              const SizedBox(width: 6),
              _buildShadowChip('Negro opaco', const Color(0xFF000000)),
              const SizedBox(width: 6),
              _buildShadowChip('Azul oscuro', const Color(0xCC001F3F)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShadowChip(String label, Color color) {
    final isSelected = subtitleStyle.shadowColor == color;
    return GestureDetector(
      onTap: () => onStyleChanged(subtitleStyle.copyWith(shadowColor: color)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.white24,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundBoxControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Caja de fondo para legibilidad',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            value: subtitleStyle.hasBackgroundBox,
            activeThumbColor: AppTheme.primary,
            onChanged: (val) => onStyleChanged(
              subtitleStyle.copyWith(hasBackgroundBox: val),
            ),
          ),
        ),
        if (subtitleStyle.hasBackgroundBox) ...[
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(left: 12),
              title: const Text(
                'Fondo 100% Opaco',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
              value: subtitleStyle.isBackgroundOpaque,
              activeThumbColor: AppTheme.primary,
              onChanged: (val) => onStyleChanged(
                subtitleStyle.copyWith(isBackgroundOpaque: val),
              ),
            ),
          ),
          if (!subtitleStyle.isBackgroundOpaque)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  const Text('Opacidad:', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: subtitleStyle.backgroundOpacity,
                      min: 0.2,
                      max: 0.95,
                      divisions: 15,
                      activeColor: AppTheme.primary,
                      inactiveColor: Colors.white12,
                      onChanged: (val) => onStyleChanged(
                        subtitleStyle.copyWith(backgroundOpacity: val),
                      ),
                    ),
                  ),
                  Text(
                    '${(subtitleStyle.backgroundOpacity * 100).round()}%',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildEncodingControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CODIFICACIÓN DE CARACTERES (SRT / SUB)',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: SubtitleEncoding.values.map((encoding) {
              final isSelected = subtitleStyle.characterEncoding == encoding;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(encoding.displayName),
                  selected: isSelected,
                  selectedColor: AppTheme.primary.withValues(alpha: 0.25),
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppTheme.primary : Colors.white12,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      onStyleChanged(
                        subtitleStyle.copyWith(characterEncoding: encoding),
                      );
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitleStyle.characterEncoding.description,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColorChip(String label, String hex, Color color) {
    final isSelected = subtitleStyle.textColorHex.toUpperCase() == hex.toUpperCase();
    return GestureDetector(
      onTap: () => onStyleChanged(subtitleStyle.copyWith(textColor: color)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: isSelected ? 1.8 : 0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  static bool isDummyTrack(SubtitleTrack track) {
    final id = track.id.toLowerCase().trim();
    final title = track.title?.toLowerCase().trim();
    return id == 'no' ||
        id == 'auto' ||
        title == 'no' ||
        title == 'auto' ||
        title == 'subtítulo no' ||
        title == 'subtítulo auto';
  }

  Widget _buildTrackSection(BuildContext context) {
    final hasNoSub = selectedTrack == null || selectedTrack?.id == 'no';
    final filteredTracks = tracks.where((t) => !isDummyTrack(t)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PISTAS DE SUBTÍTULOS',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        _buildTrackTile(
          title: 'Desactivar Subtítulos',
          isSelected: hasNoSub,
          onTap: () => onSelectTrack(SubtitleTrack.no()),
        ),
        if (filteredTracks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No hay pistas de subtítulos embebidas en el stream.',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
          )
        else
          ...filteredTracks.map((track) {
            final isSelected = selectedTrack?.id == track.id;
            final title = _formatSubtitleTrackTitle(track);
            return _buildTrackTile(
              title: title,
              isSelected: isSelected,
              onTap: () => onSelectTrack(track),
            );
          }),
        if (onSearchOpenSubtitles != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.cloud_download_rounded, size: 18),
              label: const Text(
                'Buscar en OpenSubtitles v3',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
                onSearchOpenSubtitles!();
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTrackTile({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          dense: true,
          leading: Icon(
            isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: isSelected ? AppTheme.primary : Colors.white38,
            size: 20,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildStepButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  static String _formatSubtitleTrackTitle(SubtitleTrack track) {
    if (track.title != null &&
        track.title!.trim().isNotEmpty &&
        track.title!.toLowerCase() != 'und') {
      return track.title!;
    }
    final lang = track.language?.toLowerCase().trim();
    if (lang != null && lang.isNotEmpty) {
      if (lang.startsWith('es') || lang == 'spa') return 'Español (Castellano)';
      if (lang.startsWith('en') || lang == 'eng') return 'Inglés';
      if (lang.startsWith('fr') || lang == 'fra') return 'Francés';
      if (lang.startsWith('de') || lang == 'deu') return 'Alemán';
      if (lang.startsWith('it') || lang == 'ita') return 'Italiano';
      if (lang.startsWith('pt') || lang == 'por') return 'Portugués';
      if (lang.startsWith('ja') || lang == 'jpn') return 'Japonés';
      return 'Subtítulo: ${lang.toUpperCase()}';
    }
    return 'Subtítulo ${track.id}';
  }
}
