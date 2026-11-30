import 'dart:async';

import '../../domain/entities/cast_device_entity.dart';
import '../../domain/entities/media_metadata_entity.dart';
import '../../domain/entities/remote_playback_state.dart';
import '../../domain/repositories/i_cast_protocol_adapter.dart';

/// Adaptador del protocolo Google Cast (CastV2 JSON sobre canal de medios urn:x-cast:com.google.cast.media).
class GoogleCastProtocolAdapter implements ICastProtocolAdapter {
  static const String mediaNamespace = 'urn:x-cast:com.google.cast.media';
  static const String connectionNamespace = 'urn:x-cast:com.google.cast.tp.connection';

  final Future<Map<String, dynamic>?> Function(String namespace, Map<String, dynamic> payload)? customSender;
  final Duration pollingInterval;

  final StreamController<RemotePlaybackState> _stateController =
      StreamController<RemotePlaybackState>.broadcast();

  CastDeviceEntity? _connectedDevice;
  RemotePlaybackState _currentState;
  int _requestIdCounter = 1;
  int? _mediaSessionId;
  Timer? _pollingTimer;
  bool _isDisposed = false;

  GoogleCastProtocolAdapter({
    this.customSender,
    this.pollingInterval = const Duration(seconds: 1),
  }) : _currentState = RemotePlaybackState(lastSyncTimestamp: DateTime.now());

  @override
  CastProtocol get protocol => CastProtocol.chromecast;

  @override
  Stream<RemotePlaybackState> get stateStream => _stateController.stream;

  @override
  RemotePlaybackState get currentState => _currentState;

  int _nextRequestId() => _requestIdCounter++;

  @override
  Future<bool> connect(CastDeviceEntity device) async {
    _connectedDevice = device.copyWith(isConnected: true);
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.connecting));

    final connectPayload = {
      'type': 'CONNECT',
      'package': 'com.felixvr.streampulse',
      'origin': {},
    };

    await _sendMessage(connectionNamespace, connectPayload);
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

    final reqId = _nextRequestId();
    final loadPayload = {
      'type': 'LOAD',
      'requestId': reqId,
      'sessionId': 'session_${_connectedDevice!.id}',
      'autoplay': true,
      'currentTime': metadata.startPosition.inMilliseconds / 1000.0,
      'media': {
        'contentId': metadata.url,
        'streamType': metadata.isHls ? 'LIVE' : 'BUFFERED',
        'contentType': metadata.contentType,
        'metadata': {
          'title': metadata.title,
          'images': metadata.posterUrl != null ? [{'url': metadata.posterUrl}] : [],
        },
      },
    };

    final response = await _sendMessage(mediaNamespace, loadPayload);
    _mediaSessionId = (response?['mediaSessionId'] as num?)?.toInt() ?? 1;

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.playing,
      lastSyncTimestamp: DateTime.now(),
    ));
    return true;
  }

  @override
  Future<bool> play() async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'PLAY',
      'requestId': _nextRequestId(),
      'mediaSessionId': _mediaSessionId ?? 1,
    };
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.playing));
    await _sendMessage(mediaNamespace, payload);
    return true;
  }

  @override
  Future<bool> pause() async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'PAUSE',
      'requestId': _nextRequestId(),
      'mediaSessionId': _mediaSessionId ?? 1,
    };
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.paused));
    await _sendMessage(mediaNamespace, payload);
    return true;
  }

  @override
  Future<bool> seek(Duration position) async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'SEEK',
      'requestId': _nextRequestId(),
      'mediaSessionId': _mediaSessionId ?? 1,
      'currentTime': position.inMilliseconds / 1000.0,
      'resumeState': _currentState.isPlaying ? 'PLAYBACK_START' : 'PLAYBACK_PAUSE',
    };
    _emitState(_currentState.copyWith(currentPosition: position));
    await _sendMessage(mediaNamespace, payload);
    return true;
  }

  @override
  Future<bool> setVolume(double volume) async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'SET_VOLUME',
      'requestId': _nextRequestId(),
      'volume': {
        'level': volume.clamp(0.0, 1.0),
        'muted': _currentState.isMuted,
      },
    };
    _emitState(_currentState.copyWith(volume: volume));
    await _sendMessage(mediaNamespace, payload);
    return true;
  }

  @override
  Future<bool> setMute(bool isMuted) async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'SET_VOLUME',
      'requestId': _nextRequestId(),
      'volume': {
        'muted': isMuted,
      },
    };
    _emitState(_currentState.copyWith(isMuted: isMuted));
    await _sendMessage(mediaNamespace, payload);
    return true;
  }

  @override
  Future<bool> stop() async {
    if (_connectedDevice == null) return false;
    final payload = {
      'type': 'STOP',
      'requestId': _nextRequestId(),
      'mediaSessionId': _mediaSessionId ?? 1,
    };
    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.stopped,
      mediaUrl: null,
      mediaTitle: null,
      currentPosition: Duration.zero,
    ));
    await _sendMessage(mediaNamespace, payload);
    return true;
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
    final payload = {
      'type': 'GET_STATUS',
      'requestId': _nextRequestId(),
      'mediaSessionId': _mediaSessionId ?? 1,
    };

    final response = await _sendMessage(mediaNamespace, payload);
    stopwatch.stop();

    if (response != null && response['status'] is List) {
      final statusList = response['status'] as List;
      if (statusList.isNotEmpty && statusList.first is Map) {
        final mediaStatus = statusList.first as Map<String, dynamic>;
        final curSec = (mediaStatus['currentTime'] as num?)?.toDouble() ?? 0.0;
        final media = mediaStatus['media'] as Map<String, dynamic>?;
        final durSec = (media?['duration'] as num?)?.toDouble() ?? 0.0;

        _emitState(_currentState.copyWith(
          currentPosition: Duration(milliseconds: (curSec * 1000).round()),
          totalDuration: Duration(milliseconds: (durSec * 1000).round()),
          syncLatencyMs: stopwatch.elapsedMilliseconds,
          lastSyncTimestamp: DateTime.now(),
        ));
      }
    }

    return _currentState;
  }

  Future<Map<String, dynamic>?> _sendMessage(
    String namespace,
    Map<String, dynamic> payload,
  ) async {
    if (customSender != null) {
      return await customSender!(namespace, payload);
    }
    // Implementación estándar de simulación en red local CastV2
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return {
      'response': 'SUCCESS',
      'mediaSessionId': _mediaSessionId ?? 1,
      'status': [
        {
          'currentTime': _currentState.currentPosition.inSeconds.toDouble(),
          'playerState': _currentState.isPlaying ? 'PLAYING' : 'PAUSED',
          'media': {'duration': _currentState.totalDuration.inSeconds.toDouble()},
        }
      ],
    };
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
