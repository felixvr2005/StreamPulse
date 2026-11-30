import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cast_device_entity.dart';
import '../../domain/entities/media_metadata_entity.dart';
import '../../domain/entities/remote_playback_state.dart';
import '../../domain/repositories/i_cast_protocol_adapter.dart';
import '../../data/adapters/airplay_protocol_adapter.dart';
import '../../data/adapters/dlna_upnp_protocol_adapter.dart';
import '../../data/adapters/generic_smart_tv_adapter.dart';
import '../../data/adapters/google_cast_protocol_adapter.dart';

/// Coordinador de reproducción remota bidireccional con control de desvío temporal (anti-drift).
class RemotePlaybackCoordinator extends Notifier<RemotePlaybackState> {
  final ICastProtocolAdapter Function(CastProtocol)? adapterFactory;

  RemotePlaybackCoordinator({this.adapterFactory});

  ICastProtocolAdapter? _activeAdapter;
  StreamSubscription<RemotePlaybackState>? _adapterSub;
  Timer? _localProgressTimer;

  @override
  RemotePlaybackState build() {
    ref.onDispose(() {
      _adapterSub?.cancel();
      _localProgressTimer?.cancel();
      _activeAdapter?.dispose();
    });

    return RemotePlaybackState(lastSyncTimestamp: DateTime.now());
  }

  ICastProtocolAdapter _createAdapterFor(CastProtocol protocol) {
    if (adapterFactory != null) {
      return adapterFactory!(protocol);
    }
    switch (protocol) {
      case CastProtocol.chromecast:
        return GoogleCastProtocolAdapter();
      case CastProtocol.airplay:
        return AirPlayProtocolAdapter();
      case CastProtocol.dlna:
        return DlnaUpnpProtocolAdapter();
      case CastProtocol.genericSmartTv:
        return GenericSmartTvAdapter();
    }
  }

  /// Conecta al dispositivo e inicializa el adaptador de protocolo específico.
  Future<bool> attachDevice(
    CastDeviceEntity device, {
    ICastProtocolAdapter? overrideAdapter,
  }) async {
    _adapterSub?.cancel();
    _activeAdapter?.dispose();

    _activeAdapter = overrideAdapter ?? _createAdapterFor(device.protocol);

    _adapterSub = _activeAdapter!.stateStream.listen((incoming) {
      _reconcileStateWithAntiDrift(incoming);
    });

    final success = await _activeAdapter!.connect(device);
    if (success) {
      state = _activeAdapter!.currentState;
    } else {
      state = state.copyWith(
        status: RemotePlayerStatus.error,
        errorMessage: 'Error al conectar con ${device.name}',
      );
    }
    return success;
  }

  /// Carga y transmite el contenido multimedia.
  Future<bool> loadMedia(MediaMetadataEntity metadata) async {
    if (_activeAdapter == null) return false;

    state = state.copyWith(
      status: RemotePlayerStatus.buffering,
      mediaUrl: metadata.url,
      mediaTitle: metadata.title,
      currentPosition: metadata.startPosition,
      lastSyncTimestamp: DateTime.now(),
    );

    final success = await _activeAdapter!.loadMedia(metadata);
    if (success) {
      state = state.copyWith(status: RemotePlayerStatus.playing);
      _startLocalProgressClock();
    }
    return success;
  }

  /// Alterna entre reproducción y pausa.
  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Reanuda la reproducción.
  Future<void> play() async {
    state = state.copyWith(status: RemotePlayerStatus.playing);
    _startLocalProgressClock();
    await _activeAdapter?.play();
  }

  /// Pausa la reproducción.
  Future<void> pause() async {
    state = state.copyWith(status: RemotePlayerStatus.paused);
    _localProgressTimer?.cancel();
    await _activeAdapter?.pause();
  }

  /// Desplaza la reproducción a una marca de tiempo absoluta.
  Future<void> seek(Duration position) async {
    final clamped = Duration(
      milliseconds: position.inMilliseconds.clamp(
        0,
        state.totalDuration.inMilliseconds > 0 ? state.totalDuration.inMilliseconds : 86400000,
      ),
    );
    state = state.copyWith(currentPosition: clamped);
    await _activeAdapter?.seek(clamped);
  }

  /// Desplaza la reproducción relativamente en segundos (+/- 10s).
  Future<void> seekBy(Duration delta) async {
    final target = state.currentPosition + delta;
    await seek(target);
  }

  /// Modifica el volumen remoto (0.0 a 1.0).
  Future<void> setVolume(double volume) async {
    state = state.copyWith(volume: volume);
    await _activeAdapter?.setVolume(volume);
  }

  /// Silencia o restaura el sonido.
  Future<void> setMute(bool isMuted) async {
    state = state.copyWith(isMuted: isMuted);
    await _activeAdapter?.setMute(isMuted);
  }

  /// Detiene la transmisión remota.
  Future<void> stop() async {
    _localProgressTimer?.cancel();
    state = state.copyWith(
      status: RemotePlayerStatus.stopped,
      mediaUrl: null,
      mediaTitle: null,
      currentPosition: Duration.zero,
    );
    await _activeAdapter?.stop();
  }

  /// Desconecta y libera recursos.
  Future<void> disconnect() async {
    _adapterSub?.cancel();
    _localProgressTimer?.cancel();
    await _activeAdapter?.disconnect();
    _activeAdapter = null;
    state = RemotePlaybackState(lastSyncTimestamp: DateTime.now());
  }

  /// Algoritmo anti-drift: solo ajusta la posición local si la diferencia supera 1.5s
  void _reconcileStateWithAntiDrift(RemotePlaybackState incoming) {
    if (incoming.status == RemotePlayerStatus.idle && state.hasActiveMedia) {
      return;
    }

    final posDiffMs = (incoming.currentPosition.inMilliseconds - state.currentPosition.inMilliseconds).abs();
    final shouldAdjustPosition = posDiffMs > 1500;

    state = state.copyWith(
      status: incoming.status,
      currentPosition: shouldAdjustPosition ? incoming.currentPosition : state.currentPosition,
      totalDuration: incoming.totalDuration > Duration.zero ? incoming.totalDuration : state.totalDuration,
      volume: incoming.volume,
      isMuted: incoming.isMuted,
      mediaUrl: incoming.mediaUrl ?? state.mediaUrl,
      mediaTitle: incoming.mediaTitle ?? state.mediaTitle,
      syncLatencyMs: incoming.syncLatencyMs,
      lastSyncTimestamp: incoming.lastSyncTimestamp,
      errorMessage: incoming.errorMessage,
    );
  }

  void _startLocalProgressClock() {
    _localProgressTimer?.cancel();
    _localProgressTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isPlaying && state.hasActiveMedia) {
        final nextPos = state.currentPosition + const Duration(seconds: 1);
        state = state.copyWith(currentPosition: nextPos);
      }
    });
  }
}

final remotePlaybackCoordinatorProvider =
    NotifierProvider<RemotePlaybackCoordinator, RemotePlaybackState>(
  RemotePlaybackCoordinator.new,
);
