import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../domain/entities/ai_upscaling_config.dart';
import '../../domain/entities/ai_voice_clarity_config.dart';
import '../../domain/entities/audio_hardware_config.dart';
import '../../domain/entities/hardware_acceleration_mode.dart';
import '../../domain/entities/media_language_preferences.dart';
import '../../domain/entities/player_buffer_config.dart';
import '../../domain/entities/reconnection_state.dart';
import '../../domain/entities/stream_source.dart';
import '../../domain/entities/subtitle_style_config.dart';
import '../../domain/entities/video_aspect_ratio.dart';
import '../../domain/entities/video_playback_stats.dart';
import '../../../sports/domain/entities/camera_feed_entity.dart';
import '../../../sports/domain/entities/alternative_signal_entity.dart';
import '../../../sports/domain/entities/signal_quality_tier.dart';

enum VideoFitMode {
  contain(BoxFit.contain, 'Ajustar'),
  cover(BoxFit.cover, 'Llenar pantalla'),
  fill(BoxFit.fill, 'Estirar 16:9');

  final BoxFit fit;
  final String label;
  const VideoFitMode(this.fit, this.label);
}

class VideoPlayerState {
  final Player player;
  final VideoController controller;
  final Player? standbyPlayer;
  final VideoController? standbyController;
  final List<StreamSource> sources;
  final int currentSourceIndex;
  final bool isPlaying;
  final bool isBuffering;
  final bool hasRenderedFirstFrame;
  final Duration position;
  final Duration duration;
  final VideoAspectRatio aspectRatio;
  final bool showControls;
  final String? errorMessage;
  final bool isFailingOver;
  final bool isPrewarmingStandby;
  final String? seamlessNotice;
  final double playbackSpeed;

  // Nuevas capacidades multimedia avanzadas
  final AudioTrack? selectedAudioTrack;
  final double audioDelayMs;
  final AudioHardwareConfig audioHardwareConfig;
  final bool isQuickAudioSyncVisible;
  final SubtitleTrack? selectedSubtitleTrack;
  final double subtitleDelayMs;
  final SubtitleStyleConfig subtitleStyle;
  final PlayerBufferConfig bufferConfig;
  final double brightness;
  final double volume;
  final bool isStatsOverlayVisible;
  final VideoPlaybackStats stats;
  final bool isHdrToneMappingEnabled;
  final HardwareAccelerationMode hwAccelerationMode;
  final AiUpscalingConfig aiUpscalingConfig;
  final MediaLanguagePreferences languagePreferences;
  final bool isQuickSubtitleSyncVisible;
  final AiVoiceClarityConfig voiceClarityConfig;
  final ReconnectionState reconnectionState;
  final bool isPipActive;
  final bool isFallbackToSoftwareActive;
  final List<CameraFeedEntity> availableFeeds;
  final CameraAngleType? activeFeedAngle;
  final List<AlternativeSignalEntity> alternativeSignals;
  final SignalQualityTier? activeSignalTier;

  const VideoPlayerState({
    required this.player,
    required this.controller,
    this.standbyPlayer,
    this.standbyController,
    required this.sources,
    this.currentSourceIndex = 0,
    this.isPlaying = false,
    this.isBuffering = true,
    this.hasRenderedFirstFrame = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.aspectRatio = VideoAspectRatio.contain,
    this.showControls = true,
    this.errorMessage,
    this.isFailingOver = false,
    this.isPrewarmingStandby = false,
    this.seamlessNotice,
    this.playbackSpeed = 1.0,
    this.selectedAudioTrack,
    this.audioDelayMs = 0.0,
    this.audioHardwareConfig = const AudioHardwareConfig.standard(),
    this.isQuickAudioSyncVisible = false,
    this.selectedSubtitleTrack,
    this.subtitleDelayMs = 0.0,
    this.subtitleStyle = const SubtitleStyleConfig(),
    this.bufferConfig = const PlayerBufferConfig(),
    this.brightness = 0.5,
    this.volume = 1.0,
    this.isStatsOverlayVisible = false,
    this.stats = const VideoPlaybackStats(),
    this.isHdrToneMappingEnabled = true,
    this.hwAccelerationMode = HardwareAccelerationMode.auto,
    this.aiUpscalingConfig = const AiUpscalingConfig.off(),
    this.languagePreferences = const MediaLanguagePreferences(),
    this.isQuickSubtitleSyncVisible = false,
    this.voiceClarityConfig = const AiVoiceClarityConfig.off(),
    this.reconnectionState = const ReconnectionState(),
    this.isPipActive = false,
    this.isFallbackToSoftwareActive = false,
    this.availableFeeds = const [],
    this.activeFeedAngle,
    this.alternativeSignals = const [],
    this.activeSignalTier,
  });

  StreamSource get currentSource => sources[currentSourceIndex];

  bool get hasAlternativeSources => sources.length > 1;

  VideoFitMode get fitMode {
    switch (aspectRatio) {
      case VideoAspectRatio.cover:
      case VideoAspectRatio.zoom21x9:
        return VideoFitMode.cover;
      case VideoAspectRatio.fill16x9:
        return VideoFitMode.fill;
      case VideoAspectRatio.contain:
      case VideoAspectRatio.standard4x3:
        return VideoFitMode.contain;
    }
  }

  VideoPlayerState copyWith({
    Player? player,
    VideoController? controller,
    Player? standbyPlayer,
    VideoController? standbyController,
    bool clearStandby = false,
    List<StreamSource>? sources,
    int? currentSourceIndex,
    bool? isPlaying,
    bool? isBuffering,
    bool? hasRenderedFirstFrame,
    Duration? position,
    Duration? duration,
    VideoAspectRatio? aspectRatio,
    VideoFitMode? fitMode,
    bool? showControls,
    String? errorMessage,
    bool clearError = false,
    bool? isFailingOver,
    bool? isPrewarmingStandby,
    String? seamlessNotice,
    bool clearNotice = false,
    double? playbackSpeed,
    AudioTrack? selectedAudioTrack,
    double? audioDelayMs,
    AudioHardwareConfig? audioHardwareConfig,
    bool? isQuickAudioSyncVisible,
    SubtitleTrack? selectedSubtitleTrack,
    double? subtitleDelayMs,
    SubtitleStyleConfig? subtitleStyle,
    PlayerBufferConfig? bufferConfig,
    double? brightness,
    double? volume,
    bool? isStatsOverlayVisible,
    VideoPlaybackStats? stats,
    bool? isHdrToneMappingEnabled,
    HardwareAccelerationMode? hwAccelerationMode,
    AiUpscalingConfig? aiUpscalingConfig,
    MediaLanguagePreferences? languagePreferences,
    bool? isQuickSubtitleSyncVisible,
    AiVoiceClarityConfig? voiceClarityConfig,
    ReconnectionState? reconnectionState,
    bool? isPipActive,
    bool? isFallbackToSoftwareActive,
    List<CameraFeedEntity>? availableFeeds,
    CameraAngleType? activeFeedAngle,
    List<AlternativeSignalEntity>? alternativeSignals,
    SignalQualityTier? activeSignalTier,
  }) {
    VideoAspectRatio effectiveAspectRatio = aspectRatio ?? this.aspectRatio;
    if (fitMode != null && aspectRatio == null) {
      switch (fitMode) {
        case VideoFitMode.contain:
          effectiveAspectRatio = VideoAspectRatio.contain;
          break;
        case VideoFitMode.cover:
          effectiveAspectRatio = VideoAspectRatio.cover;
          break;
        case VideoFitMode.fill:
          effectiveAspectRatio = VideoAspectRatio.fill16x9;
          break;
      }
    }

    return VideoPlayerState(
      player: player ?? this.player,
      controller: controller ?? this.controller,
      standbyPlayer:
          clearStandby ? null : (standbyPlayer ?? this.standbyPlayer),
      standbyController:
          clearStandby ? null : (standbyController ?? this.standbyController),
      sources: sources ?? this.sources,
      currentSourceIndex: currentSourceIndex ?? this.currentSourceIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      hasRenderedFirstFrame:
          hasRenderedFirstFrame ?? this.hasRenderedFirstFrame,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      aspectRatio: effectiveAspectRatio,
      showControls: showControls ?? this.showControls,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isFailingOver: isFailingOver ?? this.isFailingOver,
      isPrewarmingStandby: isPrewarmingStandby ?? this.isPrewarmingStandby,
      seamlessNotice:
          clearNotice ? null : (seamlessNotice ?? this.seamlessNotice),
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      selectedAudioTrack: selectedAudioTrack ?? this.selectedAudioTrack,
      audioDelayMs: audioDelayMs ??
          (audioHardwareConfig?.delayMs ?? this.audioDelayMs),
      audioHardwareConfig: audioHardwareConfig ??
          (audioDelayMs != null
              ? this.audioHardwareConfig.copyWith(delayMs: audioDelayMs)
              : this.audioHardwareConfig),
      isQuickAudioSyncVisible:
          isQuickAudioSyncVisible ?? this.isQuickAudioSyncVisible,
      selectedSubtitleTrack:
          selectedSubtitleTrack ?? this.selectedSubtitleTrack,
      subtitleDelayMs: subtitleDelayMs ?? this.subtitleDelayMs,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      bufferConfig: bufferConfig ?? this.bufferConfig,
      brightness: brightness ?? this.brightness,
      volume: volume ?? this.volume,
      isStatsOverlayVisible:
          isStatsOverlayVisible ?? this.isStatsOverlayVisible,
      stats: stats ?? this.stats,
      isHdrToneMappingEnabled:
          isHdrToneMappingEnabled ?? this.isHdrToneMappingEnabled,
      hwAccelerationMode: hwAccelerationMode ?? this.hwAccelerationMode,
      aiUpscalingConfig: aiUpscalingConfig ?? this.aiUpscalingConfig,
      languagePreferences: languagePreferences ?? this.languagePreferences,
      isQuickSubtitleSyncVisible:
          isQuickSubtitleSyncVisible ?? this.isQuickSubtitleSyncVisible,
      voiceClarityConfig: voiceClarityConfig ??
          (audioHardwareConfig?.voiceClarity ?? this.voiceClarityConfig),
      reconnectionState: reconnectionState ?? this.reconnectionState,
      isPipActive: isPipActive ?? this.isPipActive,
      isFallbackToSoftwareActive:
          isFallbackToSoftwareActive ?? this.isFallbackToSoftwareActive,
      availableFeeds: availableFeeds ?? this.availableFeeds,
      activeFeedAngle: activeFeedAngle ?? this.activeFeedAngle,
      alternativeSignals: alternativeSignals ?? this.alternativeSignals,
      activeSignalTier: activeSignalTier ?? this.activeSignalTier,
    );
  }
}
