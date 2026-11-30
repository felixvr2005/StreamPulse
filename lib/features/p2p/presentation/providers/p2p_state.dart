import '../../domain/entities/bandwidth_throttle_config.dart';
import '../../domain/entities/p2p_traffic_stats.dart';
import '../../domain/entities/peer_node.dart';

enum PeerFilter { all, lanOnly, highSpeed, activeOnly }

/// Estado inmutable de la pantalla y gestor de red P2P.
class P2PState {
  final P2PTrafficStats stats;
  final List<PeerNode> peers;
  final BandwidthThrottleConfig throttleConfig;
  final bool isSwarmActive;
  final PeerFilter filter;
  final bool isLoading;

  const P2PState({
    this.stats = const P2PTrafficStats(),
    this.peers = const [],
    this.throttleConfig = const BandwidthThrottleConfig(),
    this.isSwarmActive = false,
    this.filter = PeerFilter.all,
    this.isLoading = false,
  });

  List<PeerNode> get filteredPeers {
    switch (filter) {
      case PeerFilter.all:
        return peers;
      case PeerFilter.lanOnly:
        return peers.where((p) => p.isLocalNetwork).toList();
      case PeerFilter.highSpeed:
        return peers.where((p) => p.downloadSpeedBps >= 5242880.0).toList(); // >= 5 MB/s
      case PeerFilter.activeOnly:
        return peers.where((p) => p.isConnected).toList();
    }
  }

  P2PState copyWith({
    P2PTrafficStats? stats,
    List<PeerNode>? peers,
    BandwidthThrottleConfig? throttleConfig,
    bool? isSwarmActive,
    PeerFilter? filter,
    bool? isLoading,
  }) {
    return P2PState(
      stats: stats ?? this.stats,
      peers: peers ?? this.peers,
      throttleConfig: throttleConfig ?? this.throttleConfig,
      isSwarmActive: isSwarmActive ?? this.isSwarmActive,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
