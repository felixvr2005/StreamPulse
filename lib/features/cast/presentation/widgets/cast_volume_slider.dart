import 'package:flutter/material.dart';

/// Control deslizante de volumen remoto con botón de silencio interactivo.
class CastVolumeSlider extends StatelessWidget {
  final double volume;
  final bool isMuted;
  final ValueChanged<double> onVolumeChanged;
  final VoidCallback onMuteToggled;

  const CastVolumeSlider({
    super.key,
    required this.volume,
    required this.isMuted,
    required this.onVolumeChanged,
    required this.onMuteToggled,
  });

  IconData _getVolumeIcon() {
    if (isMuted || volume == 0.0) return Icons.volume_off_rounded;
    if (volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(_getVolumeIcon()),
          color: isMuted ? Colors.redAccent : Colors.white70,
          iconSize: 22,
          tooltip: isMuted ? 'Restaurar audio' : 'Silenciar TV',
          onPressed: onMuteToggled,
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF00E5FF),
              inactiveTrackColor: const Color(0xFF2C3246),
              thumbColor: const Color(0xFF00E5FF),
              overlayColor: const Color(0xFF00E5FF).withValues(alpha: 0.2),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: isMuted ? 0.0 : volume.clamp(0.0, 1.0),
              min: 0.0,
              max: 1.0,
              onChanged: onVolumeChanged,
            ),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            isMuted ? 'Mute' : '${(volume * 100).round()}%',
            style: const TextStyle(color: Colors.white60, fontSize: 11),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
