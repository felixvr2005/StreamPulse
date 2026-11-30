import 'package:flutter/material.dart';
import '../../application/scraping_sandbox_coordinator.dart';

/// Barra de selección de presets de desarrollador para pruebas de scraping
class ScrapingPresetChips extends StatelessWidget {
  final List<ScrapingPreset> presets;
  final ScrapingPreset? selectedPreset;
  final ValueChanged<ScrapingPreset> onSelectPreset;

  const ScrapingPresetChips({
    super.key,
    required this.presets,
    this.selectedPreset,
    required this.onSelectPreset,
  });

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: presets.map((preset) {
          final isSelected = selectedPreset?.name == preset.name;
          return ActionChip(
            avatar: Icon(
              _resolvePresetIcon(preset.name),
              size: 16,
              color: isSelected ? Colors.cyanAccent : Colors.grey[400],
            ),
            label: Text(
              preset.name,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.cyanAccent : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            backgroundColor: isSelected ? Colors.cyan.withValues(alpha: 0.2) : Colors.grey[850],
            side: BorderSide(
              color: isSelected ? Colors.cyanAccent : Colors.white12,
            ),
            tooltip: preset.description,
            onPressed: () => onSelectPreset(preset),
          );
        }).toList(),
      ),
    );
  }

  IconData _resolvePresetIcon(String name) {
    if (name.contains('Stream') || name.contains('Video')) {
      return Icons.play_circle_outline;
    }
    if (name.contains('JSON') || name.contains('Media')) {
      return Icons.schema_outlined;
    }
    if (name.contains('SSRF') || name.contains('Security')) {
      return Icons.security;
    }
    return Icons.code;
  }
}
