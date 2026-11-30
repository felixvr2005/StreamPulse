import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/network/connectivity/connectivity_status.dart';
import 'package:iptv_stream_app/core/network/connectivity/real_dns_connectivity_service.dart';

void main() {
  group('RealDnsConnectivityService Tests', () {
    test('initializes with checking status and startPolling flag', () {
      final service = RealDnsConnectivityService(startPolling: false);
      expect(service.currentStatus, ConnectivityStatus.checking);
      service.dispose();
    });

    test('reachability check probes network and returns a valid status',
        () async {
      final service = RealDnsConnectivityService(
        startPolling: false,
        checkTimeout: const Duration(milliseconds: 1000),
      );

      final status = await service.checkReachability();
      expect(status, isA<ConnectivityStatus>());
      expect(
        status == ConnectivityStatus.online ||
            status == ConnectivityStatus.offline ||
            status == ConnectivityStatus.captivePortal,
        isTrue,
      );

      final isConnected = await service.isReallyConnected;
      expect(isConnected, status.isConnected);

      service.dispose();
    });

    test('dispose cleanly shuts down without throwing errors', () {
      final service = RealDnsConnectivityService(startPolling: false);
      expect(() => service.dispose(), returnsNormally);
    });
  });
}
