import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/services/trailer_resolver_service.dart';

class TrailerDialog extends StatefulWidget {
  final String title;
  final String? youtubeKey;
  final String? imdbId;
  final String? mediaId;
  final bool isSeries;

  const TrailerDialog({
    super.key,
    required this.title,
    this.youtubeKey,
    this.imdbId,
    this.mediaId,
    this.isSeries = false,
  });

  static void show(
    BuildContext context, {
    required String title,
    String? youtubeKey,
    String? imdbId,
    String? mediaId,
    bool isSeries = false,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => TrailerDialog(
        title: title,
        youtubeKey: youtubeKey,
        imdbId: imdbId,
        mediaId: mediaId,
        isSeries: isSeries,
      ),
    );
  }

  @override
  State<TrailerDialog> createState() => _TrailerDialogState();
}

class _TrailerDialogState extends State<TrailerDialog> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _isResolving = true;
  bool _hasError = false;
  String? _resolvedKey;
  List<String> _candidates = [];
  int _currentCandidateIndex = 0;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      late final PlatformWebViewControllerCreationParams params;
      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        params = WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true,
          mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
        );
      } else {
        params = const PlatformWebViewControllerCreationParams();
      }

      _controller = WebViewController.fromPlatformCreationParams(params)
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setUserAgent(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Mobile/15E148 Safari/604.1',
        )
        ..addJavaScriptChannel(
          'FlutterTrailerChannel',
          onMessageReceived: (JavaScriptMessage message) {
            final msg = message.message;
            if (msg.startsWith('ERROR_')) {
              _tryNextCandidate();
            } else if (msg == 'READY') {
              if (mounted) setState(() => _isLoading = false);
            }
          },
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
            onWebResourceError: (error) {
              // Si el marco principal da error, intentar el siguiente candidato
              if (error.isForMainFrame ?? false) {
                _tryNextCandidate();
              }
            },
          ),
        );
    }

    _resolveAndLoadTrailer();
  }

  void _tryNextCandidate() {
    if (!mounted) return;
    if (_currentCandidateIndex + 1 < _candidates.length) {
      _currentCandidateIndex++;
      final nextKey = _candidates[_currentCandidateIndex];
      setState(() {
        _resolvedKey = nextKey;
        _isLoading = true;
        _hasError = false;
      });
      _loadIframe(nextKey);
    } else {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _resolveAndLoadTrailer() {
    TrailerResolverService.resolveTrailerCandidatesAsync(
      title: widget.title,
      explicitKey: widget.youtubeKey,
      imdbId: widget.imdbId,
      mediaId: widget.mediaId,
      isSeries: widget.isSeries,
    ).then((candidates) {
      if (!mounted) return;
      if (candidates.isNotEmpty) {
        setState(() {
          _candidates = candidates;
          _currentCandidateIndex = 0;
          _resolvedKey = candidates.first;
          _isResolving = false;
        });
        _loadIframe(candidates.first);
      } else {
        setState(() {
          _isResolving = false;
          _hasError = true;
        });
      }
    }).catchError((_) {
      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _hasError = true;
      });
    });
  }

  void _loadIframe(String key) {
    final htmlContent = '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
      <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html, body { width: 100%; height: 100%; background-color: #000; overflow: hidden; display: flex; justify-content: center; align-items: center; }
        #player, iframe { width: 100%; height: 100%; border: none; }
      </style>
    </head>
    <body>
      <div id="player"></div>
      <script>
        var tag = document.createElement('script');
        tag.src = "https://www.youtube.com/iframe_api";
        var firstScriptTag = document.getElementsByTagName('script')[0];
        firstScriptTag.parentNode.insertBefore(tag, firstScriptTag);

        var player;
        function onYouTubeIframeAPIReady() {
          player = new YT.Player('player', {
            videoId: '$key',
            host: 'https://www.youtube-nocookie.com',
            playerVars: {
              'autoplay': 1,
              'playsinline': 1,
              'enablejsapi': 1,
              'rel': 0,
              'modestbranding': 1,
              'origin': 'https://www.youtube-nocookie.com'
            },
            events: {
              'onReady': function(e) {
                if (window.FlutterTrailerChannel) window.FlutterTrailerChannel.postMessage('READY');
              },
              'onError': function(e) {
                if (window.FlutterTrailerChannel) window.FlutterTrailerChannel.postMessage('ERROR_' + e.data);
              }
            }
          });
        }
      </script>
    </body>
    </html>
    ''';

    if (kIsWeb) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    _controller?.loadHtmlString(htmlContent, baseUrl: 'https://www.youtube-nocookie.com');
  }

  Future<void> _openExternal() async {
    final key = _resolvedKey ?? widget.youtubeKey;
    final Uri targetUri;

    if (key != null && key.isNotEmpty && key != 'b9EkMc79ZSU') {
      targetUri = Uri.parse('https://www.youtube.com/watch?v=$key');
      final appUri = Uri.parse('youtube://watch?v=$key');
      try {
        if (await canLaunchUrl(appUri)) {
          await launchUrl(appUri);
          return;
        }
      } catch (_) {}
    } else {
      targetUri = Uri.parse(
        'https://www.youtube.com/results?search_query=${Uri.encodeComponent('${widget.title} Trailer Oficial')}',
      );
    }

    if (await canLaunchUrl(targetUri)) {
      await launchUrl(targetUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    if (!kIsWeb && _controller != null) {
      try {
        _controller!.runJavaScript('''
          document.querySelectorAll('iframe').forEach(function(f) { f.src = "about:blank"; });
          document.querySelectorAll('video').forEach(function(v) { v.pause(); v.src = ""; });
        ''');
        _controller!.loadRequest(Uri.parse('about:blank'));
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF181818),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barra de cabecera del tráiler
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                const Icon(Icons.movie_creation_rounded, color: AppTheme.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tráiler Oficial: ${widget.title}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Abrir en App de YouTube',
                  icon: const Icon(Icons.open_in_new_rounded, color: Colors.white70, size: 20),
                  onPressed: _openExternal,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Contenedor 16:9 con WebView del tráiler o spinner de resolución
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                if (!kIsWeb && _controller != null && !_isResolving && !_hasError)
                  WebViewWidget(controller: _controller!),
                if (kIsWeb && !_isResolving && !_hasError)
                  Container(
                    color: Colors.black,
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.play_circle_fill_rounded, color: AppTheme.primary, size: 54),
                          const SizedBox(height: 10),
                          Text(
                            'Tráiler Oficial: ${widget.title}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                            onPressed: _openExternal,
                            icon: const Icon(Icons.open_in_new_rounded, size: 16),
                            label: const Text('Ver Tráiler Oficial en YouTube'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_isResolving || (_isLoading && !_hasError))
                  Container(
                    color: Colors.black,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: AppTheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            _isResolving
                                ? 'Buscando tráiler oficial sincronizado...'
                                : 'Cargando reproductor oficial...',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_hasError)
                  Container(
                    color: Colors.black,
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.smart_display_rounded, color: AppTheme.primary, size: 48),
                          const SizedBox(height: 10),
                          const Text(
                            'Reproducción externa requerida por YouTube',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                            onPressed: _openExternal,
                            icon: const Icon(Icons.play_arrow, color: Colors.white),
                            label: const Text('Abrir en YouTube Oficial', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Botones inferiores
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded, color: Colors.redAccent),
                  label: const Text('Abrir en YouTube', style: TextStyle(color: Colors.white70)),
                  onPressed: _openExternal,
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
