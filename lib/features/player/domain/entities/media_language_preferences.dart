import 'package:flutter/foundation.dart';

import '../../../../core/localization/iso_639_normalizer.dart';

/// Políticas inteligentes para la activación automática de subtítulos.
enum SubtitleActivationPolicy {
  /// Activa subtítulos automáticamente si el idioma del audio difiere del preferido por el usuario.
  whenAudioMismatch('Si el audio es extranjero (Inteligente)'),

  /// Siempre activos (recomendado para entornos ruidosos o accesibilidad auditiva).
  always('Siempre activos (Accesibilidad)'),

  /// Solo subtítulos forzados (para diálogos traducidos en lengua extranjera).
  forcedOnly('Solo forzados / traducciones'),

  /// Desactivados por defecto (control puramente manual).
  manual('Desactivados por defecto');

  final String label;
  const SubtitleActivationPolicy(this.label);
}

/// Preferencias centralizadas de localización, accesibilidad y autoselección de idiomas multimedia.
class MediaLanguagePreferences {
  final List<String> preferredAudioLanguages;
  final List<String> preferredSubtitleLanguages;
  final SubtitleActivationPolicy subtitlePolicy;
  final bool preferHearingImpaired;
  final bool preferForcedSubtitles;

  const MediaLanguagePreferences({
    this.preferredAudioLanguages = const [
      'castellano',
      'es-es',
      'es',
      'spa',
      'esp',
      'spanish',
      'en',
      'eng',
    ],
    this.preferredSubtitleLanguages = const [
      'castellano',
      'es-es',
      'es',
      'spa',
      'esp',
      'spanish',
      'en',
      'eng',
    ],
    this.subtitlePolicy = SubtitleActivationPolicy.whenAudioMismatch,
    this.preferHearingImpaired = false,
    this.preferForcedSubtitles = true,
  });

  /// Crea un conjunto de preferencias optimizado para el idioma primario seleccionado.
  factory MediaLanguagePreferences.forLanguage(String code) {
    final norm = code.toLowerCase().trim();
    if (norm == 'en' || norm.startsWith('en-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['en', 'eng', 'english', 'es', 'spa', 'fr', 'de'],
        preferredSubtitleLanguages: ['en', 'eng', 'english', 'es', 'spa'],
      );
    } else if (norm == 'fr' || norm.startsWith('fr-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['fr', 'fra', 'fre', 'french', 'français', 'en', 'es', 'de'],
        preferredSubtitleLanguages: ['fr', 'fra', 'fre', 'french', 'en', 'es'],
      );
    } else if (norm == 'de' || norm.startsWith('de-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['de', 'deu', 'ger', 'german', 'deutsch', 'en', 'es', 'fr'],
        preferredSubtitleLanguages: ['de', 'deu', 'ger', 'german', 'en', 'es'],
      );
    } else if (norm == 'it' || norm.startsWith('it-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['it', 'ita', 'italian', 'italiano', 'en', 'es', 'fr'],
        preferredSubtitleLanguages: ['it', 'ita', 'italian', 'italiano', 'en', 'es'],
      );
    } else if (norm == 'pt' || norm.startsWith('pt-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['pt', 'por', 'portuguese', 'português', 'pt-br', 'en', 'es'],
        preferredSubtitleLanguages: ['pt', 'por', 'portuguese', 'português', 'en', 'es'],
      );
    } else if (norm == 'ja' || norm.startsWith('ja-')) {
      return const MediaLanguagePreferences(
        preferredAudioLanguages: ['ja', 'jpn', 'japanese', 'japonés', 'en', 'es'],
        preferredSubtitleLanguages: ['es', 'spa', 'en', 'eng', 'ja', 'jpn'],
      );
    } else {
      // Cualquier variante española (incluido es, es-ES, es-MX, es-419, lat) fuerza estrictamente Castellano de España
      return const MediaLanguagePreferences(
        preferredAudioLanguages: [
          'castellano', 'es-es', 'spain', 'españa', 'es', 'spa', 'esp', 'en', 'eng'
        ],
        preferredSubtitleLanguages: [
          'castellano', 'es-es', 'spain', 'españa', 'es', 'spa', 'esp', 'en', 'eng'
        ],
      );
    }
  }

  /// Detecta si una pista contiene marcadores dialectales de Latinoamérica.
  static bool isLatinoTrack(String? language, String? title) {
    final candLang = (language ?? '').toLowerCase().trim();
    final candTitle = (title ?? '').toLowerCase().trim();
    final combined = '$candLang $candTitle';
    return combined.contains('latino') ||
        combined.contains('latam') ||
        combined.contains('es-419') ||
        combined.contains('es-mx') ||
        combined.contains('mexico') ||
        combined.contains('hispano') ||
        combined.contains('argentina') ||
        combined.contains('colombia') ||
        combined.contains('chile') ||
        combined.contains('peru') ||
        combined.contains('venezuela') ||
        combined.contains('latin') ||
        combined.contains('audio latino') ||
        combined.contains('español latino') ||
        (combined.contains('la') && (candLang == 'es-la' || candLang == 'la')) ||
        candLang == 'lat';
  }

  /// Detecta si una pista contiene marcadores explícitos de Castellano de España.
  static bool isExplicitCastellanoSpainTrack(String? language, String? title) {
    final candLang = (language ?? '').toLowerCase().trim();
    final candTitle = (title ?? '').toLowerCase().trim();
    final combined = '$candLang $candTitle';
    if (isLatinoTrack(language, title)) return false;
    return combined.contains('castellano') ||
        combined.contains('es-es') ||
        combined.contains('españa') ||
        combined.contains('spain') ||
        combined.contains('spa-es') ||
        combined.contains('spanish (spain)') ||
        combined.contains('castilian') ||
        candLang == 'es-es' ||
        candLang == 'spa-es';
  }

  /// Determina si un código o título coincide con alguna de las preferencias de idioma.
  /// Rechaza automáticamente dialectos Latinoamericanos cuando se busca Español de España.
  static bool matchesLanguage(
    String? language,
    String? title,
    List<String> targetLanguages,
  ) {
    final candLang = (language ?? '').toLowerCase().trim();
    final isLatino = isLatinoTrack(language, title);
    final isSpain = isExplicitCastellanoSpainTrack(language, title);

    for (final target in targetLanguages) {
      final t = target.toLowerCase().trim();

      final targetWantsSpanish = t == 'castellano' ||
          t == 'es-es' ||
          t == 'spain' ||
          t == 'españa' ||
          t == 'es' ||
          t == 'spa' ||
          t == 'esp' ||
          t == 'spanish';

      if (targetWantsSpanish) {
        if (isLatino) continue;
        if (t == 'castellano' || t == 'es-es' || t == 'spain' || t == 'españa') {
          if (isSpain ||
              candLang == 'es' ||
              candLang == 'es-es' ||
              candLang == 'esp' ||
              candLang == 'spa') {
            return true;
          }
          continue;
        }
      }

      if (Iso639LanguageNormalizer.matches(language, title, target)) {
        if (targetWantsSpanish && isLatino) continue;
        return true;
      }
    }
    return false;
  }

  bool matchesPreferredAudio(String? language, String? title) =>
      matchesLanguage(language, title, preferredAudioLanguages);

  bool matchesPreferredSubtitle(String? language, String? title) =>
      matchesLanguage(language, title, preferredSubtitleLanguages);

  String get preferredAudioLanguage {
    if (preferredAudioLanguages.isEmpty) return 'es';
    final first = preferredAudioLanguages.first.toLowerCase();
    if (first.startsWith('es') ||
        first.startsWith('spa') ||
        first.startsWith('esp') ||
        first.startsWith('castellano') ||
        first.startsWith('lat') ||
        first == 'mexico' ||
        first == 'hispano') {
      return 'es';
    }
    if (first.startsWith('en')) return 'en';
    if (first.startsWith('fr')) return 'fr';
    if (first.startsWith('de')) return 'de';
    if (first.startsWith('it')) return 'it';
    if (first.startsWith('pt')) return 'pt';
    if (first.startsWith('ja')) return 'ja';
    return first;
  }

  Map<String, dynamic> toJson() {
    return {
      'preferredAudioLanguages': preferredAudioLanguages,
      'preferredSubtitleLanguages': preferredSubtitleLanguages,
      'subtitlePolicy': subtitlePolicy.name,
      'preferHearingImpaired': preferHearingImpaired,
      'preferForcedSubtitles': preferForcedSubtitles,
    };
  }

  factory MediaLanguagePreferences.fromJson(Map<String, dynamic> json) {
    SubtitleActivationPolicy policy = SubtitleActivationPolicy.whenAudioMismatch;
    final policyName = json['subtitlePolicy']?.toString();
    if (policyName != null) {
      for (final p in SubtitleActivationPolicy.values) {
        if (p.name == policyName) {
          policy = p;
          break;
        }
      }
    }

    return MediaLanguagePreferences(
      preferredAudioLanguages: (json['preferredAudioLanguages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['es', 'spa'],
      preferredSubtitleLanguages:
          (json['preferredSubtitleLanguages'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const ['es', 'spa'],
      subtitlePolicy: policy,
      preferHearingImpaired: json['preferHearingImpaired'] as bool? ?? false,
      preferForcedSubtitles: json['preferForcedSubtitles'] as bool? ?? true,
    );
  }

  MediaLanguagePreferences copyWith({
    List<String>? preferredAudioLanguages,
    List<String>? preferredSubtitleLanguages,
    SubtitleActivationPolicy? subtitlePolicy,
    bool? preferHearingImpaired,
    bool? preferForcedSubtitles,
  }) {
    return MediaLanguagePreferences(
      preferredAudioLanguages:
          preferredAudioLanguages ?? this.preferredAudioLanguages,
      preferredSubtitleLanguages:
          preferredSubtitleLanguages ?? this.preferredSubtitleLanguages,
      subtitlePolicy: subtitlePolicy ?? this.subtitlePolicy,
      preferHearingImpaired:
          preferHearingImpaired ?? this.preferHearingImpaired,
      preferForcedSubtitles:
          preferForcedSubtitles ?? this.preferForcedSubtitles,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaLanguagePreferences &&
          runtimeType == other.runtimeType &&
          subtitlePolicy == other.subtitlePolicy &&
          preferHearingImpaired == other.preferHearingImpaired &&
          preferForcedSubtitles == other.preferForcedSubtitles &&
          listEquals(preferredAudioLanguages, other.preferredAudioLanguages) &&
          listEquals(preferredSubtitleLanguages, other.preferredSubtitleLanguages);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(preferredAudioLanguages),
        Object.hashAll(preferredSubtitleLanguages),
        subtitlePolicy,
        preferHearingImpaired,
        preferForcedSubtitles,
      );
}
