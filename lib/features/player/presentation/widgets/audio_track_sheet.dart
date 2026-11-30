import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ai_voice_clarity_config.dart';
import '../../domain/entities/audio_hardware_config.dart';
import '../../domain/entities/audio_hardware_profile.dart';
import '../../domain/entities/voice_enhancement_mode.dart';
import 'media_language_preferences_sheet.dart';

/// Modal flotante para selección de pistas de audio, hardware acústico y sincronización labial.
class AudioTrackSheet extends StatefulWidget {
  final List<AudioTrack> tracks;
  final AudioTrack? selectedTrack;
  final double currentDelayMs;
  final AudioHardwareConfig hardwareConfig;
  final AiVoiceClarityConfig voiceClarityConfig;
  final ValueChanged<AudioTrack> onSelectTrack;
  final ValueChanged<double> onDelayChanged;
  final ValueChanged<AudioHardwareConfig>? onHardwareConfigChanged;
  final ValueChanged<AiVoiceClarityConfig>? onVoiceClarityChanged;

  const AudioTrackSheet({
    super.key,
    required this.tracks,
    required this.selectedTrack,
    this.currentDelayMs = 0.0,
    this.hardwareConfig = const AudioHardwareConfig.standard(),
    this.voiceClarityConfig = const AiVoiceClarityConfig.off(),
    required this.onSelectTrack,
    required this.onDelayChanged,
    this.onHardwareConfigChanged,
    this.onVoiceClarityChanged,
  });

  static void show({
    required BuildContext context,
    required List<AudioTrack> tracks,
    required AudioTrack? selectedTrack,
    double currentDelayMs = 0.0,
    AudioHardwareConfig hardwareConfig = const AudioHardwareConfig.standard(),
    AiVoiceClarityConfig voiceClarityConfig = const AiVoiceClarityConfig.off(),
    required ValueChanged<AudioTrack> onSelectTrack,
    required ValueChanged<double> onDelayChanged,
    ValueChanged<AudioHardwareConfig>? onHardwareConfigChanged,
    ValueChanged<AiVoiceClarityConfig>? onVoiceClarityChanged,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => AudioTrackSheet(
        tracks: tracks,
        selectedTrack: selectedTrack,
        currentDelayMs: currentDelayMs,
        hardwareConfig: hardwareConfig,
        voiceClarityConfig: voiceClarityConfig,
        onSelectTrack: onSelectTrack,
        onDelayChanged: onDelayChanged,
        onHardwareConfigChanged: onHardwareConfigChanged,
        onVoiceClarityChanged: onVoiceClarityChanged,
      ),
    );
  }

  @override
  State<AudioTrackSheet> createState() => _AudioTrackSheetState();
}

class _AudioTrackSheetState extends State<AudioTrackSheet> {
  late AudioHardwareConfig _activeConfig;
  late double _activeDelayMs;
  late AiVoiceClarityConfig _activeVoiceConfig;

  @override
  void initState() {
    super.initState();
    _activeDelayMs = widget.currentDelayMs != 0.0
        ? widget.currentDelayMs
        : widget.hardwareConfig.delayMs;
    _activeConfig = widget.hardwareConfig.copyWith(delayMs: _activeDelayMs);
    _activeVoiceConfig = widget.voiceClarityConfig.enabled
        ? widget.voiceClarityConfig
        : widget.hardwareConfig.voiceClarity;
  }

  void _updateConfig(AudioHardwareConfig nextConfig) {
    setState(() {
      _activeConfig = nextConfig;
      _activeDelayMs = nextConfig.delayMs;
    });
    widget.onHardwareConfigChanged?.call(nextConfig);
  }

  void _updateDelay(double nextDelay) {
    final clamped = nextDelay.clamp(
      AudioHardwareConfig.minDelayMs,
      AudioHardwareConfig.maxDelayMs,
    );
    setState(() {
      _activeDelayMs = clamped;
      _activeConfig = _activeConfig.copyWith(delayMs: clamped);
    });
    widget.onDelayChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF161622),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildTitleBar(),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTrackSection(),
                    if (widget.onHardwareConfigChanged != null) ...[
                      const SizedBox(height: 14),
                      _buildHardwareProfileSection(),
                      const SizedBox(height: 14),
                      _buildDialogueAndPassthroughSection(),
                    ],
                    const SizedBox(height: 14),
                    _buildVoiceClaritySection(),
                    const SizedBox(height: 14),
                    _buildDelaySyncSection(),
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
      width: 38,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitleBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.audiotrack_rounded, color: AppTheme.primary, size: 22),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Pistas de Audio & Sincronización',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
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

  Widget _buildTrackSection() {
    if (widget.tracks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No se detectaron pistas de audio alternativas en esta transmisión.',
            style: TextStyle(color: Colors.white54, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PISTAS DISPONIBLES',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        ...widget.tracks.map((track) {
          final isSelected = widget.selectedTrack?.id == track.id;
          final title = _formatAudioTrackTitle(track);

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
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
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
                subtitle: track.channels != null
                    ? Text(
                        track.bitrate != null
                            ? '${track.channels} Canales • ${(track.bitrate! / 1000).round()} kbps'
                            : (track.channels?.toString() == '2'
                                ? 'Stereo 2.0'
                                : '${track.channels} Canales'),
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      )
                    : null,
                onTap: () => widget.onSelectTrack(track),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHardwareProfileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PERFIL DE HARDWARE DE AUDIO',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AudioHardwareProfile.values.map((profile) {
              final isSelected = _activeConfig.profile == profile;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(profile.label),
                  selected: isSelected,
                  selectedColor: AppTheme.primary,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      _updateConfig(_activeConfig.copyWith(
                        profile: profile,
                        delayMs: profile.defaultDelayMs,
                      ));
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _activeConfig.profile.description,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildDialogueAndPassthroughSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MEJORA DE AUDIO & VOCES',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Realce de Voces / Diálogo',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Compresión de rango dinámico (DRC) para mayor claridad nocturna',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
              activeTrackColor: AppTheme.primary,
              value: _activeConfig.dialogueEnhancement,
              onChanged: (val) {
                _updateConfig(_activeConfig.copyWith(dialogueEnhancement: val));
              },
            ),
            const Divider(color: Colors.white10, height: 1),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Passthrough Bitstream Raw',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Envío directo a Receptor AV vía HDMI/Toslink sin decodificar',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
              activeTrackColor: AppTheme.primary,
              value: _activeConfig.passthrough,
              onChanged: (val) {
                _updateConfig(_activeConfig.copyWith(passthrough: val));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDelaySyncSection() {
    final statusText = _activeDelayMs == 0
        ? 'Sincronizado (0 ms)'
        : _activeDelayMs > 0
            ? '+${_activeDelayMs.toStringAsFixed(0)} ms (Audio adelantado)'
            : '${_activeDelayMs.toStringAsFixed(0)} ms (Audio retrasado)';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'SINCRONIZACIÓN DE AUDIO (DELAY)',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  statusText,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: const SliderThemeData(
              trackHeight: 3.5,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: AppTheme.primary,
              inactiveTrackColor: Colors.white24,
              thumbColor: AppTheme.primary,
            ),
            child: Slider(
              value: _activeDelayMs.clamp(
                AudioHardwareConfig.minDelayMs,
                AudioHardwareConfig.maxDelayMs,
              ),
              min: AudioHardwareConfig.minDelayMs,
              max: AudioHardwareConfig.maxDelayMs,
              onChanged: _updateDelay,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildStepButton('-50 ms', () => _updateDelay(_activeDelayMs - 50.0)),
              _buildStepButton('-10 ms', () => _updateDelay(_activeDelayMs - 10.0)),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                onPressed: _activeDelayMs == 0 ? null : () => _updateDelay(0.0),
                child: const Text('Restablecer (0 ms)', style: TextStyle(fontSize: 11)),
              ),
              _buildStepButton('+10 ms', () => _updateDelay(_activeDelayMs + 10.0)),
              _buildStepButton('+50 ms', () => _updateDelay(_activeDelayMs + 50.0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  Widget _buildVoiceClaritySection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _activeVoiceConfig.enabled
              ? AppTheme.primary.withValues(alpha: 0.5)
              : Colors.white10,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.record_voice_over_rounded, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'CLARIDAD DE VOZ & WHISPER BOOST (IA)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_activeConfig.passthrough)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Bypass Passthrough',
                    style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: VoiceEnhancementMode.values.map((mode) {
                final isSelected = _activeVoiceConfig.enabled
                    ? _activeVoiceConfig.mode == mode
                    : mode == VoiceEnhancementMode.off;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(mode.label),
                    selected: isSelected,
                    onSelected: (_) {
                      final newConfig = AiVoiceClarityConfig.forMode(mode);
                      setState(() => _activeVoiceConfig = newConfig);
                      widget.onVoiceClarityChanged?.call(newConfig);
                    },
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_activeVoiceConfig.enabled && _activeVoiceConfig.mode != VoiceEnhancementMode.off) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Intensidad de Realce',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(_activeVoiceConfig.intensity * 100).round()}%',
                  style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.primary,
                thumbColor: AppTheme.primary,
                overlayColor: AppTheme.primary.withValues(alpha: 0.2),
                inactiveTrackColor: Colors.white12,
              ),
              child: Slider(
                value: _activeVoiceConfig.intensity.clamp(0.1, 1.0),
                min: 0.1,
                max: 1.0,
                divisions: 9,
                onChanged: (val) {
                  final newConfig = _activeVoiceConfig.copyWith(intensity: val);
                  setState(() => _activeVoiceConfig = newConfig);
                  widget.onVoiceClarityChanged?.call(newConfig);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _formatAudioTrackTitle(AudioTrack track) {
    if (track.title != null &&
        track.title!.trim().isNotEmpty &&
        track.title!.toLowerCase() != 'und') {
      return track.title!;
    }
    final lang = track.language?.toLowerCase().trim();
    if (lang != null && lang.isNotEmpty) {
      switch (lang) {
        case 'spa':
        case 'es':
        case 'esp':
          return 'Español (España • Castellano)';
        case 'lat':
          return 'Español (Latino — No España)';
        case 'eng':
        case 'en':
          return 'Inglés (Original)';
        case 'fra':
        case 'fr':
          return 'Francés';
        case 'deu':
        case 'de':
          return 'Alemán';
        case 'ita':
        case 'it':
          return 'Italiano';
        default:
          return 'Idioma: ${lang.toUpperCase()}';
      }
    }
    return 'Pista de Audio ${track.id}';
  }
}
