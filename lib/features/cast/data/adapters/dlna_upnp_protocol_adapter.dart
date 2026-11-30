import 'dart:async';

import '../../domain/entities/cast_device_entity.dart';
import '../../domain/entities/media_metadata_entity.dart';
import '../../domain/entities/remote_playback_state.dart';
import '../../domain/repositories/i_cast_protocol_adapter.dart';
import '../datasources/upnp_soap_client.dart';

/// Adaptador de protocolo DLNA / UPnP AVTransport y RenderingControl para Smart TVs.
class DlnaUpnpProtocolAdapter implements ICastProtocolAdapter {
  final UpnpSoapClient soapClient;
  final Duration pollingInterval;

  final StreamController<RemotePlaybackState> _stateController =
      StreamController<RemotePlaybackState>.broadcast();

  CastDeviceEntity? _connectedDevice;
  RemotePlaybackState _currentState;
  Timer? _statusPollingTimer;
  bool _isDisposed = false;

  DlnaUpnpProtocolAdapter({
    UpnpSoapClient? soapClient,
    this.pollingInterval = const Duration(seconds: 1),
  })  : soapClient = soapClient ?? UpnpSoapClient(),
        _currentState = RemotePlaybackState(lastSyncTimestamp: DateTime.now());

  @override
  CastProtocol get protocol => CastProtocol.dlna;

  @override
  Stream<RemotePlaybackState> get stateStream => _stateController.stream;

  @override
  RemotePlaybackState get currentState => _currentState;

  @override
  Future<bool> connect(CastDeviceEntity device) async {
    _connectedDevice = device.copyWith(isConnected: true);
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.connecting));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.idle,
      lastSyncTimestamp: DateTime.now(),
    ));
    _startStatusPolling();
    return true;
  }

  @override
  Future<bool> loadMedia(MediaMetadataEntity metadata) async {
    if (_connectedDevice == null) return false;
    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';

    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.buffering,
      mediaUrl: metadata.url,
      mediaTitle: metadata.title,
      currentPosition: metadata.startPosition,
      lastSyncTimestamp: DateTime.now(),
    ));

    final setUriSuccess = await soapClient.setAvTransportUri(
      controlUrl: controlUrl,
      mediaUrl: metadata.url,
      title: metadata.title,
    );

    if (!setUriSuccess) {
      _emitState(_currentState.copyWith(
        status: RemotePlayerStatus.error,
        errorMessage: 'Fallo al enviar SetAVTransportURI a la TV',
      ));
      return false;
    }

    if (metadata.startPosition > Duration.zero) {
      await soapClient.seek(controlUrl, metadata.startPosition);
    }

    final playSuccess = await soapClient.play(controlUrl);
    if (playSuccess) {
      _emitState(_currentState.copyWith(
        status: RemotePlayerStatus.playing,
        lastSyncTimestamp: DateTime.now(),
      ));
    }
    return playSuccess;
  }

  @override
  Future<bool> play() async {
    if (_connectedDevice == null) return false;
    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.playing));
    return await soapClient.play(controlUrl);
  }

  @override
  Future<bool> pause() async {
    if (_connectedDevice == null) return false;
    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';
    _emitState(_currentState.copyWith(status: RemotePlayerStatus.paused));
    return await soapClient.pause(controlUrl);
  }

  @override
  Future<bool> seek(Duration position) async {
    if (_connectedDevice == null) return false;
    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';
    _emitState(_currentState.copyWith(currentPosition: position));
    return await soapClient.seek(controlUrl, position);
  }

  @override
  Future<bool> setVolume(double volume) async {
    if (_connectedDevice == null) return false;
    final renderingUrl = _connectedDevice!.renderingControlUrl ?? _connectedDevice!.controlUrl ?? '';
    final percent = (volume * 100).round();
    _emitState(_currentState.copyWith(volume: volume));
    return await soapClient.setVolume(renderingUrl, percent);
  }

  @override
  Future<bool> setMute(bool isMuted) async {
    if (_connectedDevice == null) return false;
    final renderingUrl = _connectedDevice!.renderingControlUrl ?? _connectedDevice!.controlUrl ?? '';
    _emitState(_currentState.copyWith(isMuted: isMuted));
    return await soapClient.setMute(renderingUrl, isMuted);
  }

  @override
  Future<bool> stop() async {
    if (_connectedDevice == null) return false;
    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';
    _emitState(_currentState.copyWith(
      status: RemotePlayerStatus.stopped,
      mediaUrl: null,
      mediaTitle: null,
      currentPosition: Duration.zero,
    ));
    return await soapClient.stop(controlUrl);
  }

  @override
  Future<void> disconnect() async {
    _statusPollingTimer?.cancel();
    _statusPollingTimer = null;
    await stop();
    _connectedDevice = null;
    _emitState(RemotePlaybackState(lastSyncTimestamp: DateTime.now()));
  }

  @override
  Future<RemotePlaybackState> queryCurrentStatus() async {
    if (_connectedDevice == null || !_currentState.hasActiveMedia) {
      return _currentState;
    }

    final controlUrl = _connectedDevice!.avTransportUrl ?? _connectedDevice!.controlUrl ?? '';
    final stopwatch = Stopwatch()..start();
    final info = await soapClient.getPositionInfo(controlUrl);
    stopwatch.stop();

    if (info != null) {
      final pos = info['RelTime'] ?? _currentState.currentPosition;
      final dur = info['TrackDuration'] ?? _currentState.totalDuration;

      _emitState(_currentState.copyWith(
        currentPosition: pos,
        totalDuration: dur,
        syncLatencyMs: stopwatch.elapsedMilliseconds,
        lastSyncTimestamp: DateTime.now(),
      ));
    }

    return _currentState;
  }

  void _startStatusPolling() {
    _statusPollingTimer?.cancel();
    _statusPollingTimer = Timer.periodic(pollingInterval, (_) {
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
    _statusPollingTimer?.cancel();
    _statusPollingTimer = null;
    _stateController.close();
  }
}
