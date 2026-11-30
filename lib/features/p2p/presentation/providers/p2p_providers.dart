import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/bandwidth_throttle_config.dart';
import '../../domain/entities/p2p_traffic_stats.dart';
import '../../domain/entities/peer_node.dart';
import '../../domain/repositories/i_p2p_config_repository.dart';
import '../../domain/services/i_bandwidth_throttler.dart';
import '../../domain/services/i_p2p_network_manager.dart';
import '../../domain/services/i_peer_routing_algorithm.dart';
import '../../data/datasources/p2p_config_local_data_source.dart';
import '../../data/repositories/p2p_config_repository_impl.dart';
import '../../data/services/p2p_multi_thread_swarm_coordinator.dart';
import '../../data/services/smart_peer_routing_engine.dart';
import '../../data/services/token_bucket_bandwidth_throttler.dart';
import 'p2p_state.dart';

final p2pRoutingEngineProvider = Provider<IPeerRoutingAlgorithm>((ref) {
  return const SmartPeerRoutingEngine();
});

final p2pConfigLocalDataSourceProvider = Provider<P2PConfigLocalDataSource>((ref) {
  final ds = P2PConfigLocalDataSource();
  ref.onDispose(ds.dispose);
  return ds;
});

final p2pConfigRepositoryProvider = Provider<IP2PConfigRepository>((ref) {
  final ds = ref.watch(p2pConfigLocalDataSourceProvider);
  return P2PConfigRepositoryImpl(localDataSource: ds);
});

final p2pBandwidthThrottlerProvider = Provider<IBandwidthThrottler>((ref) {
  final throttler = TokenBucketBandwidthThrottler();
  ref.onDispose(throttler.dispose);
  return throttler;
});

final p2pNetworkManagerProvider = Provider<IP2PNetworkManager>((ref) {
  final routingEngine = ref.watch(p2pRoutingEngineProvider);
  final throttler = ref.watch(p2pBandwidthThrottlerProvider);

  final manager = P2PMultiThreadSwarmCoordinator(
    routingEngine: routingEngine,
    bandwidthThrottler: throttler,
  );

  ref.onDispose(manager.dispose);
  return manager;
});

class P2PNotifier extends Notifier<P2PState> {
  StreamSubscription<P2PTrafficStats>? _statsSub;
  StreamSubscription<List<PeerNode>>? _peersSub;

  @override
  P2PState build() {
    ref.onDispose(() {
      _statsSub?.cancel();
      _peersSub?.cancel();
    });

    _init();
    return const P2PState(isLoading: true);
  }

  Future<void> _init() async {
    final repo = ref.read(p2pConfigRepositoryProvider);
    final manager = ref.read(p2pNetworkManagerProvider);

    final savedConfig = await repo.getThrottleConfig();
    await manager.setThrottleConfig(savedConfig);

    await manager.initializeSwarm(swarmId: 'streampulse-live-swarm');

    _statsSub?.cancel();
    _statsSub = manager.trafficStatsStream.listen((stats) {
      state = state.copyWith(stats: stats);
    });

    _peersSub?.cancel();
    _peersSub = manager.activePeersStream.listen((peers) {
      state = state.copyWith(peers: peers);
    });

    state = state.copyWith(
      throttleConfig: savedConfig,
      isLoading: false,
    );

    // Auto-iniciar enjambre
    await startSwarm();
  }

  Future<void> startSwarm() async {
    final manager = ref.read(p2pNetworkManagerProvider);
    await manager.startSwarm();
    state = state.copyWith(isSwarmActive: true);
  }

  Future<void> stopSwarm() async {
    final manager = ref.read(p2pNetworkManagerProvider);
    await manager.stopSwarm();
    state = state.copyWith(isSwarmActive: false);
  }

  Future<void> updateThrottleConfig(BandwidthThrottleConfig newConfig) async {
    final repo = ref.read(p2pConfigRepositoryProvider);
    final manager = ref.read(p2pNetworkManagerProvider);

    await repo.saveThrottleConfig(newConfig);
    await manager.setThrottleConfig(newConfig);

    state = state.copyWith(throttleConfig: newConfig);
  }

  void setFilter(PeerFilter filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> disconnectPeer(String peerId) async {
    final manager = ref.read(p2pNetworkManagerProvider);
    await manager.disconnectPeer(peerId);
  }

  Future<void> togglePeer(PeerNode peer) async {
    final manager = ref.read(p2pNetworkManagerProvider);
    if (peer.isConnected) {
      await manager.disconnectPeer(peer.id);
    } else {
      await manager.connectPeer(peer);
    }
  }
}

final p2pNotifierProvider = NotifierProvider<P2PNotifier, P2PState>(
  P2PNotifier.new,
);
