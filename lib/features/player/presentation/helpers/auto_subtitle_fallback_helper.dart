import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart' as mk;

import '../../../extensions/domain/entities/subtitle_track.dart' as ext;
import '../../../extensions/presentation/providers/extension_providers.dart';
import '../../../player/domain/entities/media_language_preferences.dart';
import '../../../player/presentation/providers/video_player_notifier.dart';

/// Asistente automático de subtítulos en Castellano de España para [VideoPlayerScreen].
/// Se activa si el audio en reproducción no está en Castellano y no existe ya una pista
/// integrada en español, descargando e inyectando al vuelo la mejor coincidencia de OpenSubtitles v3.
class AutoSubtitleFallbackHelper {
  const AutoSubtitleFallbackHelper._();

  static Future<void> ensureCastellanoSubtitleIfNeeded({
    required WidgetRef ref,
    required VideoPlayerNotifier notifier,
    required mk.AudioTrack activeAudio,
    required List<mk.SubtitleTrack> embeddedSubtitles,
    required MediaLanguagePreferences preferences,
    required String title,
    String? imdbId,
    int? season,
    int? episode,
    BuildContext? snackContext,
  }) async {
    if (preferences.subtitlePolicy == SubtitleActivationPolicy.manual) return;

    final isSpanishAudio = MediaLanguagePreferences.matchesLanguage(
      activeAudio.language,
      activeAudio.title,
      const ['castellano', 'es-es', 'es', 'spa', 'esp'],
    );
    if (isSpanishAudio) return;

    final hasEmbeddedEs = embeddedSubtitles.any(
      (s) =>
          s.id != 'no' &&
          MediaLanguagePreferences.matchesLanguage(
            s.language,
            s.title,
            const ['castellano', 'es-es', 'es', 'spa', 'esp'],
          ),
    );
    if (hasEmbeddedEs) return;

    final cleanImdb = (imdbId ?? '').trim();
    if (!cleanImdb.startsWith('tt')) return;

    final queryType = season != null ? 'series' : 'movie';
    final queryId = season != null ? '$cleanImdb:$season:${episode ?? 1}' : cleanImdb;

    try {
      final tracks = await ref.read(
        addonSubtitlesProvider(
          SubtitleQueryParams(type: queryType, id: queryId, lang: 'es'),
        ).future,
      );
      if (tracks.isEmpty) return;

      final ext.SubtitleTrack? bestCastellano = tracks.where((t) {
            final l = t.label.toLowerCase();
            return (l.contains('castellano') || l.contains('españa')) &&
                !l.contains('latam') &&
                !l.contains('latino');
          }).firstOrNull ??
          tracks.where((t) {
            final l = t.label.toLowerCase();
            return (t.langCode.startsWith('es') || t.langCode == 'spa') &&
                !l.contains('latam') &&
                !l.contains('latino');
          }).firstOrNull;

      if (bestCastellano == null) return;

      await notifier.setSubtitleTrack(
        mk.SubtitleTrack.uri(
          bestCastellano.url,
          title: bestCastellano.label,
          language: bestCastellano.langCode,
        ),
        isUserAction: false,
      );

      if (snackContext != null && snackContext.mounted) {
        ScaffoldMessenger.of(snackContext).showSnackBar(
          SnackBar(
            content: Text('Subtítulos automáticos cargados: ${bestCastellano.label}'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      // No interrumpir reproducción si OpenSubtitles no responde
    }
  }
}
