import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/player_customization_config.dart';
import '../providers/player_customization_provider.dart';

/// Modal flotante para la personalización rápida del reproductor de vídeo (Prompt 5).
class PlayerCustomizationSheet extends ConsumerWidget {
  const PlayerCustomizationSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const PlayerCustomizationSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(playerCustomizationProvider);
    final notifier = ref.read(playerCustomizationProvider.notifier);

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
            _buildTitleBar(config.accentColor),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAccentColorSection(config, notifier),
                    const SizedBox(height: 20),
                    _buildBackgroundOpacitySection(config, notifier),
                    const SizedBox(height: 20),
                    _buildButtonScaleSection(config, notifier),
                    const SizedBox(height: 20),
                    _buildDoubleTapSection(config, notifier),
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

  Widget _buildTitleBar(Color accentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.palette_rounded, color: accentColor, size: 22),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Personalización del Reproductor',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccentColorSection(
    PlayerCustomizationConfig config,
    PlayerCustomizationNotifier notifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'COLOR DE ACENTO',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: PlayerAccentColor.presets.map((preset) {
            final isSelected = config.accentColorValue == preset.color.toARGB32();
            return InkWell(
              onTap: () => notifier.setAccentColor(preset.color.toARGB32()),
              borderRadius: BorderRadius.circular(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? preset.color.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? preset.color : Colors.white12,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: preset.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        preset.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBackgroundOpacitySection(
    PlayerCustomizationConfig config,
    PlayerCustomizationNotifier notifier,
  ) {
    const options = [
      ('Sutil (35%)', 0.35),
      ('Medio (55%)', 0.55),
      ('Estándar (75%)', 0.75),
      ('Intenso (90%)', 0.90),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OPACIDAD DE FONDO DE CONTROLES',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final isSelected =
                (config.controlsBackgroundOpacity - opt.$2).abs() < 0.05;
            return ChoiceChip(
              label: Text(opt.$1),
              selected: isSelected,
              selectedColor: config.accentColor,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => notifier.setControlsBackgroundOpacity(opt.$2),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildButtonScaleSection(
    PlayerCustomizationConfig config,
    PlayerCustomizationNotifier notifier,
  ) {
    const scales = [
      ('Compacto (0.85x)', 0.85),
      ('Estándar (1.0x)', 1.0),
      ('Grande (1.2x)', 1.2),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TAMAÑO DE BOTONES & HIT TARGETS',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: scales.map((scale) {
            final isSelected =
                (config.buttonSizeScale - scale.$2).abs() < 0.05;
            return ChoiceChip(
              label: Text(scale.$1),
              selected: isSelected,
              selectedColor: config.accentColor,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => notifier.setButtonSizeScale(scale.$2),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDoubleTapSection(
    PlayerCustomizationConfig config,
    PlayerCustomizationNotifier notifier,
  ) {
    const secondsOptions = [5, 10, 15, 30];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.touch_app_rounded, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Doble toque para adelantar / retroceder',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Switch(
                value: config.enableDoubleTapSeek,
                activeThumbColor: config.accentColor,
                activeTrackColor: config.accentColor.withValues(alpha: 0.35),
                onChanged: notifier.setEnableDoubleTapSeek,
              ),
            ],
          ),
          if (config.enableDoubleTapSeek) ...[
            const SizedBox(height: 8),
            const Text(
              'Intervalo de salto por doble toque:',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: secondsOptions.map((sec) {
                final isSelected = config.doubleTapSeekSeconds == sec;
                return ChoiceChip(
                  label: Text('±${sec}s'),
                  selected: isSelected,
                  selectedColor: config.accentColor,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.white70,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) => notifier.setDoubleTapSeekSeconds(sec),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
