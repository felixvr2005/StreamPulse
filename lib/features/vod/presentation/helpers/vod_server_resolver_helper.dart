import '../../../../core/localization/iso_639_normalizer.dart';
import '../../data/services/ad_shield_engine.dart';
import '../../domain/entities/vod_remote_config.dart';

/// Helper para resolución de servidores VOD, filtrado de anuncios y normalización de idiomas.
/// Garantiza estricto Castellano de España (`es`) como idioma español único (cero Latino),
/// URLs debidamente codificadas (ej. `?lang=espa%C3%B1ol`) y flota rápida verificada.
class VodServerResolverHelper {
  const VodServerResolverHelper._();

  static const List<String> adHostKeywords = [
    'adsterra', 'clickadu', 'popcash', 'popunder', 'monetag', 'propeller',
    'syndication', 'exoclick', 'trafficjunky', 'hilltop', 'richpush',
    'bet365', '1xbet', 'histats', 'doubleclick', 'outbrain', 'taboola',
    'mgid', 'adnxs', 'onclickmega', 'ad-maven', 'inpagepush', 'cleaner',
    'turbovpn', 'fast-vpn', 'virus-alert',
    'lizalive', 'liza-live', 'bongacams', 'livejasmin', 'chaturbate',
    'stripchat', 'camsoda', 'cam4', 'faphouse',
  ];

  static bool isKnownAd(String url) {
    final uri = Uri.tryParse(url);
    final host = uri?.host.toLowerCase() ?? '';
    if (host.isEmpty) return false;
    return adHostKeywords.any((k) => host.contains(k));
  }

  static bool isRealHlsStream(String url, AdShieldEngine adShield) {
    final lower = url.toLowerCase();
    if (!lower.contains('.m3u8')) return false;
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      return false;
    }
    if (isKnownAd(url) || adShield.isBlockedDomain(url)) return false;
    return true;
  }

  /// Normaliza cualquier variante de español al estándar de España (`es`).
  static String normalizeAppLanguage(String code) {
    return Iso639LanguageNormalizer.canonicalize(code);
  }

  static String getLanguageFlag(String activeLanguage) {
    final norm = normalizeAppLanguage(activeLanguage);
    switch (norm) {
      case 'en':
        return '🇬🇧';
      case 'fr':
        return '🇫🇷';
      case 'de':
        return '🇩🇪';
      case 'it':
        return '🇮🇹';
      case 'pt':
        return '🇵🇹';
      case 'ja':
        return '🇯🇵';
      case 'es':
      default:
        return '🇪🇸';
    }
  }

  static String getLanguageName(String activeLanguage) {
    final norm = normalizeAppLanguage(activeLanguage);
    switch (norm) {
      case 'en':
        return 'English (V.O.)';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'it':
        return 'Italiano';
      case 'pt':
        return 'Português';
      case 'ja':
        return '日本語';
      case 'es':
      default:
        return 'Español (España • Castellano)';
    }
  }

  static String getVidLinkSubParam(String activeLanguage) {
    final norm = normalizeAppLanguage(activeLanguage);
    switch (norm) {
      case 'en':
        return 'English';
      case 'fr':
        return 'French';
      case 'de':
        return 'German';
      case 'it':
        return 'Italian';
      case 'pt':
        return 'Portuguese';
      case 'ja':
        return 'Japanese';
      case 'es':
      default:
        return 'Spanish';
    }
  }

  /// Script inteligente que selecciona automáticamente Castellano (España) en WebKit,
  /// JWPlayer, Hls.js y reproductores iframe, rechazando pistas etiquetadas como Latino.
  static String generateAudioTrackSelectorScript(String activeLanguage) {
    final norm = normalizeAppLanguage(activeLanguage);
    return '''
(function() {
  var targetLang = '$norm'.toLowerCase();
  var langTokens = [];
  var excludedTokens = [];
  if (targetLang === 'es') {
    langTokens = ['castellano', 'es-es', 'esp', 'españa', 'spain', 'spanish (spain)', 'español', 'spanish'];
    excludedTokens = ['latino', 'lat', 'es-419', 'latam', 'mexico', 'hispano'];
  } else if (targetLang.indexOf('en') === 0) {
    langTokens = ['en', 'eng', 'english', 'original', 'inglés', 'ingles', 'vo'];
  } else if (targetLang.indexOf('fr') === 0) {
    langTokens = ['fr', 'fra', 'fre', 'french', 'français', 'francais', 'vf'];
  } else if (targetLang.indexOf('de') === 0) {
    langTokens = ['de', 'deu', 'ger', 'german', 'deutsch', 'alemán'];
  } else if (targetLang.indexOf('it') === 0) {
    langTokens = ['it', 'ita', 'italian', 'italiano'];
  } else if (targetLang.indexOf('pt') === 0) {
    langTokens = ['pt', 'por', 'portuguese', 'português', 'portugues'];
  } else if (targetLang.indexOf('ja') === 0) {
    langTokens = ['ja', 'jpn', 'japanese', 'japonés', 'japones', 'anime'];
  } else {
    langTokens = [targetLang];
  }

  function isExcluded(str) {
    if (!str) return false;
    var s = String(str).toLowerCase();
    for (var x = 0; x < excludedTokens.length; x++) {
      var tok = excludedTokens[x];
      if (s === tok || s.indexOf(' ' + tok) !== -1 || s.indexOf(tok + ' ') !== -1 || s.indexOf('(' + tok) !== -1 || s.indexOf('[' + tok) !== -1) {
        return true;
      }
    }
    return false;
  }

  function matches(str) {
    if (!str) return false;
    var s = String(str).toLowerCase().trim();
    if (isExcluded(s)) return false;
    var words = s.split(/[^a-z0-9\\-ñ]+/);
    for (var i = 0; i < langTokens.length; i++) {
      var tok = langTokens[i];
      if (s === tok) return true;
      for (var w = 0; w < words.length; w++) {
        if (words[w] === tok) return true;
      }
    }
    return false;
  }

  function applyAudioSelection() {
    try {
      document.querySelectorAll('video').forEach(function(v) {
        if (v.audioTracks && v.audioTracks.length > 1) {
          var bestIdx = -1;
          for (var i = 0; i < v.audioTracks.length; i++) {
            var trk = v.audioTracks[i];
            if (matches(trk.language) || matches(trk.label) || matches(trk.id)) {
              bestIdx = i;
              break;
            }
          }
          if (bestIdx !== -1) {
            for (var j = 0; j < v.audioTracks.length; j++) {
              v.audioTracks[j].enabled = (j === bestIdx);
            }
          }
        }
      });
    } catch(e) {}

    try {
      if (window.jwplayer && typeof window.jwplayer === 'function') {
        var jw = window.jwplayer();
        if (jw && jw.getAudioTracks) {
          var tracks = jw.getAudioTracks() || [];
          for (var i = 0; i < tracks.length; i++) {
            if (matches(tracks[i].language) || matches(tracks[i].name)) {
              if (jw.getCurrentAudioTrack() !== i) {
                jw.setCurrentAudioTrack(i);
              }
              break;
            }
          }
        }
      }
    } catch(e) {}

    try {
      if (window.hls && window.hls.audioTracks && window.hls.audioTracks.length > 1) {
        for (var i = 0; i < window.hls.audioTracks.length; i++) {
          var tr = window.hls.audioTracks[i];
          if (matches(tr.lang) || matches(tr.name)) {
            if (window.hls.audioTrack !== i) {
              window.hls.audioTrack = i;
            }
            break;
          }
        }
      }
    } catch(e) {}

    try {
      if (targetLang === 'es') {
        document.querySelectorAll('.drop-item[data-lang="latino"]').forEach(function(el) {
          el.style.display = 'none';
        });
        var dropItem = document.querySelector('.drop-item[data-lang="español"]');
        if (dropItem && !dropItem.classList.contains('act')) {
          dropItem.click();
        }
      }
      document.querySelectorAll('._ver_btn, ._source_btn, [data-lang], .audio-track-item, .dropdown-item, .dropdown-option').forEach(function(el) {
        var t = (el.getAttribute('data-lang') || el.textContent || '').toLowerCase();
        if (isExcluded(t)) return;
        if (matches(t) && !el.classList.contains('active') && !el.classList.contains('act')) {
          el.click();
        }
      });
    } catch(e) {}
  }

  applyAudioSelection();
  if (window._spTrackInterval) clearInterval(window._spTrackInterval);
  window._spTrackInterval = setInterval(applyAudioSelection, 2000);
})();
''';
  }

  /// Servidores multi-idioma de alta velocidad verificados con respuesta HTTP 200 en España.
  static List<Map<String, String>> buildBaseServers({
    required String imdbId,
    required String activeLanguage,
    int? seasonNumber,
    int? episodeNumber,
  }) {
    final isTv = seasonNumber != null && episodeNumber != null;
    final s = seasonNumber;
    final e = episodeNumber;
    final dsLang = normalizeAppLanguage(activeLanguage);

    if (isTv) {
      return [
        {
          'name': 'Servidor AutoEmbed Fast • HD Sin Espera',
          'shortName': 'AutoEmbed Fast',
          'url': 'https://player.autoembed.me/embed/tv/$imdbId/$s/$e/',
          'desc': 'Servidor ultra rápido (140ms) para series con streaming directo HD',
        },
        {
          'name': 'Servidor VidSrc Cinema • Full HD',
          'shortName': 'VidSrc',
          'url': 'https://vidsrc.to/embed/tv/$imdbId/$s/$e?ds_lang=$dsLang',
          'desc': 'Reproductor rápido para series con pista y subtítulos sincronizados',
        },
        {
          'name': 'Servidor VidPrime Cinema • CDN Global',
          'shortName': 'VidPrime',
          'url': 'https://vidprime.top/tv/$imdbId/$s/$e',
          'desc': 'Servidor CDN de alta disponibilidad para series en HD',
        },
        {
          'name': 'Servidor VidSrc Su • Espejo Rápido',
          'shortName': 'VidSrc Su',
          'url': 'https://vidsrc.su/embed/tv/$imdbId/$s/$e',
          'desc': 'Espejo alternativo HD sin colas de espera',
        },
        {
          'name': 'Servidor MoviesAPI • Multi Fuente',
          'shortName': 'MoviesAPI',
          'url': 'https://moviesapi.to/tv/$imdbId-$s-$e',
          'desc': 'Motor de streaming estable para series',
        },
        {
          'name': 'Servidor 2Embed • Respaldo Global',
          'shortName': '2Embed',
          'url': 'https://2embed.org/embed/tv?imdb=$imdbId&season=$s&episode=$e',
          'desc': 'Espejo de respaldo rápido en alta definición',
        },
        {
          'name': 'Servidor VidFast Pro • Ultra HD',
          'shortName': 'VidFast',
          'url': 'https://vidfast.pro/tv/$imdbId/$s/$e',
          'desc': 'CDN cinematográfico de alta velocidad',
        },
      ];
    }

    return [
      {
        'name': 'Servidor AutoEmbed Fast • HD Sin Espera',
        'shortName': 'AutoEmbed Fast',
        'url': 'https://player.autoembed.me/embed/movie/$imdbId',
        'desc': 'Servidor ultra rápido (140ms) con carga directa sin anuncios',
      },
      {
        'name': 'Servidor VidSrc Cinema • Full HD',
        'shortName': 'VidSrc',
        'url': 'https://vidsrc.to/embed/movie/$imdbId?ds_lang=$dsLang',
        'desc': 'Reproductor cinematográfico rápido con subtítulos en español',
      },
      {
        'name': 'Servidor VidPrime Cinema • CDN Global',
        'shortName': 'VidPrime',
        'url': 'https://vidprime.top/movie/$imdbId',
        'desc': 'Servidor CDN optimizado para películas en 1080p/4K',
      },
      {
        'name': 'Servidor VidSrc Su • Espejo Rápido',
        'shortName': 'VidSrc Su',
        'url': 'https://vidsrc.su/embed/movie/$imdbId',
        'desc': 'Espejo alternativo HD sin bloqueos ISP',
      },
      {
        'name': 'Servidor MoviesAPI • Multi Fuente',
        'shortName': 'MoviesAPI',
        'url': 'https://moviesapi.to/movie/$imdbId',
        'desc': 'Motor de streaming estable para cine',
      },
      {
        'name': 'Servidor 2Embed • Respaldo Global',
        'shortName': '2Embed',
        'url': 'https://2embed.org/embed/movie?imdb=$imdbId',
        'desc': 'Espejo de respaldo rápido en alta definición',
      },
      {
        'name': 'Servidor VidFast Pro • Ultra HD',
        'shortName': 'VidFast',
        'url': 'https://vidfast.pro/movie/$imdbId',
        'desc': 'CDN cinematográfico 4K de alta estabilidad',
      },
    ];
  }

  static List<Map<String, String>> resolveServers({
    required String imdbId,
    required String activeLanguage,
    int? seasonNumber,
    int? episodeNumber,
    VodRemoteConfig? remoteConfig,
  }) {
    final canon = Iso639LanguageNormalizer.canonicalize(activeLanguage);
    final isTv = seasonNumber != null && episodeNumber != null;
    final s = seasonNumber;
    final e = episodeNumber;
    final subParam = getVidLinkSubParam(activeLanguage);

    final base = buildBaseServers(
      imdbId: imdbId,
      activeLanguage: activeLanguage,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
    );

    final resolvedList = <Map<String, String>>[];

    // Cuando el idioma es Español (España), anteponemos los servidores nativos de Castellano
    if (canon == 'es') {
      final encodedCastellano = Uri.encodeQueryComponent('español');
      final unlimUrl = isTv
          ? 'https://unlimplay.com/f/embed/tv/$imdbId/$s/$e?lang=$encodedCastellano'
          : 'https://unlimplay.com/f/embed/movie/$imdbId?lang=$encodedCastellano';

      final epPadded = (e ?? 1).toString().padLeft(2, '0');
      final embed69Url = isTv
          ? 'https://embed69.org/f/$imdbId-${s}x$epPadded'
          : 'https://embed69.org/f/$imdbId';

      resolvedList.add({
        'name': 'UnlimPlay • Castellano España HD',
        'shortName': 'UnlimPlay',
        'url': unlimUrl,
        'desc': 'Servidor español dedicado en Castellano (España) sin anuncios',
      });
      resolvedList.add({
        'name': 'Embed69 ESP • Castellano Multi-CDN',
        'shortName': 'Embed69 ESP',
        'url': embed69Url,
        'desc': 'Múltiples espejos en Castellano de España (Vidhide, Voe, Streamwish)',
      });
      resolvedList.addAll(base);
    } else {
      resolvedList.addAll(base);
    }

    if (remoteConfig != null && remoteConfig.version > 1 && remoteConfig.servers.isNotEmpty) {
      final activeServers = remoteConfig.servers.where((srv) => srv.enabled).toList()
        ..sort((a, b) => b.priority.compareTo(a.priority));

      final remoteList = <Map<String, String>>[];
      for (final srv in activeServers) {
        final template = isTv ? srv.tvUrlTemplate : srv.movieUrlTemplate;
        if (template.isEmpty) continue;
        final rawUrl = isTv
            ? template
                .replaceAll('{imdb}', imdbId)
                .replaceAll('{season}', s.toString())
                .replaceAll('{episode}', e.toString())
                .replaceAll('{subParam}', subParam)
                .replaceAll('{sub}', subParam)
            : template
                .replaceAll('{imdb}', imdbId)
                .replaceAll('{subParam}', subParam)
                .replaceAll('{sub}', subParam);
        final uri = Uri.tryParse(rawUrl);
        if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) continue;
        remoteList.add({
          'name': '${srv.name} (${srv.shortName})',
          'shortName': srv.shortName,
          'url': rawUrl,
          'desc': 'Servidor de alta disponibilidad (${srv.shortName})',
        });
      }
      if (remoteList.isNotEmpty) {
        final merged = [...resolvedList.take(2), ...remoteList];
        return _formatSequentialServers(merged);
      }
    }

    return _formatSequentialServers(resolvedList.isNotEmpty ? resolvedList : base);
  }

  static List<Map<String, String>> _formatSequentialServers(List<Map<String, String>> input) {
    return List.unmodifiable(input.asMap().entries.map((entry) {
      final i = entry.key;
      final srv = entry.value;
      final currentName = srv['name'] ?? '';
      final cleanedName = currentName.replaceFirst(RegExp(r'^Servidor \d+\s*'), '');
      return {
        ...srv,
        'name': 'Servidor ${i + 1} ($cleanedName)',
      };
    }));
  }
}
