import 'connectivity_status.dart';

abstract class INetworkConnectivityService {
  Stream<ConnectivityStatus> get statusStream;
  ConnectivityStatus get currentStatus;
  Future<bool> get isReallyConnected;
  Future<ConnectivityStatus> checkReachability();
  void dispose();
}
