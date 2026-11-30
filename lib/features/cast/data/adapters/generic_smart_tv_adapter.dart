import 'dart:async';

import '../../domain/entities/cast_device_entity.dart';
import '../../domain/entities/media_metadata_entity.dart';
import '../../domain/entities/remote_playback_state.dart';
import '../../domain/repositories/i_cast_protocol_adapter.dart';

/// Adaptador universal para Smart TVs de cualquier marca (Samsung Tizen, LG webOS, Roku, Android TV).
class GenericSmartTvAdapter implements ICastProtocolAdapter {
  final Future<bool> Function(String action, Map<String, dynamic> params)? customHandler;
  final Duration pollingInterval;

  final StreamController<RemotePlaybackState> _stateController =
      StreamController<RemotePlaybackState>.broadcast();

  CastDeviceEntity? _connectedDevice;
  RemotePlaybackState _currentState;
  Timer? _pollingTimer;
  bool _isDisposed = false;

  GenericSmartTvAdapter({
    this.customHandler,
    this.pollingInterval = const Duration(seconds: 1),
  }) : _currentState = RemotePlaybackState(lastSyncTimestamp: DateTime.now());

  @override
  CastProtocol get protocol => CastProtocol.genericSmartTv;

  @override
  Stream<RemotePlaybackState> get stateStream => _stateController.stream;

  @override
  RemotePlaybackState get currentState => _currentState;

  @override
  Future<bool> connect(CastDeviceEntity device) async {
    _connectedDevice = device.copyWith(isConnected: true);
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.connecting));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.idle,
      lastSyncTimestamp: DateTime.now(),
    ));
    _startPolling();
    return true;
  }

  @override
  Future<bool> loadMedia(MediaMetadataEntity metadata) async {
    if (_connectedDevice == null) return false;

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.buffering,
      mediaUrl: metadata.url,
      mediaTitle: metadata.title,
      currentPosition: metadata.startPosition,
      lastSyncTimestamp: DateTime.now(),
    ));

    await _dispatchAction('LOAD', {
      'url': metadata.url,
      'title': metadata.title,
      'positionMs': metadata.startPosition.inMilliseconds,
    });

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.playing,
      lastSyncTimestamp: DateTime.now(),
    ));
    return true;
  }

  @override
  Future<bool> play() async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.playing));
    return await _dispatchAction('PLAY', {});
  }

  @override
  Future<bool> pause() async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.paused));
    return await _dispatchAction('PAUSE', {});
  }

  @override
  Future<bool> seek(Duration position) async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(currentPosition: position));
    return await _dispatchAction('SEEK', {'positionMs': position.inMilliseconds});
  }

  @override
  Future<bool> setVolume(double volume) async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(volume: volume));
    return await _dispatchAction('SET_VOLUME', {'volume': volume});
  }

  @override
  Future<bool> setMute(bool isMuted) async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(isMuted: isMuted));
    return await _dispatchAction('SET_MUTE', {'isMuted': isMuted});
  }

  @override
  Future<bool> stop() async {
    if (_connectedDevice == null) return false;
    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.stopped,
      mediaUrl: null,
      mediaTitle: null,
      currentPosition: Duration.zero,
    ));
    return await _dispatchAction('STOP', {});
  }

  @override
  Future<void> disconnect() async {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    await stop();
    _connectedDevice = null;
    _emitState(RemotePlaybackState(lastSyncTimestamp: DateTime.now()));
  }

  @override
  Future<RemotePlaybackState> queryCurrentStatus() async {
    if (_connectedDevice == null || !_currentState.hasActiveMedia) {
      return _currentState;
    }

    final stopwatch = Stopwatch()..start();
    await _dispatchAction('STATUS', {});
    stopwatch.stop();

    _emitState(_currentState.copyWith(
      syncLatencyMs: stopwatch.elapsedMilliseconds,
      lastSyncTimestamp: DateTime.now(),
    ));
    return _currentState;
  }

  Future<bool> _dispatchAction(String action, Map<String, dynamic> params) async {
    if (customHandler != null) {
      return await customHandler!(action, params);
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return true;
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(pollingInterval, (_) {
      if (_currentState.hasActiveMedia && _currentState.isPlaying) {
        queryCurrentStatus();
      }
    });
  }

  void _emitState(RemotePlaybackState newState) {
    if (_isDisposed) return;
    _currentState = newState;
    _stateController.add(newState);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _stateController.close();
  }
}
