import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../data/services/ios_audio_session_service.dart';
import '../../data/services/ios_pip_service.dart';
import '../../data/services/mpv_video_engine_service.dart';
import '../../domain/entities/media_track_preference.dart';
import '../../data/datasources/subtitle_style_preferences_local_datasource.dart';
import '../../domain/entities/ai_upscaling_config.dart';
import '../../domain/entities/ai_upscaling_mode.dart';
import '../../domain/entities/ai_voice_clarity_config.dart';
import '../../domain/entities/audio_hardware_config.dart';
import '../../domain/entities/audio_hardware_profile.dart';
import '../../domain/entities/hardware_acceleration_mode.dart';
import '../../domain/entities/media_language_preferences.dart';
import '../../domain/entities/player_buffer_config.dart';
import '../../domain/entities/reconnection_state.dart';
import '../../domain/entities/stream_source.dart';
import '../../domain/entities/subtitle_style_config.dart';
import '../../domain/entities/video_aspect_ratio.dart';
import '../../domain/entities/voice_enhancement_mode.dart';
import '../../domain/repositories/media_track_preference_repository.dart';
import '../../domain/services/hardware_decoder_fallback_manager.dart';
import '../../domain/services/i_audio_session_service.dart';
import '../../domain/services/i_native_video_engine_service.dart';
import '../../domain/services/i_pip_service.dart';
import '../../domain/services/player_reconnection_state_machine.dart';
import '../../domain/services/player_telemetry_extractor.dart';
import '../../domain/services/sequential_player_disposal_queue.dart';
import '../../domain/services/track_selector_service.dart';
import 'media_language_preferences_provider.dart';
import 'media_track_preference_providers.dart';
import 'video_player_state.dart';
import '../../../iptv/domain/services/protected_stream_resolver_service.dart';
import '../../../sports/domain/entities/camera_feed_entity.dart';
import '../../../sports/domain/entities/alternative_signal_entity.dart';

final videoPlayerFamilyProvider = NotifierProvider.autoDispose
    .family<VideoPlayerNotifier, VideoPlayerState, List<StreamSource>>(VideoPlayerNotifier.new);

class VideoPlayerNotifier extends Notifier<VideoPlayerState> {
  final List<StreamSource> sources;
  final INativeVideoEngineService _engineService;
  final TrackSelectorService _trackSelectorService;
  final PlayerTelemetryExtractor _telemetryExtractor;
  final PlayerReconnectionStateMachine _reconnectionStateMachine;
  final SequentialPlayerDisposalQueue _disposalQueue;
  final HardwareDecoderFallbackManager _decoderFallbackManager;
  final IAudioSessionService _audioSessionService;
  final IPipService _pipService;
  final MediaTrackPreferenceRepository? _trackPreferenceRepository;
  MediaTrackPreferenceRepository? _effectiveTrackPreferenceRepo;
  final SubtitleStylePreferencesLocalDataSource? _styleStorage;
  SubtitleStylePreferencesLocalDataSource? _effectiveStyleStorage;

  final List<StreamSubscription> _subscriptions = [];
  Timer? _controlsTimer;
  Timer? _bufferStallTimer;
  Timer? _initialLoadTimeoutTimer;
  Timer? _statsTimer;
  Timer? _standbyTimeoutTimer;
  Timer? _freezeCheckTimer;
  StreamSubscription? _standbySubscription;
  int _retryCount = 0;
  int _loadGeneration = 0;
  int _consecutiveFailoverCount = 0;
  static const int _maxRetries = 3;
  bool _isDisposed = false, _hasStartedPlaying = false;
  bool _userSelectedAudio = false, _userSelectedSubtitle = false;
  bool _wasPlayingBeforeInterruption = false;

  static final SequentialPlayerDisposalQueue _globalDisposalQueue = SequentialPlayerDisposalQueue();

  VideoPlayerNotifier(
    this.sources, [
    INativeVideoEngineService? engineService,
    TrackSelectorService? trackSelectorService,
    PlayerTelemetryExtractor? telemetryExtractor,
    PlayerReconnectionStateMachine? reconnectionStateMachine,
    SequentialPlayerDisposalQueue? disposalQueue,
    HardwareDecoderFallbackManager? decoderFallbackManager,
    IAudioSessionService? audioSessionService,
    IPipService? pipService,
    MediaTrackPreferenceRepository? trackPreferenceRepository,
    SubtitleStylePreferencesLocalDataSource? styleStorage,
  ])  : _engineService = engineService ?? const MpvVideoEngineService(),
        _trackSelectorService = trackSelectorService ?? const TrackSelectorService(),
        _telemetryExtractor = telemetryExtractor ?? const PlayerTelemetryExtractor(),
        _reconnectionStateMachine = reconnectionStateMachine ?? PlayerReconnectionStateMachine(),
        _disposalQueue = disposalQueue ?? _globalDisposalQueue,
        _decoderFallbackManager = decoderFallbackManager ?? HardwareDecoderFallbackManager(),
        _audioSessionService = audioSessionService ?? IosAudioSessionService(),
        _pipService = pipService ?? IosPipService(),
        _trackPreferenceRepository = trackPreferenceRepository,
        _styleStorage = styleStorage;

  Player get activePlayer => state.player;
  VideoPlayerState get currentState => state;

  @override
  VideoPlayerState build() {
    assert(sources.isNotEmpty, 'Debe haber al menos una fuente de streaming');

    final player = Player(
      configuration: const PlayerConfiguration(bufferSize: 32 * 1024 * 1024),
    );

    // Inyección de parámetros de aceleración por hardware, anti-stutter y búfer dinámico
    unawaited(_engineService.applyZeroStutterCadence(player));
    unawaited(_engineService.configureHdrAndHardwareDecoding(player, enableHdr: true));
    unawaited(_engineService.applyBufferConfiguration(player, const PlayerBufferConfig()));
    unawaited(_engineService.applyAudioHardwareConfiguration(player, const AudioHardwareConfig.standard()));

    final controller = VideoController(player);

    ref.onDispose(() {
      cleanup();
    });

    final initialPreferences = ref.read(mediaLanguagePreferencesProvider);
    _effectiveTrackPreferenceRepo =
        _trackPreferenceRepository ?? ref.read(mediaTrackPreferenceRepositoryProvider);
    _effectiveStyleStorage =
        _styleStorage ?? ref.read(subtitleStylePreferencesLocalDataSourceProvider);
    ref.listen<MediaLanguagePreferences>(
      mediaLanguagePreferencesProvider,
      (_, next) => updateLanguagePreferences(next),
    );

    final initialState = VideoPlayerState(
      player: player,
      controller: controller,
      sources: sources,
      isBuffering: true,
      languagePreferences: initialPreferences,
      bufferConfig: const PlayerBufferConfig.iosLiveStream(),
    );

    _setupListeners(player);
    _setupAudioSession();
    _startStatsTimer();
    _startFreezeCheckTimer();

    Future.microtask(() {
      _loadPersistedSubtitleStyle(player);
      _loadSource(0);
    });
    _startControlsTimer();

    return initialState;
  }

  void _setupAudioSession() {
    _audioSessionService.initialize(
      onInterruptionBegan: () {
        if (!_isDisposed && state.isPlaying) {
          _wasPlayingBeforeInterruption = true;
          state.player.pause();
        }
      },
      onInterruptionEnded: () {
        if (!_isDisposed && _wasPlayingBeforeInterruption) {
          _wasPlayingBeforeInterruption = false;
          state.player.play();
        }
      },
      onHeadphonesDisconnected: () {
        if (!_isDisposed && state.isPlaying) {
          state.player.pause();
        }
      },
    );
  }

  void _startFreezeCheckTimer() {
    _freezeCheckTimer?.cancel();
    _freezeCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isDisposed) return;
      if (!state.isPlaying || state.isFailingOver || !state.hasRenderedFirstFrame || state.isBuffering) return;

      final updated = _reconnectionStateMachine.checkFreezeAndTransition(
        isPlaying: state.isPlaying,
        isPaused: !state.isPlaying,
      );

      if (updated.isReconnecting && updated.attempt != state.reconnectionState.attempt) {
        _executeSilentReconnection(updated);
      } else if (updated.isExhausted && !state.reconnectionState.isExhausted) {
        _executeSilentReconnection(updated);
      }
    });
  }

  Future<void> _executeSilentReconnection(ReconnectionState reconnectState) async {
    state = state.copyWith(
      reconnectionState: reconnectState,
      isBuffering: true,
    );

    final expectedSourceUrl = state.currentSource.url;
    await Future<void>.delayed(reconnectState.backoffDuration);
    if (_isDisposed ||
        (_reconnectionStateMachine.status != ReconnectionStatus.reconnecting &&
         _reconnectionStateMachine.status != ReconnectionStatus.exhausted) ||
        reconnectState.attempt != state.reconnectionState.attempt ||
        expectedSourceUrl != state.currentSource.url) {
      return;
    }

    if (reconnectState.isExhausted || (state.hasAlternativeSources && reconnectState.attempt >= 1)) {
      if (state.hasAlternativeSources) {
        nextServer(isAutoFailover: true);
      } else {
        state = state.copyWith(
          errorMessage: 'Señal interrumpida tras ${reconnectState.attempt} intentos. Pulsa reintentar.',
          isBuffering: false,
          showControls: true,
          reconnectionState: reconnectState,
        );
      }
      return;
    }

    final source = state.currentSource;
    try {
      final isLive = state.duration == Duration.zero;
      await state.player.open(
        Media(
          source.url,
          httpHeaders: source.headerProfile.toMap(),
          start: isLive ? null : state.position,
        ),
        play: true,
      );
    } catch (_) {
      _reconnectionStateMachine.triggerSilentReconnection();
    }
  }

  Future<void> _handleHardwareDecoderFailure() async {
    final newMode = await _decoderFallbackManager.executeFallback(
      player: state.player,
      engineService: _engineService,
      streamUrl: state.currentSource.url,
    );
    state = state.copyWith(
      hwAccelerationMode: newMode,
      isFallbackToSoftwareActive: true,
      seamlessNotice: 'Decodificación por Software activada (compatibilidad iOS)',
    );
    await _loadSource(state.currentSourceIndex);
  }

  Future<void> togglePip() async {
    final available = await _pipService.isPipAvailable();
    if (!available) return;
    if (state.isPipActive) {
      final stopped = await _pipService.stopPictureInPicture();
      if (stopped) state = state.copyWith(isPipActive: false);
    } else {
      final started = await _pipService.startPictureInPicture();
      if (started) state = state.copyWith(isPipActive: true);
    }
  }

  void _setupListeners(Player player) {
    _listenPlaybackState(player);
    _listenPositionAndMetrics(player);
    _listenTracks(player);
    _listenErrors(player);
  }

  void _listenPlaybackState(Player player) {
    _subscriptions.add(
      player.stream.playing.listen((isPlaying) {
        if (_isDisposed) return;
        state = state.copyWith(isPlaying: isPlaying);
        if (isPlaying) {
          _hasStartedPlaying = true;
          _initialLoadTimeoutTimer?.cancel();
          _bufferStallTimer?.cancel();
          Future.delayed(const Duration(milliseconds: 250), () {
            if (_isDisposed) return;
            final w = state.player.state.width;
            if (state.isPlaying && (state.position > Duration.zero || (w != null && w > 0))) {
              state = state.copyWith(
                hasRenderedFirstFrame: true,
                isBuffering: false,
                isFailingOver: false,
                clearError: true,
              );
            }
          });
        }
      }),
    );

    _subscriptions.add(
      player.stream.buffering.listen((isBuffering) {
        if (_isDisposed) return;
        if (!isBuffering) {
          _hasStartedPlaying = true;
          _bufferStallTimer?.cancel();
          _initialLoadTimeoutTimer?.cancel();
          state = state.copyWith(
            hasRenderedFirstFrame: true,
            isBuffering: false,
            isFailingOver: false,
            clearError: true,
          );
        } else {
          state = state.copyWith(isBuffering: true);
          if (_hasStartedPlaying) {
            _onBufferStalled();
          }
        }
      }),
    );
  }

  void _listenPositionAndMetrics(Player player) {
    _subscriptions.add(
      player.stream.position.listen((position) {
        if (_isDisposed) return;
        _hasStartedPlaying = true;
        _initialLoadTimeoutTimer?.cancel();
        _bufferStallTimer?.cancel();
        final updatedFsm = _reconnectionStateMachine.onPositionAdvanced(position);
        state = state.copyWith(
          hasRenderedFirstFrame: true,
          isBuffering: false,
          isFailingOver: false,
          clearError: true,
          position: position,
          reconnectionState: updatedFsm,
        );
      }),
    );

    _subscriptions.add(
      player.stream.duration.listen((duration) {
        if (_isDisposed) return;
        state = state.copyWith(duration: duration);
      }),
    );

    _subscriptions.add(
      player.stream.width.listen((width) {
        if (_isDisposed) return;
        if (width != null && width > 0) {
          _retryCount = 0;
          _consecutiveFailoverCount = 0;
          _hasStartedPlaying = true;
          _initialLoadTimeoutTimer?.cancel();
          _bufferStallTimer?.cancel();
          state = state.copyWith(
            hasRenderedFirstFrame: true,
            isBuffering: false,
            isFailingOver: false,
            clearError: true,
          );
        }
      }),
    );
  }

  void _listenTracks(Player player) {
    _subscriptions.add(
      player.stream.track.listen((track) {
        if (_isDisposed) return;
        state = state.copyWith(
          selectedAudioTrack: track.audio,
          selectedSubtitleTrack: track.subtitle,
        );
      }),
    );

    _subscriptions.add(
      player.stream.tracks.listen((tracks) {
        if (_isDisposed) return;
        _applyAutomaticTrackSelection(tracks);
      }),
    );
  }

  String get _currentMediaKey {
    if (sources.isEmpty) return '';
    final primary = sources.first;
    return primary.label.isNotEmpty ? primary.label : primary.url;
  }

  Future<void> _persistCurrentTrackPreferences() async {
    final mediaKey = _currentMediaKey;
    final repo = _effectiveTrackPreferenceRepo;
    if (mediaKey.isEmpty || repo == null) return;

    try {
      final isSubEnabled = state.selectedSubtitleTrack != null &&
          state.selectedSubtitleTrack != SubtitleTrack.no() &&
          state.selectedSubtitleTrack?.id != 'no';

      await repo.savePreference(
        mediaKey: mediaKey,
        audioLanguage: state.selectedAudioTrack?.language,
        audioTitle: state.selectedAudioTrack?.title,
        subtitleLanguage: isSubEnabled ? state.selectedSubtitleTrack?.language : null,
        subtitleTitle: isSubEnabled ? state.selectedSubtitleTrack?.title : null,
        isSubtitleEnabled: isSubEnabled,
      );
    } catch (_) {}
  }

  Future<void> _applyAutomaticTrackSelection(Tracks tracks) async {
    final mediaKey = _currentMediaKey;
    MediaTrackPreference? savedPref;
    if (mediaKey.isNotEmpty && _effectiveTrackPreferenceRepo != null) {
      try {
        savedPref = await _effectiveTrackPreferenceRepo?.getPreference(mediaKey);
      } catch (_) {}
    }

    if (savedPref != null) {
      final activeAudio = await _resolveAudioSelection(tracks, savedPref);
      await _resolveSubtitleSelection(tracks, activeAudio, savedPref);
      return;
    }

    final decision = _trackSelectorService.resolveTracks(
      audioTracks: tracks.audio,
      subtitleTracks: tracks.subtitle,
      preferences: state.languagePreferences,
    );

    if (!_userSelectedAudio && decision.audioTrack != null) {
      if (decision.audioTrack != state.player.state.track.audio &&
          decision.audioTrack?.id != state.selectedAudioTrack?.id) {
        await setAudioTrack(decision.audioTrack!, isUserAction: false);
      }
    } else if (_userSelectedAudio && state.selectedAudioTrack != null && tracks.audio.isNotEmpty) {
      final match = tracks.audio.where((t) =>
        (t.language != null && t.language == state.selectedAudioTrack?.language) ||
        (t.title != null && t.title == state.selectedAudioTrack?.title)
      ).firstOrNull;
      if (match != null && match.id != state.player.state.track.audio.id) {
        await setAudioTrack(match, isUserAction: false);
      }
    }

    if (!_userSelectedSubtitle && decision.subtitleTrack != null) {
      if (decision.subtitleTrack != state.player.state.track.subtitle &&
          decision.subtitleTrack?.id != state.selectedSubtitleTrack?.id) {
        await setSubtitleTrack(decision.subtitleTrack!, isUserAction: false);
      }
    } else if (_userSelectedSubtitle && state.selectedSubtitleTrack != null && tracks.subtitle.isNotEmpty) {
      final isNone = state.selectedSubtitleTrack == SubtitleTrack.no() ||
          state.selectedSubtitleTrack?.id == 'no';
      if (!isNone) {
        final match = tracks.subtitle.where((t) =>
          (t.language != null && t.language == state.selectedSubtitleTrack?.language) ||
          (t.title != null && t.title == state.selectedSubtitleTrack?.title)
        ).firstOrNull;
        if (match != null && match.id != state.player.state.track.subtitle.id) {
          await setSubtitleTrack(match, isUserAction: false);
        }
      }
    }
  }

  Future<AudioTrack?> _resolveAudioSelection(
    Tracks tracks,
    MediaTrackPreference? savedPref,
  ) async {
    AudioTrack? activeAudio = state.selectedAudioTrack;
    if (_userSelectedAudio || tracks.audio.isEmpty) return activeAudio;

    AudioTrack? targetAudio;
    if (savedPref != null) {
      targetAudio = tracks.audio.where((t) {
        final l = t.language?.toLowerCase().trim();
        final title = t.title?.toLowerCase().trim();
        final sl = savedPref.selectedAudioLanguage?.toLowerCase().trim();
        final st = savedPref.selectedAudioTitle?.toLowerCase().trim();
        return (sl != null && sl.isNotEmpty && l == sl) ||
            (st != null && st.isNotEmpty && title == st);
      }).firstOrNull;
    }

    final resolved = targetAudio ??
        _trackSelectorService.selectBestAudioTrack(
          tracks.audio,
          state.languagePreferences,
        );

    if (resolved != null &&
        resolved != state.player.state.track.audio &&
        resolved.id != state.selectedAudioTrack?.id) {
      activeAudio = resolved;
      await setAudioTrack(resolved, isUserAction: false);
    }
    return activeAudio;
  }

  Future<void> _resolveSubtitleSelection(
    Tracks tracks,
    AudioTrack? activeAudio,
    MediaTrackPreference? savedPref,
  ) async {
    if (_userSelectedSubtitle || tracks.subtitle.isEmpty) return;

    SubtitleTrack? targetSub;
    if (savedPref != null) {
      if (!savedPref.isSubtitleEnabled) {
        targetSub = SubtitleTrack.no();
      } else {
        targetSub = tracks.subtitle.where((t) {
          final l = t.language?.toLowerCase().trim();
          final title = t.title?.toLowerCase().trim();
          final sl = savedPref.selectedSubtitleLanguage?.toLowerCase().trim();
          final st = savedPref.selectedSubtitleTitle?.toLowerCase().trim();
          return (sl != null && sl.isNotEmpty && l == sl) ||
              (st != null && st.isNotEmpty && title == st);
        }).firstOrNull;
      }
    }

    final resolved = targetSub ??
        _trackSelectorService.selectBestSubtitleTrack(
          tracks.subtitle,
          activeAudio,
          state.languagePreferences,
        );

    if (resolved != null &&
        resolved != state.player.state.track.subtitle &&
        resolved.id != state.selectedSubtitleTrack?.id) {
      await setSubtitleTrack(resolved, isUserAction: false);
    }
  }

  void _listenErrors(Player player) {
    _subscriptions.add(
      player.stream.error.listen((error) {
        if (_isDisposed) return;
        if (_decoderFallbackManager.shouldTriggerSoftwareFallback(
          errorMessage: error,
          currentMode: state.hwAccelerationMode,
          streamUrl: state.currentSource.url,
        )) {
          _handleHardwareDecoderFailure();
          return;
        }
        _handlePlaybackError(error);
      }),
    );
  }

  void _onBufferStalled() {
    _bufferStallTimer?.cancel();
    _bufferStallTimer = Timer(const Duration(seconds: 5), () {
      if (state.isBuffering &&
          state.hasAlternativeSources &&
          !state.isPrewarmingStandby &&
          !state.isFailingOver) {
        final nextIdx = (state.currentSourceIndex + 1) % state.sources.length;
        state = state.copyWith(
          seamlessNotice:
              'Auto-Healing: Conmutando a señal alternativa (${nextIdx + 1}/${state.sources.length})...',
        );
        _prewarmStandbyPlayer(nextIdx);
      }
    });
  }

  Future<void> _prewarmStandbyPlayer(int targetIndex) async {
    final nextSource = state.sources[targetIndex];
    state = state.copyWith(isPrewarmingStandby: true);

    try {
      final standby = Player(
        configuration: const PlayerConfiguration(bufferSize: 32 * 1024 * 1024),
      );
      unawaited(_engineService.applyZeroStutterCadence(standby));
      unawaited(_engineService.configureHardwareAcceleration(
        standby,
        mode: state.hwAccelerationMode,
        enableHdr: state.isHdrToneMappingEnabled,
        toneMapping: state.isHdrToneMappingEnabled ? 'spline' : 'auto',
      ));
      unawaited(_engineService.applyBufferConfiguration(standby, state.bufferConfig));
      unawaited(_engineService.applyAiUpscalingConfiguration(standby, state.aiUpscalingConfig));
      unawaited(_engineService.applyAudioHardwareConfiguration(standby, state.audioHardwareConfig));

      final standbyCtrl = VideoController(standby);
      await standby.setVolume(0);

      _standbySubscription?.cancel();
      _standbyTimeoutTimer?.cancel();

      _standbyTimeoutTimer = Timer(const Duration(seconds: 10), () {
        _standbySubscription?.cancel();
        if (!_isDisposed) {
          state = state.copyWith(clearStandby: true, isPrewarmingStandby: false);
        }
        try {
          standby.stop();
          standby.dispose();
        } catch (_) {}
      });

      _standbySubscription = standby.stream.buffering.listen((isBuffering) {
        if (!isBuffering && standby.state.playing) {
          _standbyTimeoutTimer?.cancel();
          _standbySubscription?.cancel();
          _executeSeamlessSwap(targetIndex, standby, standbyCtrl);
        }
      });

      state = state.copyWith(
        standbyPlayer: standby,
        standbyController: standbyCtrl,
      );

      await standby.open(
        Media(nextSource.url, httpHeaders: nextSource.headerProfile.toMap()),
        play: true,
      );
    } catch (_) {
      state = state.copyWith(clearStandby: true, isPrewarmingStandby: false);
    }
  }

  Future<void> _executeSeamlessSwap(
    int newIndex,
    Player newPlayer,
    VideoController newController,
  ) async {
    if (_isDisposed) {
      try {
        newPlayer.setVolume(0);
        newPlayer.stop();
        newPlayer.dispose();
      } catch (_) {}
      return;
    }

    await newPlayer.setVolume(100);

    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();

    final oldPlayer = state.player;
    _disposePlayerSafely(oldPlayer);

    state = state.copyWith(
      player: newPlayer,
      controller: newController,
      clearStandby: true,
      currentSourceIndex: newIndex,
      isPrewarmingStandby: false,
      hasRenderedFirstFrame: true,
      isBuffering: false,
      clearError: true,
      seamlessNotice: 'Transición invisible: Espejo ${newIndex + 1} conectado sin cortes',
    );

    _setupListeners(newPlayer);
    unawaited(_engineService.applyBufferConfiguration(newPlayer, state.bufferConfig));
    unawaited(_engineService.applySubtitleConfiguration(newPlayer, state.subtitleStyle));
    unawaited(_engineService.applyAudioHardwareConfiguration(newPlayer, state.audioHardwareConfig));

    if (state.selectedAudioTrack != null) {
      unawaited(newPlayer.setAudioTrack(state.selectedAudioTrack!));
      if (state.selectedAudioTrack!.id.isNotEmpty && state.selectedAudioTrack!.id != 'no') {
        unawaited(_engineService.setProperty(newPlayer, 'aid', state.selectedAudioTrack!.id));
      }
    }
    if (state.selectedSubtitleTrack != null) {
      unawaited(newPlayer.setSubtitleTrack(state.selectedSubtitleTrack!));
      final isNone = state.selectedSubtitleTrack == SubtitleTrack.no() ||
          state.selectedSubtitleTrack!.id == 'no';
      unawaited(_engineService.setProperty(newPlayer, 'sub-visibility', isNone ? 'no' : 'yes'));
      if (!isNone && state.selectedSubtitleTrack!.id.isNotEmpty) {
        unawaited(_engineService.setProperty(newPlayer, 'sid', state.selectedSubtitleTrack!.id));
      }
    }

    Future.delayed(const Duration(seconds: 3), () {
      if (!_isDisposed) {
        state = state.copyWith(clearNotice: true);
      }
    });
  }

  Future<void> _loadSource(int index) async {
    if (_isDisposed) return;
    if (index < 0 || index >= state.sources.length) return;
    final source = state.sources[index];
    if (source.url.trim().isEmpty) {
      _bufferStallTimer?.cancel();
      _initialLoadTimeoutTimer?.cancel();
      _freezeCheckTimer?.cancel();
      state = state.copyWith(
        isBuffering: false,
        isPlaying: false,
        errorMessage: 'URL de señal no disponible',
      );
      return;
    }
    _hasStartedPlaying = false;
    if (index == 0 && !state.hasRenderedFirstFrame) {
      _userSelectedAudio = false;
      _userSelectedSubtitle = false;
    }
    _bufferStallTimer?.cancel();
    _initialLoadTimeoutTimer?.cancel();
    _reconnectionStateMachine.reset();

    if (_decoderFallbackManager.isSoftwareOnly(source.url) &&
        state.hwAccelerationMode != HardwareAccelerationMode.software) {
      await _engineService.setProperty(state.player, 'hwdec', 'no');
      state = state.copyWith(
        hwAccelerationMode: HardwareAccelerationMode.software,
        isFallbackToSoftwareActive: true,
      );
    }

    final timeoutDuration = state.sources.length > 1
        ? const Duration(seconds: 5)
        : const Duration(seconds: 8);
    _initialLoadTimeoutTimer = Timer(timeoutDuration, () {
      if (!_isDisposed &&
          !_hasStartedPlaying &&
          !state.hasRenderedFirstFrame &&
          !state.isPlaying) {
        if (state.sources.length > 1) {
          _handlePlaybackError('Servidor ${index + 1} no responde a tiempo');
        } else {
          _handlePlaybackError('Tiempo de conexión superado');
        }
      }
    });

    try {
      state = state.copyWith(
        currentSourceIndex: index,
        isBuffering: true,
        hasRenderedFirstFrame: false,
        clearError: true,
        clearNotice: true,
        reconnectionState: _reconnectionStateMachine.state,
      );

      final int generation = ++_loadGeneration;
      String playUrl = source.url;
      Map<String, String> playHeaders = source.headerProfile.toMap();
      try {
        const resolver = ProtectedStreamResolverService();
        final resolved =
            await resolver.resolve(source.url, headers: playHeaders);
        if (_isDisposed || generation != _loadGeneration) return;
        playUrl = resolved.resolvedUrl;
        if (resolved.headers.isNotEmpty) {
          playHeaders = {...resolved.headers, ...source.headerProfile.toMap()};
        }
      } catch (_) {
        // Fallback resiliente al stream original
      }
      if (_isDisposed || generation != _loadGeneration) return;

      await state.player.open(
        Media(
          playUrl,
          httpHeaders: playHeaders,
        ),
        play: true,
      );

      if (_isDisposed) {
        try {
          state.player.setVolume(0);
          state.player.pause();
          state.player.stop();
        } catch (_) {}
        return;
      }
    } catch (e) {
      if (!_isDisposed) {
        _handlePlaybackError(e.toString());
      }
    }
  }

  void _handlePlaybackError(String error) {
    if (_isDisposed) return;
    if ((state.player.state.playing || _hasStartedPlaying || state.isPlaying) &&
        state.hasRenderedFirstFrame) {
      return;
    }

    _initialLoadTimeoutTimer?.cancel();

    if (state.sources.length > 1 &&
        state.currentSourceIndex + 1 < state.sources.length) {
      final nextIndex = state.currentSourceIndex + 1;
      _retryCount = 0;
      state = state.copyWith(
        currentSourceIndex: nextIndex,
        isFailingOver: true,
        errorMessage:
            'Auto-Healing: Conmutando automáticamente a señal alternativa ${nextIndex + 1}...',
        seamlessNotice:
            'Auto-Healing: Conmutando a señal alternativa ${nextIndex + 1}...',
      );

      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) {
          state = state.copyWith(isFailingOver: false);
          _loadSource(nextIndex);
        }
      });
      return;
    }

    if (_retryCount < _maxRetries) {
      _retryCount++;
      state = state.copyWith(
        isFailingOver: true,
        errorMessage: 'Reconectando señal (Intento $_retryCount/$_maxRetries)...',
      );

      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!_isDisposed && !state.player.state.playing) {
          _loadSource(state.currentSourceIndex);
        }
      });
      return;
    }

    _retryCount = 0;
    state = state.copyWith(
      errorMessage: 'Error de transmisión: $error. Puedes probar otro servidor o reintentar.',
      isBuffering: false,
      isFailingOver: false,
    );
  }

  void retryCurrentSource() {
    _retryCount = 0;
    _loadSource(state.currentSourceIndex);
  }

  void retryCurrentServer() => retryCurrentSource();

  void nextServer({bool isAutoFailover = false}) {
    if (state.sources.isEmpty) return;
    if (isAutoFailover) {
      _consecutiveFailoverCount++;
      if (_consecutiveFailoverCount >= state.sources.length) {
        _consecutiveFailoverCount = 0;
        state = state.copyWith(
          errorMessage:
              'No se ha podido conectar con ninguno de los ${state.sources.length} servidores espejo disponibles. Pulsa reintentar.',
          isBuffering: false,
          showControls: true,
        );
        return;
      }
    } else {
      _consecutiveFailoverCount = 0;
    }
    _retryCount = 0;
    _loadSource((state.currentSourceIndex + 1) % state.sources.length);
  }

  void previousServer() {
    if (state.sources.isEmpty) return;
    _retryCount = 0;
    _loadSource((state.currentSourceIndex - 1 + state.sources.length) % state.sources.length);
  }

  void switchServer(int index) {
    if (index >= 0 && index < state.sources.length && index != state.currentSourceIndex) {
      _retryCount = 0;
      _loadSource(index);
    }
  }

  void setMultiFeeds(List<CameraFeedEntity> feeds, {CameraAngleType? initialAngle}) {
    state = state.copyWith(
      availableFeeds: feeds,
      activeFeedAngle: initialAngle ?? (feeds.isNotEmpty ? feeds.first.angleType : null),
    );
  }

  void switchCameraAngle(CameraAngleType angleType) {
    if (state.activeFeedAngle == angleType) return;
    final feed = state.availableFeeds.where((f) => f.angleType == angleType).firstOrNull;
    if (feed == null) return;

    state = state.copyWith(activeFeedAngle: angleType);
    _switchToStreamSource(feed.streamSource);
  }

  void setAlternativeSignals(List<AlternativeSignalEntity> signals) {
    state = state.copyWith(alternativeSignals: signals);
  }

  void switchAlternativeSignal(AlternativeSignalEntity signal) {
    state = state.copyWith(activeSignalTier: signal.tier);
    _switchToStreamSource(signal.streamSource);
  }

  void _switchToStreamSource(StreamSource source) {
    final existingIndex = state.sources.indexWhere((s) => s.url == source.url);
    if (existingIndex >= 0) {
      switchServer(existingIndex);
    } else {
      final updatedSources = [...state.sources, source];
      state = state.copyWith(sources: updatedSources);
      _loadSource(updatedSources.length - 1);
    }
  }

  void setPlaybackSpeed(double speed) {
    state.player.setRate(speed);
    state = state.copyWith(playbackSpeed: speed);
    _resetControlsTimer();
  }

  void playOrPause() {
    state.player.playOrPause();
    _resetControlsTimer();
  }

  void seek(Duration position) {
    state.player.seek(position);
    _resetControlsTimer();
  }

  void seekRelative(Duration offset) {
    final target = state.position + offset;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (state.duration > Duration.zero && target > state.duration ? state.duration : target);
    seek(clamped);
  }

  void toggleFitMode() {
    final nextIndex = (state.aspectRatio.index + 1) % VideoAspectRatio.values.length;
    unawaited(setAspectRatio(VideoAspectRatio.values[nextIndex]));
  }

  // --- Métodos de Reproductor Multimedia Avanzado (Prompt 70) ---

  Future<void> setAudioTrack(AudioTrack track, {bool isUserAction = true}) async {
    if (isUserAction) {
      _userSelectedAudio = true;
    }
    await state.player.setAudioTrack(track);
    if (track.id.isNotEmpty && track.id != 'no') {
      await _engineService.setProperty(state.player, 'aid', track.id);
    }
    state = state.copyWith(selectedAudioTrack: track);
    if (isUserAction) {
      _resetControlsTimer();
      unawaited(_persistCurrentTrackPreferences());
    }
  }

  Future<void> setAudioDelay(double delayMs) async {
    final clamped = delayMs.clamp(AudioHardwareConfig.minDelayMs, AudioHardwareConfig.maxDelayMs);
    final updated = state.audioHardwareConfig.copyWith(delayMs: clamped);
    await _engineService.setAudioDelay(state.player, clamped);
    state = state.copyWith(audioDelayMs: clamped, audioHardwareConfig: updated);
    _resetControlsTimer();
  }

  Future<void> nudgeAudioDelay(double deltaMs) async {
    final updated = (state.audioDelayMs + deltaMs).clamp(
      AudioHardwareConfig.minDelayMs,
      AudioHardwareConfig.maxDelayMs,
    );
    await setAudioDelay(updated);
  }

  Future<void> setAudioHardwareConfig(AudioHardwareConfig config) async {
    await _engineService.applyAudioHardwareConfiguration(state.player, config);
    state = state.copyWith(
      audioHardwareConfig: config,
      audioDelayMs: config.delayMs,
      voiceClarityConfig: config.voiceClarity,
    );
    _resetControlsTimer();
  }

  Future<void> setAudioHardwareProfile(AudioHardwareProfile profile) async =>
      setAudioHardwareConfig(state.audioHardwareConfig.copyWith(
        profile: profile,
        delayMs: profile.defaultDelayMs,
      ));

  Future<void> toggleDialogueEnhancement([bool? enabled]) async => setAudioHardwareConfig(
      state.audioHardwareConfig.copyWith(dialogueEnhancement: enabled ?? !state.audioHardwareConfig.dialogueEnhancement));

  Future<void> togglePassthrough([bool? enabled]) async => setAudioHardwareConfig(
      state.audioHardwareConfig.copyWith(passthrough: enabled ?? !state.audioHardwareConfig.passthrough));

  Future<void> setVoiceClarityConfig(AiVoiceClarityConfig config) async {
    await setAudioHardwareConfig(state.audioHardwareConfig.copyWith(voiceClarity: config));
    state = state.copyWith(voiceClarityConfig: config);
  }

  Future<void> toggleVoiceClarity([bool? enabled]) async {
    final target = enabled ?? !state.voiceClarityConfig.enabled;
    final updated = target
        ? (state.voiceClarityConfig.mode == VoiceEnhancementMode.off
            ? const AiVoiceClarityConfig.whisperBoost()
            : state.voiceClarityConfig.copyWith(enabled: true))
        : state.voiceClarityConfig.copyWith(enabled: false);
    await setVoiceClarityConfig(updated);
  }

  Future<void> setVoiceEnhancementMode(VoiceEnhancementMode mode) async =>
      setVoiceClarityConfig(AiVoiceClarityConfig.forMode(mode));

  Future<void> setVoiceClarityIntensity(double intensity) async =>
      setVoiceClarityConfig(state.voiceClarityConfig.copyWith(intensity: intensity, enabled: true));

  Future<void> toggleWhisperBoost() async {
    final isWhisper = state.voiceClarityConfig.enabled && state.voiceClarityConfig.mode == VoiceEnhancementMode.whisperBoost;
    await setVoiceClarityConfig(isWhisper ? const AiVoiceClarityConfig.off() : const AiVoiceClarityConfig.whisperBoost());
  }

  void toggleQuickAudioSync([bool? visible]) {
    final target = visible ?? !state.isQuickAudioSyncVisible;
    state = state.copyWith(
      isQuickAudioSyncVisible: target,
      isQuickSubtitleSyncVisible: target ? false : state.isQuickSubtitleSyncVisible,
    );
    _resetControlsTimer();
  }

  Future<void> setSubtitleTrack(SubtitleTrack track, {bool isUserAction = true}) async {
    if (isUserAction) {
      _userSelectedSubtitle = true;
    }
    await state.player.setSubtitleTrack(track);
    final isNone = track == SubtitleTrack.no() || track.id == 'no';
    if (isNone) {
      await _engineService.setProperty(state.player, 'sid', 'no');
      await _engineService.setProperty(state.player, 'sub-visibility', 'no');
    } else {
      if (track.id.isNotEmpty) {
        await _engineService.setProperty(state.player, 'sid', track.id);
      }
      await _engineService.setProperty(state.player, 'sub-visibility', 'yes');
      await _engineService.applySubtitleConfiguration(state.player, state.subtitleStyle);
    }
    state = state.copyWith(selectedSubtitleTrack: track);
    if (isUserAction) {
      _resetControlsTimer();
      unawaited(_persistCurrentTrackPreferences());
    }
  }

  Future<void> setSubtitleDelay(double delayMs) async {
    final updatedStyle = state.subtitleStyle.copyWith(delayMs: delayMs);
    await _engineService.applySubtitleConfiguration(state.player, updatedStyle);
    state = state.copyWith(subtitleDelayMs: delayMs, subtitleStyle: updatedStyle);
    _resetControlsTimer();
  }

  Future<void> nudgeSubtitleDelay(double deltaMs) async {
    final updated = (state.subtitleDelayMs + deltaMs).clamp(-10000.0, 10000.0);
    await setSubtitleDelay(updated);
  }

  void toggleQuickSubtitleSync([bool? visible]) {
    final target = visible ?? !state.isQuickSubtitleSyncVisible;
    state = state.copyWith(
      isQuickSubtitleSyncVisible: target,
      isQuickAudioSyncVisible: target ? false : state.isQuickAudioSyncVisible,
    );
  }

  void updateLanguagePreferences(MediaLanguagePreferences preferences) {
    state = state.copyWith(languagePreferences: preferences);
    final currentTracks = state.player.state.tracks;
    if (currentTracks.audio.isEmpty && currentTracks.subtitle.isEmpty) return;
    final decision = _trackSelectorService.resolveTracks(
      audioTracks: currentTracks.audio,
      subtitleTracks: currentTracks.subtitle,
      preferences: preferences,
    );
    if (decision.audioTrack != null && decision.audioTrack != state.player.state.track.audio) {
      setAudioTrack(decision.audioTrack!, isUserAction: false);
    }
    if (decision.subtitleTrack != null && decision.subtitleTrack != state.player.state.track.subtitle) {
      setSubtitleTrack(decision.subtitleTrack!, isUserAction: false);
    }
  }

  Future<void> _loadPersistedSubtitleStyle(Player player) async {
    try {
      final style = await _effectiveStyleStorage?.loadStyle();
      if (!_isDisposed && style != null) {
        state = state.copyWith(subtitleStyle: style, subtitleDelayMs: style.delayMs);
        await _engineService.applySubtitleConfiguration(player, style);
      }
    } catch (_) {}
  }

  Future<void> updateSubtitleStyle(SubtitleStyleConfig style) async {
    await _engineService.applySubtitleConfiguration(state.player, style);
    state = state.copyWith(subtitleStyle: style, subtitleDelayMs: style.delayMs);
    _resetControlsTimer();
    try {
      unawaited(_effectiveStyleStorage?.saveStyle(style));
    } catch (_) {}
  }

  Future<void> setAspectRatio(VideoAspectRatio ratio) async {
    state = state.copyWith(aspectRatio: ratio);
    _resetControlsTimer();
    final aspectOverride = switch (ratio) {
      VideoAspectRatio.fill16x9 => '16:9',
      VideoAspectRatio.zoom21x9 => '21:9',
      VideoAspectRatio.standard4x3 => '4:3',
      _ => '-1',
    };
    final panscan = switch (ratio) {
      VideoAspectRatio.cover => '1.0',
      VideoAspectRatio.zoom21x9 => '1.0',
      _ => '0.0',
    };
    await _engineService.setProperty(state.player, 'video-aspect-override', aspectOverride);
    await _engineService.setProperty(state.player, 'panscan', panscan);
  }

  void setBrightness(double level) =>
      state = state.copyWith(brightness: level.clamp(0.0, 1.0));

  void toggleStatsOverlay() {
    state = state.copyWith(isStatsOverlayVisible: !state.isStatsOverlayVisible);
    _resetControlsTimer();
  }

  Future<void> setAiUpscalingIntensity(double intensity) async =>
      setAiUpscalingConfig(state.aiUpscalingConfig.copyWith(intensity: intensity));

  Future<void> setVolume(double level) async {
    final clamped = level.clamp(0.0, 1.5);
    await state.player.setVolume((clamped * 100.0).clamp(0.0, 100.0));
    state = state.copyWith(volume: clamped);
  }

  Future<void> setBufferConfiguration(PlayerBufferConfig config) async {
    await _engineService.applyBufferConfiguration(state.player, config);
    state = state.copyWith(bufferConfig: config);
    _resetControlsTimer();
  }

  Future<void> setHardwareAccelerationMode(HardwareAccelerationMode mode) async {
    await _engineService.configureHardwareAcceleration(
      state.player,
      mode: mode,
      enableHdr: state.isHdrToneMappingEnabled,
      toneMapping: state.isHdrToneMappingEnabled ? 'spline' : 'auto',
    );
    state = state.copyWith(
      hwAccelerationMode: mode,
      stats: state.stats.copyWith(hwAccelerationMode: mode),
    );
    _resetControlsTimer();
  }

  Future<void> toggleHdrToneMapping([bool? enabled]) async {
    final target = enabled ?? !state.isHdrToneMappingEnabled;
    await _engineService.configureHardwareAcceleration(
      state.player,
      mode: state.hwAccelerationMode,
      enableHdr: target,
      toneMapping: target ? 'spline' : 'auto',
    );
    state = state.copyWith(isHdrToneMappingEnabled: target);
    _resetControlsTimer();
  }

  Future<void> setAiUpscalingConfig(AiUpscalingConfig config) async {
    await _engineService.applyAiUpscalingConfiguration(state.player, config);
    state = state.copyWith(
      aiUpscalingConfig: config,
      stats: state.stats.copyWith(
        isAiUpscalingActive: config.enabled && config.mode.isAiActive,
        aiUpscalingModeName: config.mode.displayName,
        aiUpscalingIntensity: config.intensity,
      ),
    );
    _resetControlsTimer();
  }

  Future<void> toggleAiUpscaling([bool? enabled]) async {
    final target = enabled ?? !state.aiUpscalingConfig.enabled;
    final updated = state.aiUpscalingConfig.copyWith(
      enabled: target,
      mode: target && state.aiUpscalingConfig.mode == AiUpscalingMode.off
          ? AiUpscalingMode.balanced
          : null,
    );
    await setAiUpscalingConfig(updated);
  }

  Future<void> setAiUpscalingMode(AiUpscalingMode mode) async {
    final updated = state.aiUpscalingConfig.copyWith(
      mode: mode,
      enabled: mode != AiUpscalingMode.off,
    );
    await setAiUpscalingConfig(updated);
  }

  void _startStatsTimer() {
    _statsTimer?.cancel();
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isDisposed) return;
      _updateTelemetry();
    });
  }

  void _updateTelemetry() {
    if (_isDisposed) return;
    try {
      final player = state.player;
      final dynamic native = player.platform;
      final stats = _telemetryExtractor.extract(
        nativePlatform: native,
        width: player.state.width,
        height: player.state.height,
        isPlaying: player.state.playing,
        hwMode: state.hwAccelerationMode,
        isHdrToneMappingEnabled: state.isHdrToneMappingEnabled,
        upscalingConfig: state.aiUpscalingConfig,
      );
      state = state.copyWith(stats: stats);
    } catch (_) {}
  }

  void toggleControls() {
    state = state.copyWith(showControls: !state.showControls);
    if (state.showControls) {
      _startControlsTimer();
    } else {
      _controlsTimer?.cancel();
    }
  }

  void _startControlsTimer() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 3), () {
      if (state.isPlaying) {
        state = state.copyWith(showControls: false);
      }
    });
  }

  void _resetControlsTimer() {
    state = state.copyWith(showControls: true);
    _startControlsTimer();
  }

  void cleanup() {
    if (_isDisposed) return;
    _isDisposed = true;
    _freezeCheckTimer?.cancel();
    _initialLoadTimeoutTimer?.cancel();
    _bufferStallTimer?.cancel();
    _controlsTimer?.cancel();
    _statsTimer?.cancel();
    _standbyTimeoutTimer?.cancel();
    _standbySubscription?.cancel();
    _audioSessionService.dispose();
    for (final sub in _subscriptions) { sub.cancel(); }
    _subscriptions.clear();
    _disposePlayerSafely(state.player);
    final standby = state.standbyPlayer;
    if (standby != null) _disposePlayerSafely(standby);
  }

  void _disposePlayerSafely(Player p) {
    _disposalQueue.enqueue(p);
  }
}
