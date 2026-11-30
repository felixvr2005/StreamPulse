/// Helper for clean iframe containment (e.g. Embed69 which clears window.top),
/// automatic ESP (Castellano) forcing, and black-screen/freeze JS telemetry.
class VodPlayerFrameHelper {
  const VodPlayerFrameHelper._();

  static bool requiresIframeShell(String url) {
    final lower = url.toLowerCase();
    return lower.contains('embed69.org');
  }

  /// Wraps [targetUrl] inside a responsive black full-screen HTML shell so hosts that check
  /// `window.self === window.top` render cleanly inside WKWebView without self-erasing.
  static String buildIframeShellHtml(String targetUrl) {
    final escaped = targetUrl.replaceAll('"', '&quot;');
    return '''
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
  iframe { width: 100%; height: 100%; border: 0; background: #000; display: block; }
</style>
</head>
<body>
  <iframe
    id="sp-embed-frame"
    src="$escaped"
    allow="autoplay; fullscreen; picture-in-picture; encrypted-media"
    allowfullscreen
    webkitallowfullscreen
    referrerpolicy="no-referrer-when-downgrade"
  ></iframe>
  <script>
    (function(){
      var f = document.getElementById('sp-embed-frame');
      f.addEventListener('load', function() {
        try {
          if (window.FlutterVideoReady) {
            window.FlutterVideoReady.postMessage('iframe_shell_loaded');
          }
        } catch(_) {}
      });
    })();
  </script>
</body>
</html>
''';
  }

  /// Forces strict Castellano (Spain) selection on Embed69, UnlimPlay, and standard HTML5/HLS players
  /// and notifies Flutter if only Latino audio is offered so AI can failover to Castellano mirrors.
  static String generateStrictCastellanoEnforcerJs(String normalizedLang) {
    return '''
(function() {
  var target = '$normalizedLang'.toLowerCase();
  function enforceOnDoc(doc) {
    if (!doc) return;
    try {
      // Override webdriver hint so anti-bot guards do not blank out valid embed frames
      try {
        Object.defineProperty(navigator, 'webdriver', { get: function() { return undefined; } });
      } catch(_) {}

      // 1. Embed69: auto-open UI and force ESP (Castellano), never LAT
      if (target === 'es') {
        var fakePlay = doc.querySelector('.play-button-overlay');
        if (fakePlay && fakePlay.offsetParent !== null) {
          try { fakePlay.click(); } catch(_) {}
        }
        var langOpts = doc.querySelectorAll('#langDropdown .dropdown-option, [data-lang], .drop-item');
        var foundEsp = false;
        var foundLatOnly = false;
        langOpts.forEach(function(opt) {
          var txt = (opt.textContent || opt.getAttribute('data-lang') || '').toLowerCase();
          var alt = (opt.querySelector('img') ? (opt.querySelector('img').getAttribute('alt') || '') : '').toLowerCase();
          var full = (txt + ' ' + alt).trim();
          if (full.indexOf('latino') !== -1 || full === 'lat') {
            opt.style.display = 'none';
            foundLatOnly = true;
          }
          if (full.indexOf('castellano') !== -1 || full.indexOf('español') !== -1 || full === 'esp' || full.indexOf('es-es') !== -1) {
            foundEsp = true;
            if (!opt.classList.contains('active') && !opt.classList.contains('act')) {
              try { opt.click(); } catch(_) {}
            }
          }
        });
        var curBtnTxt = (doc.getElementById('langBtnText') ? doc.getElementById('langBtnText').textContent : '').toLowerCase();
        if (curBtnTxt === 'lat' && foundEsp === false && foundLatOnly) {
          if (window.FlutterLatinoDetected) {
            window.FlutterLatinoDetected.postMessage('embed69_latino_only');
          }
        }
      }

      // 2. UnlimPlay: unhide play trigger and dismiss ad notices automatically
      var noticeBtn = doc.getElementById('notice-accept-btn');
      if (noticeBtn) { try { noticeBtn.click(); } catch(_) {} }
      var pbtn = doc.getElementById('pbtn');
      if (pbtn && !pbtn.classList.contains('pending') && pbtn.getAttribute('aria-disabled') !== 'true') {
        try { pbtn.click(); } catch(_) {}
      }
      var ovPlay = doc.getElementById('overlay-play');
      if (ovPlay && ovPlay.offsetParent !== null) {
        try { ovPlay.click(); } catch(_) {}
      }
    } catch(_) {}
  }

  enforceOnDoc(document);
  document.querySelectorAll('iframe').forEach(function(ifr) {
    try {
      enforceOnDoc(ifr.contentDocument || (ifr.contentWindow && ifr.contentWindow.document));
    } catch(_) {}
  });
})();
''';
  }

  /// Watches real <video> elements inside current document and same-origin iframes for
  /// black-frame / stalled playback so AI can switch immediately instead of leaving black screen.
  static String generateBlackScreenMonitorJs() {
    return '''
(function() {
  if (window.__spBlackMonitorActive) return;
  window.__spBlackMonitorActive = true;
  var zeroFramesTicks = 0;
  var lastTime = -1;
  var stuckTicks = 0;

  function inspectDoc(doc) {
    if (!doc) return false;
    var videos = doc.querySelectorAll('video');
    for (var i = 0; i < videos.length; i++) {
      var v = videos[i];
      if (v.id === 'vast-video') continue;
      if (v.videoWidth > 0 && v.videoHeight > 0 && v.readyState >= 2) {
        if (!v.paused && v.currentTime > lastTime + 0.01) {
          lastTime = v.currentTime;
          stuckTicks = 0;
          zeroFramesTicks = 0;
          if (window.FlutterVideoReady) {
            window.FlutterVideoReady.postMessage('playing_verified');
          }
          return true;
        } else if (!v.paused) {
          stuckTicks++;
        }
      } else {
        zeroFramesTicks++;
      }
    }
    return false;
  }

  setInterval(function() {
    try {
      var playing = inspectDoc(document);
      if (!playing) {
        document.querySelectorAll('iframe').forEach(function(ifr) {
          try {
            var d = ifr.contentDocument || (ifr.contentWindow && ifr.contentWindow.document);
            if (d && inspectDoc(d)) playing = true;
          } catch(_) {}
        });
      }
      if (!playing && (stuckTicks >= 6 || zeroFramesTicks >= 10)) {
        stuckTicks = 0;
        zeroFramesTicks = 0;
        if (window.FlutterBlackScreenDetected) {
          window.FlutterBlackScreenDetected.postMessage('stalled_or_blank_video');
        }
      }
    } catch(_) {}
  }, 1000);
})();
''';
  }
}
