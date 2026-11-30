import 'dart:convert';

/// Helper para aislar el reproductor de video en WebViews y entornos embebidos,
/// eliminando completamente la interfaz del sitio web proveedor (cabeceras, menús,
/// barras laterales, pies de página, sinopsis y anuncios) para que la experiencia
/// sea 100% nativa e integrada en StreamPulse ("la misma app siempre").
class VodPlayerIsolationHelper {
  const VodPlayerIsolationHelper._();

  /// Reglas CSS quirúrgicas de aislamiento visual de video
  static String generatePlayerIsolationCss() {
    return '''
      /* Reset del viewport al color negro */
      html, body {
        margin: 0 !important;
        padding: 0 !important;
        width: 100vw !important;
        height: 100vh !important;
        max-width: 100vw !important;
        max-height: 100vh !important;
        overflow: hidden !important;
        background: #000000 !important;
        background-color: #000000 !important;
      }

      /* Ocultar elementos de navegación externos, publicidad, banners en esquinas y cuentas atrás */
      header, nav, footer, aside,
      .site-header, .site-footer, .navbar, .breadcrumb,
      .movie-info, .film-info, .detail-info, .synopsis,
      .comments, .social, .servers-list, .server-select,
      .related, .recommendations, .top-bar, .bottom-bar,
      .corner-ad, .floating-ad, [class*="corner"], [class*="floating"],
      [id*="corner"], [id*="floating"], .float-ad, [class*="sticky-banner"],
      [class*="pop-up"], [class*="popup"], [id*="popup"], .floating-banner,
      [class*="preroll"], [id*="preroll"], .wait-timer, #wait-timer,
      .countdown-timer, [class*="countdown"], [id*="countdown"],
      .ad-overlay, [class*="ad-overlay"], [class*="ad-container"], [id*="ad-container"],
      div[class*="vast"], div[id*="vast"], .vpaid-container, #vpaid-container,
      #ad-counter, .ad-counter,
      [class^="ad-"], [class*=" ad-"], [id^="ad-"], [id*=" ad-"],
      [class*="banner"]:not([class*="jw-"]):not([class*="vjs-"]):not([class*="plyr"]) {
        display: none !important;
        visibility: hidden !important;
        height: 0 !important;
        opacity: 0 !important;
        pointer-events: none !important;
      }

      /* Contenedor principal de reproductor a pantalla completa */
      #player, .player, #player-container, .player-container,
      #video-player, .video-player, .jwplayer, .video-js {
        position: fixed !important;
        top: 0 !important;
        left: 0 !important;
        width: 100vw !important;
        height: 100vh !important;
        max-width: 100vw !important;
        max-height: 100vh !important;
        z-index: 2147483640 !important;
        background: #000000 !important;
        border: none !important;
        margin: 0 !important;
        padding: 0 !important;
      }
    ''';
  }

  /// Script JavaScript de ejecución para aislar el contenedor de video,
  /// forzar playsinline e impedir unpause en segundo plano si la reproducción nativa está activa.
  static String generatePlayerIsolationJs() {
    final encodedCss = jsonEncode(generatePlayerIsolationCss());
    return '''
      (function() {
        try {
          if (window.__spIsolationInitialized) return;
          window.__spIsolationInitialized = true;
          window.__spIsolationPaused = false;

          var existingStyle = document.getElementById('streampulse-player-isolation');
          if (!existingStyle) {
            var style = document.createElement('style');
            style.id = 'streampulse-player-isolation';
            style.textContent = $encodedCss;
            (document.head || document.documentElement).appendChild(style);
          }

          var hasTriggeredBigPlay = false;

          function enforceIsolation() {
            if (window.__spIsolationPaused) {
              var allV = document.querySelectorAll('video');
              allV.forEach(function(v) { if (!v.paused) v.pause(); });
              return;
            }

            var target = document.querySelector('#player, .player, #player-container, .jwplayer, .video-js') ||
                         document.querySelector('iframe') ||
                         document.querySelector('video');
            if (target && target.tagName !== 'VIDEO') {
              target.style.setProperty('position', 'fixed', 'important');
              target.style.setProperty('top', '0px', 'important');
              target.style.setProperty('left', '0px', 'important');
              target.style.setProperty('width', '100vw', 'important');
              target.style.setProperty('height', '100vh', 'important');
              target.style.setProperty('z-index', '2147483640', 'important');
              target.style.setProperty('background', '#000000', 'important');
            }

            var videos = document.querySelectorAll('video');
            videos.forEach(function(v) {
              v.setAttribute('playsinline', '');
              v.setAttribute('webkit-playsinline', '');
              if (v.duration && v.duration < 45 && (v.className.indexOf('ad') !== -1 || v.id.indexOf('ad') !== -1)) {
                v.muted = true;
                try { v.currentTime = v.duration || 9999; } catch(e){}
              }
            });

            var skipButtons = document.querySelectorAll('.btn-skip, #btn-skip, .skip-button, .videoAdUiSkipButton, .jw-skip, [id*="skip" i], [class*="skip-ad"]');
            skipButtons.forEach(function(b) {
              try { b.click(); } catch(e) {}
            });

            if (!hasTriggeredBigPlay) {
              var bigPlay = document.querySelector('.jw-bigplay, #bigPlay, .play-button, .vjs-big-play-button');
              if (bigPlay) {
                hasTriggeredBigPlay = true;
                try { bigPlay.click(); } catch(e) {}
              }
            }
          }

          enforceIsolation();
          var obs = new MutationObserver(enforceIsolation);
          obs.observe(document.documentElement, { childList: true, subtree: true });
          setInterval(enforceIsolation, 2500);
        } catch(e) {}
      })();
    ''';
  }

  /// Script para pausar inmediatamente la reproducción WebView cuando se abre el reproductor nativo
  static String generatePauseWebViewJs() {
    return '''
      (function() {
        try {
          window.__spIsolationPaused = true;
          document.querySelectorAll('video').forEach(function(v) { v.pause(); });
          document.querySelectorAll('audio').forEach(function(a) { a.pause(); });
        } catch(e) {}
      })();
    ''';
  }

  /// Script para reanudar el aislamiento WebView al regresar del reproductor nativo
  static String generateResumeWebViewJs() {
    return '''
      (function() {
        try {
          window.__spIsolationPaused = false;
        } catch(e) {}
      })();
    ''';
  }
}
