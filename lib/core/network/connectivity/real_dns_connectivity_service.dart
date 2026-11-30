import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'connectivity_status.dart';
import 'network_connectivity_service.dart';

class RealDnsConnectivityService implements INetworkConnectivityService {
  final List<String> dnsLookupHosts;
  final Duration checkTimeout;
  final StreamController<ConnectivityStatus> _controller =
      StreamController<ConnectivityStatus>.broadcast();

  ConnectivityStatus _currentStatus =
      kIsWeb ? ConnectivityStatus.online : ConnectivityStatus.checking;
  Timer? _pollingTimer;

  RealDnsConnectivityService({
    this.dnsLookupHosts = const ['one.one.one.one', 'dns.google'],
    this.checkTimeout = const Duration(milliseconds: 2000),
    Duration pollingInterval = const Duration(seconds: 30),
    bool startPolling = true,
  }) {
    if (startPolling && !kIsWeb) {
      _startPolling(pollingInterval);
    }
  }

  @override
  Stream<ConnectivityStatus> get statusStream => _controller.stream;

  @override
  ConnectivityStatus get currentStatus => _currentStatus;

  @override
  Future<bool> get isReallyConnected async {
    final status = await checkReachability();
    return status.isConnected;
  }

  void _startPolling(Duration interval) {
    _pollingTimer = Timer.periodic(interval, (_) => checkReachability());
  }

  @override
  Future<ConnectivityStatus> checkReachability() async {
    if (kIsWeb) {
      _updateStatus(ConnectivityStatus.online);
      return ConnectivityStatus.online;
    }
    final dnsSuccess = await _probeDnsEndpoints();
    if (!dnsSuccess) {
      final ipSuccess = await _probeDirectIpSocket();
      if (!ipSuccess) {
        _updateStatus(ConnectivityStatus.offline);
        return ConnectivityStatus.offline;
      }
    }

    final isCaptive = await _detectCaptivePortal();
    final newStatus =
        isCaptive ? ConnectivityStatus.captivePortal : ConnectivityStatus.online;
    _updateStatus(newStatus);
    return newStatus;
  }

  void _updateStatus(ConnectivityStatus newStatus) {
    if (_currentStatus != newStatus) {
      _currentStatus = newStatus;
      if (!_controller.isClosed) {
        _controller.add(newStatus);
      }
    }
  }

  Future<bool> _probeDnsEndpoints() async {
    for (final host in dnsLookupHosts) {
      try {
        final result = await InternetAddress.lookup(host).timeout(checkTimeout);
        if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  Future<bool> _probeDirectIpSocket() async {
    try {
      final socket = await Socket.connect(
        '1.1.1.1',
        53,
        timeout: checkTimeout,
      );
      socket.destroy();
      return true;
    } catch (_) {
      try {
        final socket = await Socket.connect(
          '8.8.8.8',
          53,
          timeout: checkTimeout,
        );
        socket.destroy();
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  Future<bool> _detectCaptivePortal() async {
    final client = HttpClient()..connectionTimeout = checkTimeout;
    try {
      final uri =
          Uri.parse('http://connectivitycheck.gstatic.com/generate_204');
      final request = await client.getUrl(uri).timeout(checkTimeout);
      final response = await request.close().timeout(checkTimeout);
      // Código 204 indica salida limpia a internet sin portal cautivo
      return response.statusCode != 204 && response.statusCode != 200;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _controller.close();
  }
}
