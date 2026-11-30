/// Estadísticas agregadas en tiempo real del tráfico y rendimiento del enjambre P2P.
class P2PTrafficStats {
  final double currentDownloadSpeedBps;
  final double currentUploadSpeedBps;
  final int activePeersCount;
  final int totalBytesDownloaded;
  final int totalBytesUploaded;
  final double swarmEfficiency; // 0.0 .. 1.0 (datos útiles vs duplicados)
  final double localNetworkRatio; // 0.0 .. 1.0 (tráfico LAN vs WAN)
  final int activeThreadsCount;

  const P2PTrafficStats({
    this.currentDownloadSpeedBps = 0.0,
    this.currentUploadSpeedBps = 0.0,
    this.activePeersCount = 0,
    this.totalBytesDownloaded = 0,
    this.totalBytesUploaded = 0,
    this.swarmEfficiency = 1.0,
    this.localNetworkRatio = 0.0,
    this.activeThreadsCount = 0,
  });

  String get downloadSpeedFormatted => _formatSpeed(currentDownloadSpeedBps);
  String get uploadSpeedFormatted => _formatSpeed(currentUploadSpeedBps);
  String get totalDownloadedFormatted => _formatBytes(totalBytesDownloaded);
  String get totalUploadedFormatted => _formatBytes(totalBytesUploaded);

  String get efficiencyPercentage => '${(swarmEfficiency * 100).toStringAsFixed(1)}%';
  String get lanOffloadingPercentage => '${(localNetworkRatio * 100).toStringAsFixed(1)}%';

  static String _formatSpeed(double bytesPerSec) {
    if (bytesPerSec <= 0) return '0.0 Mbps';
    final bitsPerSec = bytesPerSec * 8;
    final mbps = bitsPerSec / (1000 * 1000);
    return '${mbps.toStringAsFixed(2)} Mbps';
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    if (mb < 1024) {
      return '${mb.toStringAsFixed(1)} MB';
    }
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(2)} GB';
  }

  P2PTrafficStats copyWith({
    double? currentDownloadSpeedBps,
    double? currentUploadSpeedBps,
    int? activePeersCount,
    int? totalBytesDownloaded,
    int? totalBytesUploaded,
    double? swarmEfficiency,
    double? localNetworkRatio,
    int? activeThreadsCount,
  }) {
    return P2PTrafficStats(
      currentDownloadSpeedBps: currentDownloadSpeedBps ?? this.currentDownloadSpeedBps,
      currentUploadSpeedBps: currentUploadSpeedBps ?? this.currentUploadSpeedBps,
      activePeersCount: activePeersCount ?? this.activePeersCount,
      totalBytesDownloaded: totalBytesDownloaded ?? this.totalBytesDownloaded,
      totalBytesUploaded: totalBytesUploaded ?? this.totalBytesUploaded,
      swarmEfficiency: swarmEfficiency ?? this.swarmEfficiency,
      localNetworkRatio: localNetworkRatio ?? this.localNetworkRatio,
      activeThreadsCount: activeThreadsCount ?? this.activeThreadsCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentDownloadSpeedBps': currentDownloadSpeedBps,
        'currentUploadSpeedBps': currentUploadSpeedBps,
        'activePeersCount': activePeersCount,
        'totalBytesDownloaded': totalBytesDownloaded,
        'totalBytesUploaded': totalBytesUploaded,
        'swarmEfficiency': swarmEfficiency,
        'localNetworkRatio': localNetworkRatio,
        'activeThreadsCount': activeThreadsCount,
      };

  factory P2PTrafficStats.fromJson(Map<String, dynamic> json) => P2PTrafficStats(
        currentDownloadSpeedBps: (json['currentDownloadSpeedBps'] as num?)?.toDouble() ?? 0.0,
        currentUploadSpeedBps: (json['currentUploadSpeedBps'] as num?)?.toDouble() ?? 0.0,
        activePeersCount: (json['activePeersCount'] as num?)?.toInt() ?? 0,
        totalBytesDownloaded: (json['totalBytesDownloaded'] as num?)?.toInt() ?? 0,
        totalBytesUploaded: (json['totalBytesUploaded'] as num?)?.toInt() ?? 0,
        swarmEfficiency: (json['swarmEfficiency'] as num?)?.toDouble() ?? 1.0,
        localNetworkRatio: (json['localNetworkRatio'] as num?)?.toDouble() ?? 0.0,
        activeThreadsCount: (json['activeThreadsCount'] as num?)?.toInt() ?? 0,
      );
}
