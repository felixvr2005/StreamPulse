import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/media_language_preferences.dart';
import '../providers/media_language_preferences_provider.dart';

/// Modelo descriptivo de idioma para las opciones del selector.
class _LanguageOption {
  final String code;
  final String flag;
  final String name;
  final List<String> aliases;

  const _LanguageOption({
    required this.code,
    required this.flag,
    required this.name,
    required this.aliases,
  });
}

const List<_LanguageOption> _supportedLanguages = [
  _LanguageOption(
    code: 'es',
    flag: '🇪🇸',
    name: 'Español (España • Castellano)',
    aliases: ['es', 'spa', 'esp', 'castellano', 'spanish', 'es-es', 'españa'],
  ),
  _LanguageOption(
    code: 'en',
    flag: '🇺🇸',
    name: 'English (Original)',
    aliases: ['en', 'eng', 'english'],
  ),
  _LanguageOption(
    code: 'ja',
    flag: '🇯🇵',
    name: 'Japonés (Anime / V.O.)',
    aliases: ['ja', 'jpn', 'japanese'],
  ),
  _LanguageOption(
    code: 'fr',
    flag: '🇫🇷',
    name: 'Français',
    aliases: ['fr', 'fra', 'fre', 'french'],
  ),
  _LanguageOption(
    code: 'de',
    flag: '🇩🇪',
    name: 'Deutsch',
    aliases: ['de', 'deu', 'ger', 'german'],
  ),
  _LanguageOption(
    code: 'it',
    flag: '🇮🇹',
    name: 'Italiano',
    aliases: ['it', 'ita', 'italian'],
  ),
  _LanguageOption(
    code: 'pt',
    flag: '🇧🇷',
    name: 'Português',
    aliases: ['pt', 'por', 'portuguese'],
  ),
];

/// Modal flotante para la configuración centralizada de idiomas de audio y activación
/// inteligente de subtítulos en todo el catálogo de StreamPulse (Prompt 89).
class MediaLanguagePreferencesSheet extends ConsumerWidget {
  const MediaLanguagePreferencesSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => const MediaLanguagePreferencesSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(mediaLanguagePreferencesProvider);
    final notifier = ref.read(mediaLanguagePreferencesProvider.notifier);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF161822),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildHeader(context, notifier),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAudioLanguageSection(prefs, notifier),
                    const SizedBox(height: 20),
                    _buildSubtitleLanguageSection(prefs, notifier),
                    const SizedBox(height: 20),
                    _buildPolicySection(prefs, notifier),
                    const SizedBox(height: 20),
                    _buildAccessibilitySection(prefs, notifier),
                    const SizedBox(height: 20),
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
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, MediaLanguagePreferencesNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.record_voice_over_rounded, color: Color(0xFF00FFA3), size: 22),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio y Subtítulos Automáticos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Preferencia inteligente para películas, series y directos',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => notifier.resetToDefaults(),
            child: const Text(
              'Restablecer',
              style: TextStyle(color: Color(0xFF00F0FF), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioLanguageSection(
    MediaLanguagePreferences prefs,
    MediaLanguagePreferencesNotifier notifier,
  ) {
    final primaryAudio = prefs.preferredAudioLanguages.isNotEmpty
        ? prefs.preferredAudioLanguages.first
        : 'es';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.audiotrack_rounded, color: Color(0xFF00F0FF), size: 16),
            SizedBox(width: 8),
            Text(
              'Idioma de Audio Preferido',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'La app elegirá este idioma como primera opción al reproducir contenido multiaudio.',
          style: TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _supportedLanguages.map((opt) {
            final isSelected = primaryAudio == opt.code ||
                (opt.code == 'es' &&
                    (primaryAudio == 'spa' ||
                        primaryAudio == 'castellano' ||
                        primaryAudio == 'es-es'));
            return ChoiceChip(
              key: Key('audio_lang_${opt.code}'),
              avatar: Text(opt.flag, style: const TextStyle(fontSize: 14)),
              label: Text(
                opt.name,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF00F0FF),
              backgroundColor: const Color(0xFF222634),
              onSelected: (_) {
                final newOrder = [opt.code, ...opt.aliases, 'es', 'en'];
                notifier.setPreferredAudioLanguages(newOrder);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSubtitleLanguageSection(
    MediaLanguagePreferences prefs,
    MediaLanguagePreferencesNotifier notifier,
  ) {
    final primarySub = prefs.preferredSubtitleLanguages.isNotEmpty
        ? prefs.preferredSubtitleLanguages.first
        : 'es';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.subtitles_rounded, color: Color(0xFF00FFA3), size: 16),
            SizedBox(width: 8),
            Text(
              'Idioma de Subtítulos Preferido',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Pista de subtítulos que se activará cuando la política inteligente lo requiera.',
          style: TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _supportedLanguages.map((opt) {
            final isSelected = primarySub == opt.code ||
                (opt.code == 'es' &&
                    (primarySub == 'spa' ||
                        primarySub == 'castellano' ||
                        primarySub == 'es-es'));
            return ChoiceChip(
              key: Key('sub_lang_${opt.code}'),
              avatar: Text(opt.flag, style: const TextStyle(fontSize: 14)),
              label: Text(
                opt.name,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF00FFA3),
              backgroundColor: const Color(0xFF222634),
              onSelected: (_) {
                final newOrder = [opt.code, ...opt.aliases, 'es', 'en'];
                notifier.setPreferredSubtitleLanguages(newOrder);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPolicySection(
    MediaLanguagePreferences prefs,
    MediaLanguagePreferencesNotifier notifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: Colors.amberAccent, size: 16),
            SizedBox(width: 8),
            Text(
              'Política de Activación Inteligente',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: const Color(0xFF202330),
          borderRadius: BorderRadius.circular(10),
          child: RadioGroup<SubtitleActivationPolicy>(
            groupValue: prefs.subtitlePolicy,
            onChanged: (val) {
              if (val != null) notifier.setSubtitlePolicy(val);
            },
            child: Column(
              children: SubtitleActivationPolicy.values.map((policy) {
                final isSelected = prefs.subtitlePolicy == policy;
                return RadioListTile<SubtitleActivationPolicy>(
                  value: policy,
                  title: Text(
                    policy.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  dense: true,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccessibilitySection(
    MediaLanguagePreferences prefs,
    MediaLanguagePreferencesNotifier notifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Accesibilidad y Opciones Avanzadas',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Material(
          color: const Color(0xFF202330),
          borderRadius: BorderRadius.circular(10),
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('switch_hearing_impaired'),
                title: const Text(
                  'Subtítulos SDH / CC (Sordos)',
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Prioriza descripciones auditivas y efectos sonoros',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                value: prefs.preferHearingImpaired,
                activeThumbColor: const Color(0xFF00FFA3),
                dense: true,
                onChanged: (val) => notifier.toggleHearingImpaired(val),
              ),
              const Divider(color: Colors.white10, height: 1),
              SwitchListTile(
                key: const Key('switch_forced_subtitles'),
                title: const Text(
                  'Preferir subtítulos forzados',
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Muestra traducción automática de carteles o diálogos en lengua extranjera',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                value: prefs.preferForcedSubtitles,
                activeThumbColor: const Color(0xFF00FFA3),
                dense: true,
                onChanged: (val) => notifier.toggleForcedSubtitles(val),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
