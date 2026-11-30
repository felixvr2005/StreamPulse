import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../../../../core/network/header_profile.dart';
import '../../../ai_core/domain/entities/ai_telemetry_models.dart';
import '../../../ai_core/presentation/providers/ai_controller_provider.dart';
import '../../../player/domain/entities/stream_source.dart';
import '../../../player/domain/entities/video_aspect_ratio.dart';
import '../../../player/presentation/providers/media_language_preferences_provider.dart';
import '../../../player/presentation/screens/video_player_screen.dart';
import '../../data/services/ad_shield_engine.dart';
import '../../data/services/vod_remote_config_service.dart';
import '../../domain/entities/vod_remote_config.dart';
import '../helpers/vod_display_filter_helper.dart';
import '../helpers/vod_player_frame_helper.dart';
import '../helpers/vod_player_isolation_helper.dart';
import '../helpers/vod_server_resolver_helper.dart';
import '../../domain/services/vod_server_circuit_breaker.dart';
import '../../../extensions/domain/entities/subtitle_track.dart';
import '../../../player/domain/services/subtitle_parser_service.dart';
import '../widgets/subtitles_sheet.dart';
import '../widgets/trailer_dialog.dart';
import '../widgets/vod_player_overlays.dart';
import '../widgets/vod_web_iframe_view.dart';
import '../widgets/vod_web_player_fallback.dart';

/// Reproductor VOD Único Blindado con IA Local ML, Race Paralela, AdShield y Anti-Pantalla Negra.
class VodPlayerScreen extends ConsumerStatefulWidget {
  final String title, imdbId, preferredLanguage;
  final int? seasonNumber, episodeNumber;
  final String? nativeStreamUrl, posterUrl, backdropUrl;

  const VodPlayerScreen({
    super.key,
    required this.title,
    required this.imdbId,
    this.seasonNumber,
    this.episodeNumber,
    this.nativeStreamUrl,
    this.preferredLanguage = 'es',
    this.posterUrl,
    this.backdropUrl,
  });

  @override
  ConsumerState<VodPlayerScreen> createState() => _VodPlayerScreenState();
}

class _VodPlayerScreenState extends ConsumerState<VodPlayerScreen> {
  WebViewController? _controller;
  late String _activeLanguage;
  List<Map<String, String>> _aiOrderedServers = const [];
  int _currentServerIndex = 0;
  int _failoverAttempts = 0;
  bool _isLoading = true;
  bool _isRacingServers = true;
  bool _showControls = true;
  bool _hasMainFrameError = false;
  String? _sniffedHlsUrl;
  bool _isVideoReady = false;
  bool _isSwitchingServer = false;
  bool _isReplacingWithNative = false;
  VideoAspectRatio _currentAspectRatio = VideoAspectRatio.contain;
  bool _isSharpnessBoostActive = false;

  final Set<String> _attemptedServerKeys = {};
  final Stopwatch _serverConnectStopwatch = Stopwatch();
  Timer? _controlsTimer;
  Timer? _loadingTimeoutTimer;
  final CancelToken _probeCancelToken = CancelToken();
  final AdShieldEngine _adShield = AdShieldEngine();

  bool _isRealHlsStream(String url) => VodServerResolverHelper.isRealHlsStream(url, _adShield);
  String get _activeLanguageFlag => VodServerResolverHelper.getLanguageFlag(_activeLanguage);
  String get _activeLanguageCodeUpper => VodServerResolverHelper.normalizeAppLanguage(_activeLanguage).toUpperCase();
  String get _currentLanguageName => VodServerResolverHelper.getLanguageName(_activeLanguage);

  List<Map<String, String>> get _servers {
    if (_aiOrderedServers.isNotEmpty) return _aiOrderedServers;
    VodRemoteConfig? remoteConfig;
    try {
      remoteConfig = ref.read(vodRemoteConfigServiceProvider).cachedConfig;
    } catch (_) {}
    final rawList = VodServerResolverHelper.resolveServers(
      imdbId: widget.imdbId,
      activeLanguage: _activeLanguage,
      seasonNumber: widget.seasonNumber,
      episodeNumber: widget.episodeNumber,
      remoteConfig: remoteConfig,
    );
    return ref.read(vodServerCircuitBreakerProvider.notifier).prioritizeServers(rawList);
  }

  Map<String, String> get _currentServer =>
      _servers.isEmpty ? const {} : _servers[_currentServerIndex.clamp(0, _servers.length - 1)];

  @override
  void initState() {
    super.initState();
    _activeLanguage = VodServerResolverHelper.normalizeAppLanguage(widget.preferredLanguage);
    try {
      final remoteConfig = ref.read(vodRemoteConfigServiceProvider).cachedConfig;
      if (remoteConfig != null && remoteConfig.adShieldBlockedDomains.isNotEmpty) {
        _adShield.addBlockedDomains(remoteConfig.adShieldBlockedDomains);
      }
    } catch (_) {}
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _lockOrientations();
    _startControlsTimer();

    if (!kIsWeb) {
      _initWebViewController();
      unawaited(_bootstrapWithAiRace());
    } else {
      _isLoading = false;
      _isRacingServers = false;
    }
  }

  void _lockOrientations() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  void _initWebViewController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
        javaScriptCanOpenWindowsAutomatically: false,
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1',
      )
      ..setBackgroundColor(Colors.black);

    _registerJavaScriptChannels();
    _setupNavigationDelegate();
  }

  Future<void> _bootstrapWithAiRace() async {
    final baseRaw = _servers;
    try {
      final raced = await ref.read(streamPulseAiControllerProvider.notifier).prepareRankedLiveServers(
            rawCandidates: baseRaw,
            prefersCastellano: _activeLanguage == 'es',
            title: widget.title,
            imdbId: widget.imdbId,
            cancelToken: _probeCancelToken,
          );
      if (!mounted) return;
      setState(() {
        _aiOrderedServers = raced;
        _isRacingServers = false;
        _currentServerIndex = 0;
      });
    } catch (_) {
      if (mounted) setState(() => _isRacingServers = false);
    }
    if (!mounted) return;
    final targetUrl = _currentServer['url'] ?? '';
    if (targetUrl.isNotEmpty) {
      await _loadUrlIntoWebView(targetUrl);
    }
  }

  Future<void> _loadUrlIntoWebView(String targetUrl) async {
    if (kIsWeb || _controller == null || targetUrl.isEmpty) return;
    _serverConnectStopwatch
      ..reset()
      ..start();
    if (VodPlayerFrameHelper.requiresIframeShell(targetUrl)) {
      final html = VodPlayerFrameHelper.buildIframeShellHtml(targetUrl);
      await _controller!.loadHtmlString(html, baseUrl: 'https://embed69.org/');
    } else {
      await _controller!.loadRequest(Uri.parse(targetUrl));
    }
  }

  void _registerJavaScriptChannels() {
    _controller
      ?..addJavaScriptChannel(
        'FlutterLog',
        onMessageReceived: (JavaScriptMessage msg) => debugPrint('[VodPlayer WebLog] ${msg.message}'),
      )
      ..addJavaScriptChannel(
        'FlutterBotDetected',
        onMessageReceived: (JavaScriptMessage msg) =>
            _triggerAutoFailover('Verificación bot detectada', outcome: AiServerOutcome.botChallenge),
      )
      ..addJavaScriptChannel(
        'FlutterServerErrorDetected',
        onMessageReceived: (JavaScriptMessage msg) =>
            _triggerAutoFailover('Error HTTP/CDN del servidor', outcome: AiServerOutcome.httpError),
      )
      ..addJavaScriptChannel(
        'FlutterBlackScreenDetected',
        onMessageReceived: (JavaScriptMessage msg) =>
            _triggerAutoFailover('Pantalla negra o stream bloqueado', outcome: AiServerOutcome.blackScreen),
      )
      ..addJavaScriptChannel(
        'FlutterLatinoDetected',
        onMessageReceived: (JavaScriptMessage msg) {
          if (_activeLanguage == 'es') {
            _triggerAutoFailover(
              'Servidor solo disponible en Latino (buscando Castellano España)',
              outcome: AiServerOutcome.latinoWrongAudio,
            );
          }
        },
      )
      ..addJavaScriptChannel(
        'FlutterVideoReady',
        onMessageReceived: (JavaScriptMessage msg) {
          if (msg.message == 'click_detected' ||
              msg.message == 'iframe_ready' ||
              msg.message == 'iframe_shell_loaded') {
            _loadingTimeoutTimer?.cancel();
            if (mounted && (!_isVideoReady || _isLoading)) {
              setState(() {
                _isVideoReady = true;
                _isLoading = false;
              });
            }
            return;
          }
          _onVideoReady();
        },
      )
      ..addJavaScriptChannel(
        'FlutterHlsSniffer',
        onMessageReceived: (JavaScriptMessage msg) {
          final url = msg.message.trim();
          if (_isRealHlsStream(url)) _onHlsStreamSniffed(url);
        },
      );
  }

  void _setupNavigationDelegate() {
    _controller?.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _handleNavigationRequest,
        onPageStarted: _handlePageStarted,
        onPageFinished: _handlePageFinished,
        onWebResourceError: _handleWebResourceError,
      ),
    );
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final url = request.url;
    final uri = Uri.tryParse(url);
    final scheme = uri?.scheme.toLowerCase() ?? '';

    if (scheme.isNotEmpty && scheme != 'http' && scheme != 'https' && scheme != 'about' && scheme != 'data') {
      return NavigationDecision.prevent;
    }

    if (_isRealHlsStream(url)) {
      _onHlsStreamSniffed(url);
      return NavigationDecision.navigate;
    }

    if (_adShield.isBlockedDomain(url) || VodServerResolverHelper.isKnownAd(url)) {
      return NavigationDecision.prevent;
    }

    if (request.isMainFrame && scheme != 'about' && scheme != 'data') {
      final currentServerUrl = _currentServer['url'] ?? '';
      if (!_adShield.shouldAllowNavigation(
        currentUrl: currentServerUrl,
        targetUrl: url,
        isUserGesture: false,
      )) {
        return NavigationDecision.prevent;
      }
    }

    return NavigationDecision.navigate;
  }

  void _handlePageStarted(String url) {
    if (url == 'about:blank' || _isRacingServers) return;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasMainFrameError = false;
        _isVideoReady = false;
      });
    }

    _controller?.runJavaScript(_adShield.generatePreloadShieldScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateSubresourceInterceptorScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateAntiClickjackingScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateClickjackFilterScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateHlsSnifferScript()).catchError((_) {});
    _controller?.runJavaScript(VodPlayerIsolationHelper.generatePlayerIsolationJs()).catchError((_) {});

    _loadingTimeoutTimer?.cancel();
    _loadingTimeoutTimer = Timer(const Duration(milliseconds: 5200), () {
      if (mounted && !_isVideoReady) {
        _triggerAutoFailover('Timeout de carga visual', outcome: AiServerOutcome.timeout);
      }
    });
  }

  void _handlePageFinished(String url) {
    if (url == 'about:blank') return;
    _controller?.runJavaScript(_adShield.generatePopupBlockerScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateAntiClickjackingScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateClickjackFilterScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateAutoplayScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateHealthWatchdogScript()).catchError((_) {});
    _controller?.runJavaScript(_adShield.generateHlsSnifferScript()).catchError((_) {});
    _controller?.runJavaScript(VodPlayerFrameHelper.generateStrictCastellanoEnforcerJs(_activeLanguage)).catchError((_) {});
    _controller?.runJavaScript(VodPlayerFrameHelper.generateBlackScreenMonitorJs()).catchError((_) {});
    _injectAdShieldAndInlineSupport();
    _applyDisplaySettingsInWebView();
  }

  void _handleWebResourceError(WebResourceError error) {
    final descLower = error.description.toLowerCase();
    if (error.errorCode == -999 || descLower.contains('cancelled') || descLower.contains('abort')) {
      return;
    }
    if (error.isForMainFrame ?? false) {
      _loadingTimeoutTimer?.cancel();
      if (mounted) {
        _triggerAutoFailover('Fallo de conexión principal', outcome: AiServerOutcome.httpError);
      }
    }
  }

  void _onVideoReady() {
    if (!mounted) return;
    _loadingTimeoutTimer?.cancel();
    _serverConnectStopwatch.stop();
    final alreadyReady = _isVideoReady;
    setState(() {
      _isVideoReady = true;
      _isLoading = false;
      _hasMainFrameError = false;
    });
    _applyDisplaySettingsInWebView();
    if (!alreadyReady) {
      final s = _currentServer;
      final serverKey = s['shortName'] ?? s['name'] ?? '';
      unawaited(
        ref.read(streamPulseAiControllerProvider.notifier).recordPlaybackEpisode(
              mediaId: widget.imdbId,
              title: widget.title,
              contentType: widget.seasonNumber != null ? 'tv' : 'movie',
              serverKey: serverKey,
              outcome: AiServerOutcome.success,
              ttfbMs: _serverConnectStopwatch.elapsedMilliseconds.clamp(50, 8000),
              audioLangDetected: _activeLanguage == 'es' ? 'es-ES' : _activeLanguage,
              expectsCastellano: _activeLanguage == 'es',
            ),
      );
    }
  }

  void _onHlsStreamSniffed(String hlsUrl) {
    if (!mounted) return;
    _sniffedHlsUrl = hlsUrl;
    _loadingTimeoutTimer?.cancel();
    // No abrir segundo reproductor encima: mantenemos reproducción única sin duplicados.
    _onVideoReady();
  }

  void _injectAdShieldAndInlineSupport() {
    _controller?.runJavaScript(_adShield.generateInlineSupportScript()).catchError((_) {});
    _controller?.runJavaScript(VodPlayerIsolationHelper.generatePlayerIsolationJs()).catchError((_) {});
    _controller?.runJavaScript(VodServerResolverHelper.generateAudioTrackSelectorScript(_activeLanguage)).catchError((_) {});
  }

  void _startControlsTimer() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 9), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startControlsTimer();
  }

  void _switchLanguage(String newLang) {
    final norm = VodServerResolverHelper.normalizeAppLanguage(newLang);
    if (norm == _activeLanguage) return;
    _loadingTimeoutTimer?.cancel();
    _attemptedServerKeys.clear();
    _failoverAttempts = 0;
    _isSwitchingServer = false;
    setState(() {
      _activeLanguage = norm;
      _aiOrderedServers = const [];
      _currentServerIndex = 0;
      _isLoading = true;
      _isRacingServers = true;
      _hasMainFrameError = false;
      _isVideoReady = false;
      _sniffedHlsUrl = null;
    });
    ref.read(mediaLanguagePreferencesProvider.notifier).setAudioLanguageOnly(norm);
    unawaited(_bootstrapWithAiRace());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Idioma establecido: $_currentLanguageName'),
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF1E1E1E),
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _forcePlay() {
    if (!kIsWeb && _controller != null) {
      _controller!.runJavaScript(VodPlayerFrameHelper.generateStrictCastellanoEnforcerJs(_activeLanguage));
      _controller!.runJavaScript(
        "try{document.querySelectorAll('.jw-bigplay,#bigPlay,#pbtn,#overlay-play,.play-button,[aria-label=\"Play\"],.vjs-big-play-button').forEach(b=>b.click());"
        "document.querySelectorAll('video').forEach(v=>{v.muted=false;v.playsInline=true;v.play()?.catch(()=>{});});"
        "document.querySelectorAll('iframe').forEach(f=>{f.contentWindow?.postMessage('play','*');});}catch(e){}",
      );
    }
  }

  /// Replaces the active player cleanly via `pushReplacement` only when direct stream
  /// plays standalone outside WebKit session cookies — ZERO stacked double players.
  Future<void> _openNativePlayer() async {
    if (_isReplacingWithNative) return;
    final streamUrl = widget.nativeStreamUrl ?? _sniffedHlsUrl;
    if (streamUrl == null || streamUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No hay señal directa HLS independiente todavía'),
        duration: Duration(seconds: 2),
      ));
      return;
    }
    _isReplacingWithNative = true;
    final canPlayDirectly = await ref.read(aiNetworkHealerProvider).canNativePlayerPlayDirectly(streamUrl);
    if (!mounted) return;
    if (!canPlayDirectly) {
      _isReplacingWithNative = false;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('La señal está protegida por sesión; reproduciendo en modo integrado estable.'),
        duration: Duration(seconds: 2),
      ));
      return;
    }

    final currentServerUrl = _currentServer['url'] ?? '';
    final uri = Uri.tryParse(currentServerUrl);
    final origin = (uri != null && uri.hasScheme && uri.host.isNotEmpty)
        ? '${uri.scheme}://${uri.host}'
        : null;

    final sources = <StreamSource>[
      StreamSource(
        label: 'Direct HLS (${_currentServer['shortName'] ?? '4K'})',
        url: streamUrl,
        headerProfile: HeaderProfile(
          name: 'VOD Embed Referer',
          userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15',
          referer: currentServerUrl.isNotEmpty ? currentServerUrl : null,
          origin: origin,
        ),
      ),
    ];

    _loadingTimeoutTimer?.cancel();
    ref.read(mediaLanguagePreferencesProvider.notifier).setAudioLanguageOnly(_activeLanguage);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          title: widget.title,
          sources: sources,
          posterUrl: widget.posterUrl ?? widget.backdropUrl,
          seriesImdbId: widget.imdbId,
        ),
      ),
    );
  }

  Future<void> _cleanSessionState() async {
    if (kIsWeb || _controller == null) return;
    try {
      await _controller!.runJavaScript('try{localStorage.clear();sessionStorage.clear();}catch(e){}');
    } catch (_) {}
  }

  void _triggerAutoFailover(String reason, {AiServerOutcome outcome = AiServerOutcome.httpError}) {
    if (!mounted || _isSwitchingServer || _isRacingServers) return;
    _isSwitchingServer = true;
    _loadingTimeoutTimer?.cancel();
    _serverConnectStopwatch.stop();

    final currentIdx = _currentServerIndex.clamp(0, _servers.length - 1);
    final serverKey = _currentServer['shortName'] ?? _currentServer['name'] ?? '';
    _attemptedServerKeys.add(serverKey);

    unawaited(
      ref.read(streamPulseAiControllerProvider.notifier).recordPlaybackEpisode(
            mediaId: widget.imdbId,
            title: widget.title,
            contentType: widget.seasonNumber != null ? 'tv' : 'movie',
            serverKey: serverKey,
            outcome: outcome,
            ttfbMs: _serverConnectStopwatch.elapsedMilliseconds,
            audioLangDetected: outcome == AiServerOutcome.latinoWrongAudio ? 'es-419' : 'unknown',
            expectsCastellano: _activeLanguage == 'es',
          ),
    );

    final updatedServers = _servers;
    int? nextIndex;
    for (int offset = 1; offset <= updatedServers.length; offset++) {
      final idx = (currentIdx + offset) % updatedServers.length;
      final k = updatedServers[idx]['shortName'] ?? updatedServers[idx]['name'] ?? '';
      if (!_attemptedServerKeys.contains(k)) {
        nextIndex = idx;
        break;
      }
    }

    if (nextIndex == null || _failoverAttempts >= updatedServers.length - 1) {
      setState(() {
        _isLoading = false;
        _hasMainFrameError = true;
      });
      _isSwitchingServer = false;
      return;
    }

    _failoverAttempts++;
    final nextServer = updatedServers[nextIndex];
    debugPrint('[AI AutoFailover] $reason -> ${nextServer['shortName']}');
    _switchServer(nextIndex);
  }

  Future<void> _switchServer(int index, {bool isManual = false}) async {
    if (index < 0 || index >= _servers.length) {
      _isSwitchingServer = false;
      return;
    }
    if (isManual) {
      _failoverAttempts = 0;
      _attemptedServerKeys.clear();
    }

    final target = _servers[index];
    setState(() {
      _currentServerIndex = index;
      _isLoading = true;
      _hasMainFrameError = false;
      _sniffedHlsUrl = null;
      _isVideoReady = false;
      _showControls = true;
    });

    _startControlsTimer();
    final targetUrl = target['url'] ?? '';
    if (!kIsWeb && _controller != null && targetUrl.isNotEmpty) {
      try {
        await _cleanSessionState();
        await _loadUrlIntoWebView(targetUrl);
      } catch (_) {
      } finally {
        if (mounted) _isSwitchingServer = false;
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
        _isSwitchingServer = false;
      }
    }
  }

  Future<void> _openExternal() async {
    final currentUrl = _currentServer['url'] ?? '';
    if (currentUrl.isEmpty) return;
    final uri = Uri.tryParse(currentUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openSubtitlesModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SubtitlesSheet(
        title: widget.title,
        type: widget.seasonNumber != null ? 'series' : 'movie',
        imdbId: widget.imdbId,
        season: widget.seasonNumber,
        episode: widget.episodeNumber,
        onDisableSubtitles: _disableSubtitlesInWebView,
        onSubtitleSelected: _applyExternalSubtitleInWebView,
      ),
    );
  }

  void _toggleAspectRatio() {
    final nextIdx = (_currentAspectRatio.index + 1) % VideoAspectRatio.values.length;
    setState(() => _currentAspectRatio = VideoAspectRatio.values[nextIdx]);
    _applyDisplaySettingsInWebView();
  }

  void _toggleSharpness() {
    setState(() => _isSharpnessBoostActive = !_isSharpnessBoostActive);
    _applyDisplaySettingsInWebView();
  }

  void _applyDisplaySettingsInWebView() {
    if (kIsWeb || _controller == null) return;
    _controller!.runJavaScript(VodDisplayFilterHelper.buildAspectRatioJs(_currentAspectRatio)).catchError((_) {});
    _controller!.runJavaScript(VodDisplayFilterHelper.buildSharpnessFilterJs(enabled: _isSharpnessBoostActive)).catchError((_) {});
  }

  Future<void> _disableSubtitlesInWebView() async {
    if (!kIsWeb && _controller != null) {
      await _controller!.runJavaScript(SubtitleParserService.buildDisableSubtitlesScript()).catchError((_) {});
    }
  }

  Future<void> _applyExternalSubtitleInWebView(SubtitleTrack track) async {
    if (!kIsWeb && _controller != null) {
      try {
        final dataUri = await SubtitleParserService.loadAndPrepareVttDataUri(track.url);
        final script = SubtitleParserService.buildTrackInjectionScript(
          label: track.label,
          langCode: track.langCode,
          dataUri: dataUri,
        );
        await _controller!.runJavaScript(script);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al inyectar subtítulo: $e'), backgroundColor: Colors.redAccent),
          );
        }
        return;
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subtítulo sincronizado: ${track.label} [${track.langCode}]'), duration: const Duration(seconds: 3)),
      );
    }
  }

  @override
  void dispose() {
    if (!_probeCancelToken.isCancelled) _probeCancelToken.cancel('VodPlayerScreen disposed');
    _controlsTimer?.cancel();
    _loadingTimeoutTimer?.cancel();
    if (!kIsWeb && _controller != null) {
      _controller!.runJavaScript(
        "document.querySelectorAll('video').forEach(function(v){v.pause();v.src='';});document.querySelectorAll('iframe').forEach(function(f){f.src='about:blank';});",
      ).catchError((_) {});
      _controller!.loadRequest(Uri.parse('about:blank')).catchError((_) {});
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_servers.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: VodComingSoonOverlay(
          title: widget.title,
          onBack: () => Navigator.of(context).pop(),
          onWatchTrailer: () => TrailerDialog.show(context, title: widget.title, imdbId: widget.imdbId),
        ),
      );
    }
    final currentServer = _currentServer;
    final bgPoster = widget.backdropUrl ?? widget.posterUrl;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!kIsWeb && _controller != null)
              WebViewWidget(controller: _controller!)
            else if (kIsWeb && currentServer['url'] != null && (currentServer['url'] as String).isNotEmpty)
              buildVodWebIframe(
                viewId: 'vod-web-iframe-$_currentServerIndex-$_activeLanguage',
                url: currentServer['url'] as String,
              )
            else
              VodWebPlayerFallback(
                title: widget.title,
                serverName: currentServer['name'] ?? '',
                serverShortName: currentServer['shortName'] ?? '',
                serverDesc: currentServer['desc'] ?? '',
                serverUrl: currentServer['url'] ?? '',
                activeLanguageFlag: _activeLanguageFlag,
                currentLanguageName: _currentLanguageName,
                nativeStreamUrl: widget.nativeStreamUrl ?? _sniffedHlsUrl,
                onOpenExternal: _openExternal,
                onOpenNativePlayer: _openNativePlayer,
                onNextServer: () {
                  final nextIdx = (_currentServerIndex + 1) % _servers.length;
                  _switchServer(nextIdx, isManual: true);
                },
              ),
            if (!kIsWeb && (_isLoading || _isRacingServers) && !_hasMainFrameError)
              VodLoadingOverlay(
                serverShortName: currentServer['shortName'] ?? '',
                serverDesc: currentServer['desc'] ?? 'Verificando señal en Castellano...',
                activeLanguageFlag: _activeLanguageFlag,
                currentLanguageName: _currentLanguageName,
                backdropUrl: bgPoster,
                statusHint: _isRacingServers
                    ? 'IA seleccionando el servidor más rápido en Castellano...'
                    : 'Conectando a ${currentServer['shortName'] ?? 'Servidor'}...',
              ),
            if (_hasMainFrameError)
              VodErrorOverlay(
                serverShortName: currentServer['shortName'] ?? '',
                currentServerIndex: _currentServerIndex,
                totalServers: _servers.length,
                nativeStreamUrl: widget.nativeStreamUrl ?? _sniffedHlsUrl,
                onRetry: () {
                  _failoverAttempts = 0;
                  _attemptedServerKeys.clear();
                  setState(() {
                    _hasMainFrameError = false;
                    _isLoading = true;
                    _isRacingServers = true;
                  });
                  unawaited(_bootstrapWithAiRace());
                },
                onNextServer: () => _switchServer((_currentServerIndex + 1) % _servers.length, isManual: true),
                onOpenNativePlayer: _openNativePlayer,
              ),
            if (!_showControls) VodCollapsedMenuButton(onTap: _toggleControls),
            VodControlsOverlay(
              isVisible: _showControls, title: widget.title,
              serverShortName: currentServer['shortName'] ?? '',
              activeLanguageFlag: _activeLanguageFlag,
              activeLanguageCodeUpper: _activeLanguageCodeUpper,
              nativeStreamUrl: widget.nativeStreamUrl ?? _sniffedHlsUrl,
              currentServerIndex: _currentServerIndex, servers: _servers,
              onBack: () => Navigator.of(context).pop(),
              onLanguageSelected: _switchLanguage,
              onOpenNativePlayer: _openNativePlayer,
              onForcePlay: _forcePlay,
              onOpenSubtitles: _openSubtitlesModal,
              aspectRatioLabel: _currentAspectRatio.compactLabel,
              onToggleAspectRatio: _toggleAspectRatio,
              onToggleSharpness: _toggleSharpness,
              isSharpnessActive: _isSharpnessBoostActive,
              onServerSelected: (idx) => _switchServer(idx, isManual: true),
              onNextServer: () => _switchServer((_currentServerIndex + 1) % _servers.length, isManual: true),
              onOpenExternal: _openExternal,
              onReload: () { if (!kIsWeb && _controller != null) _switchServer(_currentServerIndex, isManual: true); },
              onAiOptimize: () {
                _attemptedServerKeys.clear(); _failoverAttempts = 0;
                setState(() { _hasMainFrameError = false; _isLoading = true; _isRacingServers = true; });
                unawaited(_bootstrapWithAiRace());
              },
            ),
            VodBottomHintOverlay(isVisible: _showControls && !_isVideoReady),
          ],
        ),
      ),
    );
  }
}
