import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_typography.dart';
import '../../../community_localization/presentation/providers/community_localization_providers.dart';
import '../../../metadata_language/domain/entities/metadata_language.dart';
import '../../../metadata_language/presentation/providers/metadata_language_providers.dart';
import '../../../metadata_language/presentation/widgets/metadata_language_selector_sheet.dart';
import '../../../player/presentation/providers/media_language_preferences_provider.dart';
import '../../../player/presentation/widgets/media_language_preferences_sheet.dart';
import '../../../sync/presentation/widgets/cloud_sync_dialog.dart';
import '../../../theme/domain/entities/neon_accent.dart';
import '../../../theme/presentation/providers/theme_providers.dart';
import '../../domain/entities/app_personalization_config.dart';
import '../providers/personalization_providers.dart';

/// Modal central de personalización completa de la aplicación.
///
/// Unifica en un único centro de mando:
/// - Selector de acento Neón reactivo.
/// - Modo OLED Pure Black (ahorro energético y negros puros).
/// - Densidad visual de interfaz (Compacto / Cómodo / Espacioso).
/// - Efectos visuales avanzados (Resplandor en carátulas, degradados).
/// - Accesos directos a preferencias de Audio, Subtítulos y Metadatos TMDB.
/// - Sincronización instantánea de preferencias en la nube.
class AppPersonalizationSheet extends ConsumerWidget {
  const AppPersonalizationSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AppPersonalizationSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final persConfig = ref.watch(personalizationConfigProvider);
    final communityLocale = ref.watch(communityLocalizationNotifierProvider);
    final mediaPrefs = ref.watch(mediaLanguagePreferencesProvider);
    final accent = themeConfig.neonAccent.color;
    final isOled = themeConfig.oledPureBlack;

    return Material(
      color: AppColors.resolveSurface1(oledPureBlack: isOled),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(ConcentricRadii.xl)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: accent.withValues(alpha: 0.35), width: 1.5),
          ),
        ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: accent, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('personalization.title'),
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        context.tr('personalization.subtitle'),
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white60),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 20),

          // Content List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              physics: const BouncingScrollPhysics(),
              children: [
                // 1. Selector de Acento Neón
                _buildSectionHeader('Acento Neón Activo', Icons.palette_outlined, accent),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: NeonAccent.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final item = NeonAccent.values[index];
                      final isSelected = themeConfig.neonAccent == item;
                      return GestureDetector(
                        onTap: () {
                          ref.read(themeConfigProvider.notifier).setNeonAccent(item);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? item.color.withValues(alpha: 0.22)
                                : AppColors.surface2,
                            borderRadius: BorderRadius.circular(ConcentricRadii.md),
                            border: Border.all(
                              color: isSelected ? item.color : Colors.white12,
                              width: isSelected ? 1.8 : 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: item.color.withValues(alpha: 0.6),
                                            blurRadius: 6,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.displayName,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Pantalla & Densidad
                _buildSectionHeader('Entorno Visual & Pantalla', Icons.display_settings_rounded, accent),
                const SizedBox(height: 8),

                // OLED Pure Black Switch
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: accent,
                  title: const Text('Modo OLED Pure Black (Negros Puros)', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Fondo negro #000000 para pantallas OLED y máximo ahorro de batería', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  value: themeConfig.oledPureBlack,
                  onChanged: (val) {
                    ref.read(themeConfigProvider.notifier).setOledPureBlack(val);
                  },
                ),

                // UI Density Selector
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Densidad Visual', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          Text('Espaciado y escala de elementos', style: TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                    ),
                    SegmentedButton<UiDensity>(
                      segments: UiDensity.values.map((d) {
                        return ButtonSegment(
                          value: d,
                          label: Text(d.displayName, style: const TextStyle(fontSize: 11)),
                        );
                      }).toList(),
                      selected: {persConfig.density},
                      onSelectionChanged: (set) {
                        ref.read(personalizationConfigProvider.notifier).setDensity(set.first);
                      },
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected) ? accent : Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),

                // Poster Glow & Gradients
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: accent,
                  title: const Text('Resplandor Neón en Carátulas', style: TextStyle(color: Colors.white, fontSize: 13)),
                  subtitle: const Text('Efecto glow difuminado sobre pósteres enfocados', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  value: persConfig.enablePosterGlow,
                  onChanged: (_) {
                    ref.read(personalizationConfigProvider.notifier).togglePosterGlow();
                  },
                ),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: accent,
                  title: const Text('Insignias de Emisión en Directo (LIVE)', style: TextStyle(color: Colors.white, fontSize: 13)),
                  subtitle: const Text('Mostrar distintivos parpadeantes sobre eventos activos', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  value: persConfig.showLiveBadges,
                  onChanged: (_) {
                    ref.read(personalizationConfigProvider.notifier).toggleLiveBadges();
                  },
                ),

                const SizedBox(height: 18),

                // 3. Idioma de la Aplicación (4 Nativos)
                _buildSectionHeader(
                  context.tr('personalization.native_languages'),
                  Icons.language_rounded,
                  accent,
                ),
                const SizedBox(height: 6),
                Text(
                  communityLocale.activeLanguageCode.toLowerCase().startsWith('en')
                      ? 'Select 1 of the 4 native offline languages for the entire app UI and audio.'
                      : communityLocale.activeLanguageCode.toLowerCase().startsWith('fr')
                          ? 'Sélectionnez 1 des 4 langues natives pour l\'interface et l\'audio.'
                          : communityLocale.activeLanguageCode.toLowerCase().startsWith('de')
                              ? 'Wählen Sie 1 der 4 nativen Sprachen für App-Oberfläche und Audio.'
                              : 'Selecciona 1 de los 4 idiomas nativos para la app completa y audio.',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    (code: 'es', name: 'Español', flag: '🇪🇸', meta: MetadataLanguage.spanishSpain),
                    (code: 'en', name: 'English', flag: '🇬🇧', meta: MetadataLanguage.englishUs),
                    (code: 'fr', name: 'Français', flag: '🇫🇷', meta: MetadataLanguage.french),
                    (code: 'de', name: 'Deutsch', flag: '🇩🇪', meta: MetadataLanguage.german),
                  ].map((lang) {
                    final isSelected = communityLocale.activeLanguageCode.toLowerCase().startsWith(lang.code);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () {
                            ref.read(communityLocalizationNotifierProvider.notifier).selectLanguage(lang.code);
                            ref.read(mediaLanguagePreferencesProvider.notifier).setPrimaryAudioLanguage(lang.code);
                            ref.read(metadataLanguageConfigProvider.notifier).setLanguage(lang.meta);
                          },
                          borderRadius: BorderRadius.circular(ConcentricRadii.md),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? accent.withValues(alpha: 0.22)
                                  : AppColors.surface2,
                              borderRadius: BorderRadius.circular(ConcentricRadii.md),
                              border: Border.all(
                                color: isSelected ? accent : Colors.white12,
                                width: isSelected ? 1.8 : 1.0,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(lang.flag, style: const TextStyle(fontSize: 22)),
                                const SizedBox(height: 4),
                                Text(
                                  lang.name,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : Colors.white70,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 4. Idioma de Reproducción de Audio
                _buildSectionHeader(
                  context.tr('personalization.audio_lang'),
                  Icons.audiotrack_rounded,
                  accent,
                ),
                const SizedBox(height: 6),
                Text(
                  communityLocale.activeLanguageCode.toLowerCase().startsWith('en')
                      ? 'Deterministic audio track language priority during playback (zero random audio).'
                      : communityLocale.activeLanguageCode.toLowerCase().startsWith('fr')
                          ? 'Priorité déterministe de la piste audio lors de la lecture (aucun son aléatoire).'
                          : communityLocale.activeLanguageCode.toLowerCase().startsWith('de')
                              ? 'Deterministische Tonspur-Priorität bei der Wiedergabe (kein zufälliges Audio).'
                              : 'Prioridad determinista de pistas de audio en reproducción (cero audios aleatorios).',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    (code: 'es', label: '🇪🇸 Español'),
                    (code: 'en', label: '🇬🇧 English'),
                    (code: 'fr', label: '🇫🇷 Français'),
                    (code: 'de', label: '🇩🇪 Deutsch'),
                  ].map((audioOpt) {
                    final isAudioSelected = mediaPrefs.preferredAudioLanguages.isNotEmpty &&
                        mediaPrefs.preferredAudioLanguages.first.toLowerCase().startsWith(audioOpt.code);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () {
                            ref.read(mediaLanguagePreferencesProvider.notifier).setPrimaryAudioLanguage(audioOpt.code);
                          },
                          borderRadius: BorderRadius.circular(ConcentricRadii.sm),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                            decoration: BoxDecoration(
                              color: isAudioSelected
                                  ? const Color(0xFF00FFA3).withValues(alpha: 0.22)
                                  : AppColors.surface2,
                              borderRadius: BorderRadius.circular(ConcentricRadii.sm),
                              border: Border.all(
                                color: isAudioSelected ? const Color(0xFF00FFA3) : Colors.white12,
                                width: isAudioSelected ? 1.8 : 1.0,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                audioOpt.label,
                                style: TextStyle(
                                  color: isAudioSelected ? Colors.white : Colors.white70,
                                  fontWeight: isAudioSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 5. Preferencias de Audio y Subtítulos Avanzadas
                _buildSectionHeader('Pistas & Localización Avanzada', Icons.record_voice_over_rounded, accent),
                const SizedBox(height: 10),

                _buildActionCard(
                  context: context,
                  title: 'Idioma de Audio y Subtítulos Automáticos',
                  subtitle: 'Pistas preferidas, anime, subtítulos forzados y sincronía',
                  icon: Icons.subtitles_rounded,
                  iconColor: const Color(0xFF00FFA3),
                  onTap: () {
                    Navigator.of(context).pop();
                    MediaLanguagePreferencesSheet.show(context);
                  },
                ),
                const SizedBox(height: 8),

                _buildActionCard(
                  context: context,
                  title: 'Idioma de Metadatos & Sinopsis (TMDB)',
                  subtitle: 'Configura descripciones y títulos en tu idioma preferido',
                  icon: Icons.translate_rounded,
                  iconColor: const Color(0xFF00E5FF),
                  onTap: () {
                    Navigator.of(context).pop();
                    MetadataLanguageSelectorSheet.show(context);
                  },
                ),

                const SizedBox(height: 18),

                // 4. Sincronización Completa
                _buildSectionHeader('Sincronización en la Nube', Icons.cloud_sync_rounded, accent),
                const SizedBox(height: 10),

                _buildActionCard(
                  context: context,
                  title: 'Sincronizar Ecosistema Ahora',
                  subtitle: 'Mantén tu progreso, personalización y listas idénticas en todos tus dispositivos',
                  icon: Icons.sync_rounded,
                  iconColor: accent,
                  onTap: () {
                    Navigator.of(context).pop();
                    CloudSyncDialog.show(context);
                  },
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildSectionHeader(String title, IconData icon, Color accent) {
    return Row(
      children: [
        Icon(icon, size: 16, color: accent),
        const SizedBox(width: 6),
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: accent,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ConcentricRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(ConcentricRadii.md),
          border: Border.all(color: AppColors.borderSubtle, width: 1.0),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(ConcentricRadii.sm),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white30, size: 18),
          ],
        ),
      ),
    );
  }
}
