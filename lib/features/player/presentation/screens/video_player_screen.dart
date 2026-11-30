import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../favorites/presentation/providers/continue_watching_provider.dart';
import '../../../favorites/presentation/providers/watch_progress_providers.dart';
import '../../domain/entities/stream_source.dart';
import '../../domain/entities/voice_enhancement_mode.dart';
import '../../../state_persistence/domain/entities/playback_recovery_session.dart';
import '../../../state_persistence/presentation/providers/recovery_session_providers.dart';
import '../helpers/auto_subtitle_fallback_helper.dart';
import '../providers/player_customization_provider.dart';
import '../providers/video_player_notifier.dart';
import '../providers/video_player_state.dart';
import '../widgets/audio_quick_sync_bar.dart';
import '../widgets/audio_track_sheet.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/floating_player_bottom_bar.dart';
import '../widgets/floating_player_header.dart';
import '../widgets/player_buffering_overlay.dart';
import '../widgets/player_customization_sheet.dart';
import '../widgets/player_error_overlay.dart';
import '../widgets/server_selector_sheet.dart';
import '../widgets/subtitle_quick_sync_bar.dart';
import '../widgets/subtitle_settings_sheet.dart';
import '../widgets/video_engine_stats_overlay.dart';
import '../widgets/video_gesture_detector_overlay.dart';
import '../../../sports/domain/entities/alternative_signal_entity.dart';
import '../../../sports/domain/entities/camera_feed_entity.dart';
import '../../../vod/domain/entities/episode_entity.dart';
import '../../../vod/domain/entities/season_entity.dart';
import '../../../vod/presentation/providers/next_episode_preload_notifier.dart';
import '../../../vod/presentation/widgets/subtitles_sheet.dart';
import '../widgets/multi_feed_floating_bar.dart';
import '../widgets/alternative_signals_sheet.dart';
import '../widgets/next_episode_floating_button.dart';

/// Reproductor de video nativo de alto rendimiento con hardware HDR y cadencia anti-stutter.
class VideoPlayerScreen extends ConsumerStatefulWidget {
  final String title;
  final List<StreamSource> sources;
  final int initialPositionInSeconds;
  final String? logoUrl;
  final String? posterUrl;
  final List<CameraFeedEntity> multiFeeds;
  final List<AlternativeSignalEntity> alternativeSignals;
  final String? seriesImdbId;
  final EpisodeEntity? currentEpisode;
  final List<SeasonEntity>? seasons;
  final void Function(EpisodeEntity nextEpisode, StreamSource nextSource)? onPlayNextEpisode;

  const VideoPlayerScreen({
    super.key,
    required this.title,
    required this.sources,
    this.initialPositionInSeconds = 0,
    this.logoUrl,
    this.posterUrl,
    this.multiFeeds = const [],
    this.alternativeSignals = const [],
    this.seriesImdbId,
    this.currentEpisode,
    this.seasons,
    this.onPlayNextEpisode,
  });

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  bool _isLandscape = false;
  bool _isScreenLocked = false;
  bool _autoSubFetched = false;
  late final AppLifecycleListener _lifecycleListener;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final VideoPlayerNotifier _playerNotifier;

  @override
  void initState() {
    super.initState();
    _playerNotifier = ref.read(videoPlayerFamilyProvider(widget.sources).notifier);
    if (widget.multiFeeds.isNotEmpty) {
      _playerNotifier.setMultiFeeds(widget.multiFeeds);
    }
    if (widget.alternativeSignals.isNotEmpty) {
      _playerNotifier.setAlternativeSignals(widget.alternativeSignals);
    }

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _lifecycleListener = AppLifecycleListener(
      onResume: _handleAppResume,
      onPause: _saveCurrentProgress,
    );

    if (widget.initialPositionInSeconds > 5) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) {
          _playerNotifier.activePlayer
              .seek(Duration(seconds: widget.initialPositionInSeconds));
        }
      });
    }

    if (widget.sources.isNotEmpty) {
      ref.read(appLifecyclePersistenceCoordinatorProvider).startTracking(
        PlaybackRecoverySession(
          sessionId: 'session_${DateTime.now().millisecondsSinceEpoch}',
          streamUrl: widget.sources.first.url,
          title: widget.title,
          currentScreen: 'player_fullscreen',
          positionInSeconds: widget.initialPositionInSeconds,
          durationInSeconds: 0,
          savedAt: DateTime.now(),
          isCleanExit: false,
          posterUrl: widget.posterUrl,
        ),
      );
    }
  }

  void _saveCurrentProgress() {
    if (widget.sources.isEmpty) return;
    try {
      final pos = _playerNotifier.activePlayer.state.position.inSeconds;
      final dur = _playerNotifier.activePlayer.state.duration.inSeconds;
      if (pos > 5) {
        final url = widget.sources.first.url;
        ref.read(playbackProgressBufferProvider).recordProgress(
          streamUrl: url, title: widget.title, positionInSeconds: pos, durationInSeconds: dur, posterUrl: widget.posterUrl,
        );
        ref.read(playbackProgressBufferProvider).flush(url);
        ref.read(watchProgressProvider.notifier).saveProgress(
          streamUrl: url, title: widget.title, positionInSeconds: pos, durationInSeconds: dur,
        );
      }
    } catch (_) {}
  }

  void _handleAppResume() {
    try {
      final currentPos = _playerNotifier.activePlayer.state.position;
      if (currentPos > Duration.zero) {
        _playerNotifier.activePlayer.seek(currentPos);
      }
    } catch (_) {}
  }

  void _toggleOrientation() {
    setState(() {
      _isLandscape = !_isLandscape;
    });
    if (_isLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _saveCurrentProgress();
    try {
      ref.read(appLifecyclePersistenceCoordinatorProvider).markCleanExit();
    } catch (_) {}
    _lifecycleListener.dispose();
    try {
      _playerNotifier.cleanup();
    } catch (_) {}
    if (widget.seriesImdbId != null) {
      try {
        ref.read(nextEpisodePreloadNotifierProvider.notifier).reset();
      } catch (_) {}
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<VideoPlayerState>(videoPlayerFamilyProvider(widget.sources), (previous, next) {
      if (next.position.inSeconds > 0) {
        ref.read(appLifecyclePersistenceCoordinatorProvider).updatePosition(
          next.position.inSeconds, durationSeconds: next.duration.inSeconds,
        );
        ref.read(playbackProgressBufferProvider).recordProgress(
          streamUrl: widget.sources.first.url, title: widget.title,
          positionInSeconds: next.position.inSeconds, durationInSeconds: next.duration.inSeconds,
          posterUrl: widget.posterUrl,
        );
      }
      if (previous?.isPlaying == true && !next.isPlaying) {
        ref.read(playbackProgressBufferProvider).flush(widget.sources.first.url);
      }
      if (!_autoSubFetched && next.hasRenderedFirstFrame && next.selectedAudioTrack != null) {
        _autoSubFetched = true;
        AutoSubtitleFallbackHelper.ensureCastellanoSubtitleIfNeeded(
          ref: ref, notifier: _playerNotifier, activeAudio: next.selectedAudioTrack!,
          embeddedSubtitles: next.player.state.tracks.subtitle, preferences: next.languagePreferences,
          title: widget.title, imdbId: widget.seriesImdbId,
          season: widget.currentEpisode?.seasonNumber, episode: widget.currentEpisode?.episodeNumber,
          snackContext: context,
        );
      }
      if (widget.seriesImdbId != null &&
          widget.currentEpisode != null &&
          widget.seasons != null &&
          widget.seasons!.isNotEmpty &&
          next.duration > Duration.zero) {
        ref.read(nextEpisodePreloadNotifierProvider.notifier).onPlaybackPositionChanged(
          imdbId: widget.seriesImdbId!, currentEpisode: widget.currentEpisode!,
          seasons: widget.seasons!, position: next.position, duration: next.duration,
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildVideoLayer(),
          _buildGesturesLayer(),
          _buildBufferingLayer(),
          _buildErrorLayer(),
          _buildSeamlessNoticeLayer(),
          _buildReconnectionBannerLayer(),
          _buildHeaderLayer(),
          _buildBottomBarLayer(),
          _buildMultiFeedLayer(),
          _buildStatsLayer(),
          _buildSubtitleSyncLayer(),
          _buildAudioSyncLayer(),
          NextEpisodeFloatingButton(
            sources: widget.sources,
            isScreenLocked: _isScreenLocked,
            onPlayNextEpisode: widget.onPlayNextEpisode,
          ),
        ],
      ),
    );
  }

  static ColorFilter _buildUpscalingColorFilter(double intensity) {
    final c = 1.0 + (0.18 * intensity.clamp(0.0, 1.0));
    final t = (1.0 - c) / 2.0 * 255.0;
    return ColorFilter.matrix(<double>[
      c, 0, 0, 0, t,
      0, c, 0, 0, t,
      0, 0, c, 0, t,
      0, 0, 0, 1, 0,
    ]);
  }

  Widget _buildVideoLayer() {
    return SizedBox.expand(
      child: Center(
        child: Consumer(
          builder: (context, ref, _) {
            final videoState = ref.watch(
              videoPlayerFamilyProvider(widget.sources).select(
                (s) => (
                  controller: s.controller,
                  aspectRatio: s.aspectRatio,
                  subtitleStyle: s.subtitleStyle,
                  selectedSubTrack: s.selectedSubtitleTrack,
                  isUpscalingEnabled: s.aiUpscalingConfig.enabled,
                  upscalingIntensity: s.aiUpscalingConfig.intensity,
                ),
              ),
            );

            final isSubVisible = videoState.selectedSubTrack != null &&
                videoState.selectedSubTrack?.id != 'no';
            final subConfig = videoState.subtitleStyle
                .toSubtitleViewConfiguration(visible: isSubVisible);
            final targetRatio = videoState.aspectRatio.targetRatio;

            Widget videoWidget = Video(
              controller: videoState.controller,
              width: double.infinity,
              height: double.infinity,
              fit: videoState.aspectRatio.fit,
              aspectRatio: targetRatio,
              filterQuality: videoState.isUpscalingEnabled
                  ? FilterQuality.high
                  : FilterQuality.low,
              controls: NoVideoControls,
              subtitleViewConfiguration: subConfig,
            );

            if (targetRatio != null) {
              videoWidget = AspectRatio(
                aspectRatio: targetRatio,
                child: videoWidget,
              );
            }

            if (videoState.isUpscalingEnabled && videoState.upscalingIntensity > 0) {
              videoWidget = ColorFiltered(
                colorFilter: _buildUpscalingColorFilter(videoState.upscalingIntensity),
                child: videoWidget,
              );
            }

            return videoWidget;
          },
        ),
      ),
    );
  }

  Widget _buildGesturesLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final gestureState = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => (brightness: s.brightness, volume: s.volume),
          ),
        );
        final customization = ref.watch(playerCustomizationProvider);
        return VideoGestureDetectorOverlay(
          initialBrightness: gestureState.brightness,
          initialVolume: gestureState.volume,
          onBrightnessChanged: _playerNotifier.setBrightness,
          onVolumeChanged: _playerNotifier.setVolume,
          onSeek: _playerNotifier.seek,
          onSeekRelative: _playerNotifier.seekRelative,
          onTap: _playerNotifier.toggleControls,
          isLocked: _isScreenLocked,
          onToggleLock: () => setState(() => _isScreenLocked = !_isScreenLocked),
          enableDoubleTapSeek: customization.enableDoubleTapSeek,
          doubleTapSeekSeconds: customization.doubleTapSeekSeconds,
        );
      },
    );
  }

  Widget _buildBufferingLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final shouldShow = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => !s.hasRenderedFirstFrame || s.isBuffering || s.isFailingOver,
          ),
        );
        if (!shouldShow) return const SizedBox.shrink();
        final pState = ref.watch(videoPlayerFamilyProvider(widget.sources));
        return PlayerBufferingOverlay(
          playerState: pState,
          pulseAnimation: _pulseAnimation,
          logoUrl: widget.logoUrl,
          posterUrl: widget.posterUrl,
          onNextServer: _playerNotifier.nextServer,
          onRetry: _playerNotifier.retryCurrentServer,
          onOpenServerSelector: () => _openServerSheet(pState),
        );
      },
    );
  }

  Widget _buildErrorLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final hasError = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.errorMessage != null),
        );
        if (!hasError) return const SizedBox.shrink();
        final pState = ref.watch(videoPlayerFamilyProvider(widget.sources));
        return PlayerErrorOverlay(
          playerState: pState,
          onNextServer: _playerNotifier.nextServer,
          onRetry: _playerNotifier.retryCurrentServer,
          onOpenServerSelector: () => _openServerSheet(pState),
        );
      },
    );
  }

  Widget _buildSeamlessNoticeLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final notice = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.seamlessNotice),
        );
        if (notice == null) return const SizedBox.shrink();
        return _buildSeamlessNotice(notice);
      },
    );
  }

  Widget _buildReconnectionBannerLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final rec = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => (
            isReconnecting: s.reconnectionState.isReconnecting,
            msg: s.reconnectionState.statusMessage,
          )),
        );
        if (!rec.isReconnecting) return const SizedBox.shrink();
        return _buildReconnectionBanner(rec.msg ?? 'Reconectando señal...');
      },
    );
  }

  Widget _buildHeaderLayer() {
    if (_isScreenLocked) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        final headerVisibility = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => (
            show: s.showControls,
            isReconnecting: s.reconnectionState.isReconnecting,
            hasError: s.errorMessage != null,
            isBuffering: !s.hasRenderedFirstFrame || s.isBuffering,
          )),
        );
        if (!headerVisibility.show &&
            !headerVisibility.isReconnecting &&
            !headerVisibility.hasError &&
            !headerVisibility.isBuffering) {
          return const SizedBox.shrink();
        }
        final headerState = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => (
              sourceIndex: s.currentSourceIndex,
              isHdrActive: s.stats.isHdrActive,
              isStatsVisible: s.isStatsOverlayVisible,
              isSubtitleSync: s.isQuickSubtitleSyncVisible,
              isAudioSync: s.isQuickAudioSyncVisible,
              signalTier: s.activeSignalTier?.displayName ??
                  (s.alternativeSignals.isNotEmpty ? s.alternativeSignals.first.tier.displayName : null),
            ),
          ),
        );
        final customization = ref.watch(playerCustomizationProvider);
        return FloatingPlayerHeader(
          accentColor: customization.accentColor,
          controlsBackgroundOpacity: customization.controlsBackgroundOpacity,
          buttonSizeScale: customization.buttonSizeScale,
          title: widget.title,
          sources: widget.sources,
          currentSourceIndex: headerState.sourceIndex,
          isHdrActive: headerState.isHdrActive,
          isStatsVisible: headerState.isStatsVisible,
          activeSignalTierLabel: headerState.signalTier,
          onBack: () => Navigator.pop(context),
          onOpenServerSelector: () => _openServerSheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onOpenAlternativeSignals: () => _openAlternativeSignalsSheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onOpenCustomization: () => PlayerCustomizationSheet.show(context),
          onToggleStats: _playerNotifier.toggleStatsOverlay,
          onTogglePip: _playerNotifier.togglePip,
          onToggleLock: () => setState(() => _isScreenLocked = !_isScreenLocked),
        );
      },
    );
  }

  Widget _buildBottomBarLayer() {
    if (_isScreenLocked) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        final show = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.showControls),
        );
        if (!show) return const SizedBox.shrink();
        final bottomState = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => (
              isPlaying: s.isPlaying,
              position: s.position,
              duration: s.duration,
              aspectRatio: s.aspectRatio,
              hasAlternativeSources: s.hasAlternativeSources,
              audioDelayMs: s.audioDelayMs,
              isVoiceClarityActive: s.voiceClarityConfig.enabled,
            ),
          ),
        );
        final customization = ref.watch(playerCustomizationProvider);
        return FloatingPlayerBottomBar(
          accentColor: customization.accentColor,
          controlsBackgroundOpacity: customization.controlsBackgroundOpacity,
          buttonSizeScale: customization.buttonSizeScale,
          sources: widget.sources,
          isPlaying: bottomState.isPlaying,
          position: bottomState.position,
          duration: bottomState.duration,
          aspectRatio: bottomState.aspectRatio,
          hasAlternativeSources: bottomState.hasAlternativeSources,
          onPlayOrPause: _playerNotifier.playOrPause,
          onSeek: _playerNotifier.seek,
          onRewind10: () => _playerNotifier.seekRelative(const Duration(seconds: -10)),
          onForward10: () => _playerNotifier.seekRelative(const Duration(seconds: 10)),
          onToggleAspectRatio: _playerNotifier.toggleFitMode,
          onPreviousServer: bottomState.hasAlternativeSources ? _playerNotifier.previousServer : null,
          onNextServer: bottomState.hasAlternativeSources ? _playerNotifier.nextServer : null,
          onToggleOrientation: _toggleOrientation,
          onOpenAudioSheet: () => _openAudioSheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onOpenSubtitleSheet: () => _openSubtitleSheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onOpenDisplaySheet: () => _openDisplaySheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onOpenServerSelector: () => _openServerSheet(ref.read(videoPlayerFamilyProvider(widget.sources))),
          onToggleAudioSync: _playerNotifier.toggleQuickAudioSync,
          onNudgeAudioDelay: _playerNotifier.nudgeAudioDelay,
          audioDelayMs: bottomState.audioDelayMs,
          isVoiceClarityActive: bottomState.isVoiceClarityActive,
          onToggleVoiceClarity: _playerNotifier.toggleVoiceClarity,
        );
      },
    );
  }

  Widget _buildStatsLayer() {
    return Consumer(
      builder: (context, ref, _) {
        final isVisible = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.isStatsOverlayVisible),
        );
        if (!isVisible) return const SizedBox.shrink();
        final stats = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.stats),
        );
        return VideoEngineStatsOverlay(
          stats: stats,
          onClose: _playerNotifier.toggleStatsOverlay,
        );
      },
    );
  }

  Widget _buildSubtitleSyncLayer() {
    if (_isScreenLocked) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        final isVisible = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.isQuickSubtitleSyncVisible),
        );
        if (!isVisible) return const SizedBox.shrink();
        final delay = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.subtitleDelayMs),
        );
        final topInset = MediaQuery.paddingOf(context).top;
        return Positioned(
          top: topInset > 0 ? topInset + 12 : 75,
          left: 16,
          right: 16,
          child: SubtitleQuickSyncBar(
            currentDelayMs: delay,
            onDelayAdjusted: _playerNotifier.setSubtitleDelay,
            onClose: () => _playerNotifier.toggleQuickSubtitleSync(false),
            onOpenAdvancedSettings: () {
              _playerNotifier.toggleQuickSubtitleSync(false);
              _openSubtitleSheet(ref.read(videoPlayerFamilyProvider(widget.sources)));
            },
          ),
        );
      },
    );
  }

  Widget _buildAudioSyncLayer() {
    if (_isScreenLocked) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        final isVisible = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select((s) => s.isQuickAudioSyncVisible),
        );
        if (!isVisible) return const SizedBox.shrink();
        final audioConfig = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => (
              delay: s.audioDelayMs,
              isWhisperBoost: s.voiceClarityConfig.enabled &&
                  s.voiceClarityConfig.mode == VoiceEnhancementMode.whisperBoost,
            ),
          ),
        );
        final topInset = MediaQuery.paddingOf(context).top;
        return Positioned(
          top: topInset > 0 ? topInset + 12 : 75,
          left: 16,
          right: 16,
          child: AudioQuickSyncBar(
            currentDelayMs: audioConfig.delay,
            onDelayAdjusted: _playerNotifier.setAudioDelay,
            onClose: () => _playerNotifier.toggleQuickAudioSync(false),
            isWhisperBoostEnabled: audioConfig.isWhisperBoost,
            onToggleWhisperBoost: _playerNotifier.toggleWhisperBoost,
            onOpenAdvancedSettings: () {
              _playerNotifier.toggleQuickAudioSync(false);
              _openAudioSheet(ref.read(videoPlayerFamilyProvider(widget.sources)));
            },
          ),
        );
      },
    );
  }

  Widget _buildSeamlessNotice(String notice) {
    final padTop = MediaQuery.of(context).padding.top;
    final topSafe = padTop > 54.0 ? padTop : 54.0;
    return Positioned(
      top: topSafe + 68.0,
      left: 20,
      right: 20,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF00E676).withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 8)],
          ),
          child: Text(notice, style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildReconnectionBanner(String message) {
    final padTop = MediaQuery.of(context).padding.top;
    final topSafe = padTop > 54.0 ? padTop : 54.0;
    return Positioned(
      top: topSafe + 68.0,
      left: 20,
      right: 20,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E28).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6), width: 1),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 10)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amberAccent)),
              const SizedBox(width: 8),
              Flexible(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(Icons.close_rounded, color: Colors.white70, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultiFeedLayer() {
    if (_isScreenLocked) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        final feedState = ref.watch(
          videoPlayerFamilyProvider(widget.sources).select(
            (s) => (
              feeds: s.availableFeeds,
              activeAngle: s.activeFeedAngle ?? CameraAngleType.main,
              showControls: s.showControls,
            ),
          ),
        );

        if (feedState.feeds.isEmpty || !feedState.showControls) {
          return const SizedBox.shrink();
        }

        return Positioned(
          bottom: 90,
          right: 20,
          child: MultiFeedFloatingBar(
            feeds: feedState.feeds,
            activeAngle: feedState.activeAngle,
            onSelectAngle: _playerNotifier.switchCameraAngle,
          ),
        );
      },
    );
  }

  void _openAlternativeSignalsSheet(VideoPlayerState state) {
    if (state.alternativeSignals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay señales alternativas registradas.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    AlternativeSignalsSheet.show(
      context: context, signals: state.alternativeSignals,
      currentSignal: state.alternativeSignals.where((s) => s.streamSource.url == state.currentSource.url).firstOrNull,
      onSelectSignal: (signal) {
        _playerNotifier.switchAlternativeSignal(signal);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Señal conmutada a ${signal.name} (${signal.tier.displayName})'),
            duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  void _openServerSheet(VideoPlayerState state) => ServerSelectorSheet.show(
        context: context, sources: widget.sources,
        currentIndex: state.currentSourceIndex, onSelectServer: _playerNotifier.switchServer,
      );

  void _openAudioSheet(VideoPlayerState state) {
    AudioTrackSheet.show(
      context: context,
      tracks: state.player.state.tracks.audio,
      selectedTrack: state.selectedAudioTrack,
      currentDelayMs: state.audioDelayMs,
      hardwareConfig: state.audioHardwareConfig,
      voiceClarityConfig: state.voiceClarityConfig,
      onSelectTrack: _playerNotifier.setAudioTrack,
      onDelayChanged: _playerNotifier.setAudioDelay,
      onHardwareConfigChanged: _playerNotifier.setAudioHardwareConfig,
      onVoiceClarityChanged: _playerNotifier.setVoiceClarityConfig,
    );
  }

  void _openSubtitleSheet(VideoPlayerState state) {
    SubtitleSettingsSheet.show(
      context: context,
      tracks: state.player.state.tracks.subtitle,
      selectedTrack: state.selectedSubtitleTrack,
      currentDelayMs: state.subtitleDelayMs,
      subtitleStyle: state.subtitleStyle,
      onSelectTrack: _playerNotifier.setSubtitleTrack,
      onDelayChanged: _playerNotifier.setSubtitleDelay,
      onStyleChanged: _playerNotifier.updateSubtitleStyle,
      onSearchOpenSubtitles: () => _openOpenSubtitlesModal(state),
    );
  }

  void _openOpenSubtitlesModal(VideoPlayerState state) {
    final imdbId = widget.seriesImdbId ?? '';
    final isSeries = widget.currentEpisode != null || widget.seriesImdbId != null;
    final sNum = widget.currentEpisode?.seasonNumber ?? 1;
    final eNum = widget.currentEpisode?.episodeNumber ?? 1;
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (_) => SubtitlesSheet(
        title: widget.title, type: isSeries ? 'series' : 'movie',
        imdbId: imdbId.isNotEmpty ? imdbId : widget.title,
        season: isSeries ? sNum : null, episode: isSeries ? eNum : null,
        onSubtitleSelected: (track) async {
          await _playerNotifier.setSubtitleTrack(SubtitleTrack.uri(track.url, title: track.label, language: track.langCode));
        },
      ),
    );
  }

  void _openDisplaySheet(VideoPlayerState state) {
    DisplaySettingsSheet.show(
      context: context,
      currentAspectRatio: state.aspectRatio,
      currentSpeed: state.playbackSpeed,
      currentBufferConfig: state.bufferConfig,
      isHdrToneMappingEnabled: state.isHdrToneMappingEnabled,
      currentHwMode: state.hwAccelerationMode,
      activeDecoderProfile: state.stats.activeDecoderProfile,
      currentAiUpscalingConfig: state.aiUpscalingConfig,
      onAspectRatioChanged: _playerNotifier.setAspectRatio,
      onSpeedChanged: _playerNotifier.setPlaybackSpeed,
      onBufferConfigChanged: _playerNotifier.setBufferConfiguration,
      onHdrToggle: _playerNotifier.toggleHdrToneMapping,
      onHwModeChanged: _playerNotifier.setHardwareAccelerationMode,
      onAiUpscalingChanged: _playerNotifier.setAiUpscalingConfig,
    );
  }
}
