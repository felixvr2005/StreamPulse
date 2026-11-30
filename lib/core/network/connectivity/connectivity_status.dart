enum ConnectivityStatus {
  online,
  captivePortal,
  offline,
  checking;

  bool get isConnected => this == ConnectivityStatus.online;
  bool get isOffline => this == ConnectivityStatus.offline;
}
