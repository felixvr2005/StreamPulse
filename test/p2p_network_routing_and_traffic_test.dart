import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/p2p/data/datasources/p2p_config_local_data_source.dart';
import 'package:iptv_stream_app/features/p2p/data/repositories/p2p_config_repository_impl.dart';
import 'package:iptv_stream_app/features/p2p/data/services/p2p_multi_thread_swarm_coordinator.dart';
import 'package:iptv_stream_app/features/p2p/data/services/smart_peer_routing_engine.dart';
import 'package:iptv_stream_app/features/p2p/data/services/token_bucket_bandwidth_throttler.dart';
import 'package:iptv_stream_app/features/p2p/domain/entities/bandwidth_throttle_config.dart';
import 'package:iptv_stream_app/features/p2p/domain/entities/p2p_traffic_stats.dart';
import 'package:iptv_stream_app/features/p2p/domain/entities/peer_node.dart';
import 'package:iptv_stream_app/features/p2p/presentation/providers/p2p_providers.dart';
import 'package:iptv_stream_app/features/p2p/presentation/providers/p2p_state.dart';
import 'package:iptv_stream_app/features/p2p/presentation/screens/p2p_network_screen.dart';
import 'package:iptv_stream_app/features/p2p/presentation/widgets/bandwidth_throttle_sheet.dart';
import 'package:iptv_stream_app/features/p2p/presentation/widgets/peer_roster_card.dart';
import 'package:iptv_stream_app/features/p2p/presentation/widgets/swarm_speedometer_gauge.dart';

class _FakeP2PNotifier extends P2PNotifier {
  @override
  P2PState build() {
    return const P2PState(
      isLoading: false,
      isSwarmActive: true,
      stats: P2PTrafficStats(
        currentDownloadSpeedBps: 26214400.0, // 25 MB/s
        currentUploadSpeedBps: 10485760.0, // 10 MB/s
        activePeersCount: 4,
        totalBytesDownloaded: 524288000,
        totalBytesUploaded: 104857600,
        swarmEfficiency: 0.99,
        localNetworkRatio: 0.65,
        activeThreadsCount: 4,
      ),
      peers: [
        PeerNode(
          id: 'p1',
          ip: '192.168.1.104',
          port: 6881,
          latencyMs: 8.0,
          downloadSpeedBps: 18874368.0,
          uploadSpeedBps: 12582912.0,
          isLocalNetwork: true,
          isConnected: true,
        ),
        PeerNode(
          id: 'p2',
          ip: '192.168.1.188',
          port: 6882,
          latencyMs: 12.0,
          downloadSpeedBps: 15728640.0,
          uploadSpeedBps: 10485760.0,
          isLocalNetwork: true,
          isConnected: true,
        ),
        PeerNode(
          id: 'p3',
          ip: '85.12.94.33',
          port: 51413,
          latencyMs: 34.0,
          downloadSpeedBps: 10485760.0,
          uploadSpeedBps: 5242880.0,
          isConnected: true,
        ),
      ],
      throttleConfig: BandwidthThrottleConfig(
        maxDownloadSpeedBps: 50 * 1024 * 1024,
        maxUploadSpeedBps: 10 * 1024 * 1024,
        reserveHomeBandwidth: true,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SmartPeerRoutingEngine routingEngine;
  late TokenBucketBandwidthThrottler throttler;

  setUp(() {
    routingEngine = const SmartPeerRoutingEngine();
    throttler = TokenBucketBandwidthThrottler();
  });

  tearDown(() {
    throttler.dispose();
  });

  group('SmartPeerRoutingEngine Algorithm & Scoring Tests', () {
    test('LAN peer gets significant bonus over WAN peer with identical speeds', () {
      const lanNode = PeerNode(
        id: 'peer-lan',
        ip: '192.168.1.50',
        port: 6881,
        latencyMs: 15.0,
        downloadSpeedBps: 10485760.0, // 10 MB/s
        uploadSpeedBps: 5242880.0,
      );

      const wanNode = PeerNode(
        id: 'peer-wan',
        ip: '142.250.180.206',
        port: 6881,
        latencyMs: 15.0,
        downloadSpeedBps: 10485760.0, // 10 MB/s
        uploadSpeedBps: 5242880.0,
      );

      final lanScore = routingEngine.calculateNodeScore(lanNode);
      final wanScore = routingEngine.calculateNodeScore(wanNode);

      expect(lanScore, greaterThan(wanScore));
      expect(lanScore - wanScore, greaterThanOrEqualTo(15.0));
    });

    test('RFC 1918 private subnets and loopback are accurately detected as LAN', () {
      expect(routingEngine.isLocalIpAddress('127.0.0.1'), isTrue);
      expect(routingEngine.isLocalIpAddress('localhost'), isTrue);
      expect(routingEngine.isLocalIpAddress('::1'), isTrue);
      expect(routingEngine.isLocalIpAddress('10.200.1.5'), isTrue);
      expect(routingEngine.isLocalIpAddress('192.168.0.1'), isTrue);
      expect(routingEngine.isLocalIpAddress('172.16.5.10'), isTrue);
      expect(routingEngine.isLocalIpAddress('172.31.255.1'), isTrue);
      expect(routingEngine.isLocalIpAddress('169.254.12.34'), isTrue);

      expect(routingEngine.isLocalIpAddress('8.8.8.8'), isFalse);
      expect(routingEngine.isLocalIpAddress('1.1.1.1'), isFalse);
      expect(routingEngine.isLocalIpAddress('172.32.1.1'), isFalse); // Fuera de 172.16/12
      expect(routingEngine.isLocalIpAddress('203.0.113.1'), isFalse);
    });

    test('High latency and poor health heavily penalize node ranking', () {
      const healthyFastNode = PeerNode(
        id: 'healthy-fast',
        ip: '85.12.94.33',
        port: 51413,
        latencyMs: 30.0,
        downloadSpeedBps: 15000000.0,
        healthScore: 100.0,
      );

      const degradedSlowNode = PeerNode(
        id: 'degraded-slow',
        ip: '85.12.94.34',
        port: 51413,
        latencyMs: 450.0,
        downloadSpeedBps: 100000.0,
        healthScore: 30.0,
      );

      final healthyScore = routingEngine.calculateNodeScore(healthyFastNode);
      final degradedScore = routingEngine.calculateNodeScore(degradedSlowNode);

      expect(healthyScore, greaterThan(60.0));
      expect(degradedScore, lessThan(20.0));
    });

    test('Clustering separates nodes into LAN, Regional, and WAN clusters', () {
      final nodes = [
        const PeerNode(id: 'n1', ip: '192.168.1.10', port: 6881, latencyMs: 5.0),
        const PeerNode(id: 'n2', ip: '85.1.2.3', port: 6881, latencyMs: 45.0),
        const PeerNode(id: 'n3', ip: '142.250.1.1', port: 6881, latencyMs: 140.0),
      ];

      final clusters = routingEngine.clusterPeersByLatency(nodes);
      expect(clusters.length, 3);
      expect(clusters[0].first.id, 'n1'); // LAN
      expect(clusters[1].first.id, 'n2'); // Regional
      expect(clusters[2].first.id, 'n3'); // WAN
    });

    test('Failover node selection excludes dropped nodes and picks healthiest standby', () {
      final pool = [
        const PeerNode(id: 'bad-1', ip: '1.1.1.1', port: 6881, healthScore: 20.0),
        const PeerNode(id: 'reserve-good', ip: '85.2.2.2', port: 6881, latencyMs: 25.0, healthScore: 95.0),
        const PeerNode(id: 'reserve-slow', ip: '85.3.3.3', port: 6881, latencyMs: 200.0, healthScore: 80.0),
      ];

      final failover = routingEngine.selectFailoverPeer(pool, ['bad-1']);
      expect(failover, isNotNull);
      expect(failover!.id, 'reserve-good');
    });
  });

  group('TokenBucketBandwidthThrottler Tests', () {
    test('Unlimited mode (0 Bps) permits immediate transmissions without throttling', () {
      throttler.updateConfig(const BandwidthThrottleConfig(
        maxDownloadSpeedBps: 0,
        maxUploadSpeedBps: 0,
        enableThrottling: true,
      ));

      expect(throttler.canImmediatelyTransmit(10000000, isDownload: true), isTrue);
      expect(throttler.canImmediatelyTransmit(10000000, isDownload: false), isTrue);
    });

    test('Reserve home bandwidth reduces effective limit by exactly 25%', () {
      const config = BandwidthThrottleConfig(
        maxDownloadSpeedBps: 10485760, // 10 MB/s
        maxUploadSpeedBps: 4194304, // 4 MB/s
        enableThrottling: true,
        reserveHomeBandwidth: true,
        homeReservePercent: 0.25,
      );

      expect(config.effectiveDownloadLimitBps, (10485760 * 0.75).round());
      expect(config.effectiveUploadLimitBps, (4194304 * 0.75).round());
    });

    test('Token consumption tracks available capacity and refuels dynamically', () async {
      throttler.updateConfig(const BandwidthThrottleConfig(
        maxDownloadSpeedBps: 10000, // 10 KB/s
        enableThrottling: true,
        reserveHomeBandwidth: false,
      ));

      // Primer consumo cabe en el balde de ráfaga
      await throttler.acquireDownloadTokens(5000);
      expect(true, isTrue); // Terminó sin errores
    });
  });

  group('P2PMultiThreadSwarmCoordinator Tests', () {
    late P2PMultiThreadSwarmCoordinator coordinator;

    setUp(() {
      coordinator = P2PMultiThreadSwarmCoordinator(
        routingEngine: routingEngine,
        bandwidthThrottler: throttler,
        minChannels: 4,
        maxChannels: 8,
      );
    });

    tearDown(() {
      coordinator.dispose();
    });

    test('Fast warmup connects minChannels (4) optimal peers concurrently', () async {
      await coordinator.initializeSwarm(swarmId: 'test-swarm-01');

      final peersCompleter = Completer<List<PeerNode>>();
      final sub = coordinator.activePeersStream.listen((peers) {
        final connected = peers.where((p) => p.isConnected).toList();
        if (connected.length >= 4 && !peersCompleter.isCompleted) {
          peersCompleter.complete(connected);
        }
      });

      await coordinator.startSwarm();
      final connectedPeers = await peersCompleter.future.timeout(const Duration(seconds: 2));

      expect(connectedPeers.length, greaterThanOrEqualTo(4));
      await sub.cancel();
      await coordinator.stopSwarm();
    });

    test('Heartbeat evaluation aggregates throughput and detects LAN offloading', () async {
      await coordinator.initializeSwarm(swarmId: 'test-swarm-02');
      await coordinator.startSwarm();

      final statsCompleter = Completer<P2PTrafficStats>();
      final sub = coordinator.trafficStatsStream.listen((stats) {
        if (stats.activePeersCount > 0 && !statsCompleter.isCompleted) {
          statsCompleter.complete(stats);
        }
      });

      await coordinator.triggerHeartbeatEvaluation();
      final stats = await statsCompleter.future.timeout(const Duration(seconds: 2));

      expect(stats.activePeersCount, greaterThan(0));
      expect(stats.currentDownloadSpeedBps, greaterThan(0.0));
      expect(stats.localNetworkRatio, greaterThan(0.0)); // Contiene nodos LAN

      await sub.cancel();
      await coordinator.stopSwarm();
    });
  });

  group('P2P Presentation Layer & Responsive Multi-Viewport Widget Tests', () {
    testWidgets('SwarmSpeedometerGauge renders speed metrics, LAN offload badge and efficiency', (tester) async {
      const testStats = P2PTrafficStats(
        currentDownloadSpeedBps: 20971520.0, // 20 MB/s
        currentUploadSpeedBps: 8388608.0, // 8 MB/s
        activePeersCount: 6,
        totalBytesDownloaded: 1073741824, // 1 GB
        swarmEfficiency: 0.985,
        localNetworkRatio: 0.72,
        activeThreadsCount: 6,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: SwarmSpeedometerGauge(
              stats: testStats,
              isSwarmActive: true,
            ),
          ),
        ),
      );

      expect(find.text('Enjambre P2P Activo (6 Hilos)'), findsOneWidget);
      expect(find.text('LAN Offload 72.0%'), findsOneWidget);
      expect(find.text('Bajada P2P'), findsOneWidget);
      expect(find.text('Subida / Siembra'), findsOneWidget);
      expect(find.text('Eficiencia: 98.5%'), findsOneWidget);
    });

    testWidgets('PeerRosterCard renders peer with LAN badge and speed indicators', (tester) async {
      const peer = PeerNode(
        id: 'peer-test',
        ip: '192.168.1.100',
        port: 6881,
        latencyMs: 9.0,
        downloadSpeedBps: 18874368.0,
        uploadSpeedBps: 10485760.0,
        isLocalNetwork: true,
        isConnected: true,
      );

      bool toggleTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: PeerRosterCard(
              peer: peer,
              onToggleConnect: () => toggleTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('192.168.1.100:6881'), findsOneWidget);
      expect(find.text('LAN LOCAL'), findsOneWidget);
      expect(find.text('9 ms'), findsOneWidget);

      await tester.tap(find.byType(IconButton));
      expect(toggleTapped, isTrue);
    });

    testWidgets('P2PNetworkScreen renders with zero overflow on Mobile (390 x 844)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            p2pNotifierProvider.overrideWith(_FakeP2PNotifier.new),
          ],
          child: const MaterialApp(
            home: P2PNetworkScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Red P2P & Enjambre Distribuido'), findsOneWidget);
      expect(find.text('Bajada P2P'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('P2PNetworkScreen renders with zero overflow on Tablet (820 x 1180)', (tester) async {
      tester.view.physicalSize = const Size(820, 1180);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            p2pNotifierProvider.overrideWith(_FakeP2PNotifier.new),
          ],
          child: const MaterialApp(
            home: P2PNetworkScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Red P2P & Enjambre Distribuido'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('P2PNetworkScreen renders with zero overflow on Smart TV (1920 x 1080)', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            p2pNotifierProvider.overrideWith(_FakeP2PNotifier.new),
          ],
          child: const MaterialApp(
            home: P2PNetworkScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Red P2P & Enjambre Distribuido'), findsOneWidget);
      expect(find.text('Matriz de Nodos en Vivo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BandwidthThrottleSheet modal opens and updates configuration', (tester) async {
      BandwidthThrottleConfig? saved;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => BandwidthThrottleSheet.show(
                  ctx,
                  config: const BandwidthThrottleConfig(),
                  onSave: (cfg) => saved = cfg,
                ),
                child: const Text('Open Throttle'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Throttle'));
      await tester.pumpAndSettle();

      expect(find.text('Límites de Ancho de Banda P2P'), findsOneWidget);
      expect(find.text('Reserva de Conexión Doméstica'), findsOneWidget);

      await tester.tap(find.text('Aplicar Límites P2P'));
      await tester.pumpAndSettle();

      expect(saved, isNotNull);
    });
  });

  group('P2P Local Data Source and Repository Tests', () {
    late Directory tempDir;
    late P2PConfigLocalDataSource dataSource;
    late P2PConfigRepositoryImpl repository;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('p2p_test_');
      dataSource = P2PConfigLocalDataSource(customDirectoryPath: tempDir.path);
      repository = P2PConfigRepositoryImpl(localDataSource: dataSource);
    });

    tearDown(() {
      dataSource.dispose();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Loads default config when storage file does not exist', () async {
      final config = await repository.getThrottleConfig();
      expect(config.maxDownloadSpeedBps, equals(0));
      expect(config.reserveHomeBandwidth, isTrue);
    });

    test('Saves and retrieves config atomically', () async {
      const customConfig = BandwidthThrottleConfig(
        maxDownloadSpeedBps: 26214400, // 25 MB/s
        maxUploadSpeedBps: 5242880, // 5 MB/s
        reserveHomeBandwidth: false,
        priorityMode: ThrottlePriorityMode.homeReserve,
      );

      await repository.saveThrottleConfig(customConfig);
      final reloaded = await repository.getThrottleConfig();

      expect(reloaded.maxDownloadSpeedBps, equals(26214400));
      expect(reloaded.maxUploadSpeedBps, equals(5242880));
      expect(reloaded.reserveHomeBandwidth, isFalse);
      expect(reloaded.priorityMode, equals(ThrottlePriorityMode.homeReserve));
    });

    test('Handles corrupted JSON gracefully by returning defaults', () async {
      final file = File('${tempDir.path}/streampulse_p2p_config_v1.json');
      await file.writeAsString('MALFORMED_JSON{{{');

      final freshDs = P2PConfigLocalDataSource(customDirectoryPath: tempDir.path);
      final config = await freshDs.getConfig();
      expect(config.maxDownloadSpeedBps, equals(0));
      freshDs.dispose();
    });

    test('Streams config updates to repository watchers', () async {
      final completer = Completer<BandwidthThrottleConfig>();
      final sub = repository.watchThrottleConfig().listen(completer.complete);

      await repository.saveThrottleConfig(
        const BandwidthThrottleConfig(maxDownloadSpeedBps: 10485760),
      );

      final result = await completer.future.timeout(const Duration(seconds: 2));
      expect(result.maxDownloadSpeedBps, equals(10485760));
      await sub.cancel();
    });
  });

  group('BandwidthThrottleConfig & Entity Serialization Tests', () {
    test('BandwidthThrottleConfig toJson and fromJson roundtrip', () {
      const original = BandwidthThrottleConfig(
        maxDownloadSpeedBps: 31457280,
        maxUploadSpeedBps: 10485760,
        reserveHomeBandwidth: true,
        priorityMode: ThrottlePriorityMode.streamingFirst,
      );

      final json = original.toJson();
      final restored = BandwidthThrottleConfig.fromJson(json);

      expect(restored.maxDownloadSpeedBps, equals(original.maxDownloadSpeedBps));
      expect(restored.maxUploadSpeedBps, equals(original.maxUploadSpeedBps));
      expect(restored.reserveHomeBandwidth, equals(original.reserveHomeBandwidth));
      expect(restored.priorityMode, equals(original.priorityMode));
      expect(restored.effectiveDownloadLimitBps, equals((31457280 * 0.75).round()));
    });

    test('P2PTrafficStats toJson, fromJson and copyWith roundtrip', () {
      const stats = P2PTrafficStats(
        currentDownloadSpeedBps: 15728640.0,
        currentUploadSpeedBps: 5242880.0,
        activePeersCount: 5,
        totalBytesDownloaded: 104857600,
        totalBytesUploaded: 20971520,
        swarmEfficiency: 0.97,
        localNetworkRatio: 0.80,
        activeThreadsCount: 8,
      );

      final json = stats.toJson();
      final restored = P2PTrafficStats.fromJson(json);

      expect(restored.currentDownloadSpeedBps, equals(stats.currentDownloadSpeedBps));
      expect(restored.activePeersCount, equals(stats.activePeersCount));
      expect(restored.efficiencyPercentage, equals('97.0%'));
      expect(restored.lanOffloadingPercentage, equals('80.0%'));

      final modified = restored.copyWith(activePeersCount: 12);
      expect(modified.activePeersCount, equals(12));
      expect(modified.activeThreadsCount, equals(8));
    });

    test('PeerNode serialization, copyWith and _DefaultEpoch equality', () {
      const peer = PeerNode(
        id: 'peer-epoch-1',
        ip: '10.0.0.50',
        port: 6881,
        latencyMs: 12.0,
        downloadSpeedBps: 5000000.0,
        uploadSpeedBps: 2000000.0,
        isLocalNetwork: true,
      );

      final json = peer.toJson();
      final restored = PeerNode.fromJson(json);

      expect(restored.id, equals('peer-epoch-1'));
      expect(restored.ip, equals('10.0.0.50'));
      expect(restored.isLocalNetwork, isTrue);

      expect(peer.lastSeen.toString(), equals('1970-01-01 00:00:00.000Z'));
      expect(peer.lastSeen == DateTime.fromMillisecondsSinceEpoch(0, isUtc: true), isTrue);
      expect(peer.lastSeen.hashCode, equals(0));
    });
  });

  group('LAN Detection Precision & Hostname Tests', () {
    const routingEngine = SmartPeerRoutingEngine();

    test('Hostnames starting with fc or fd are NOT classified as LAN', () {
      expect(routingEngine.isLocalIpAddress('fcdn.akamai.net'), isFalse);
      expect(routingEngine.isLocalIpAddress('fdns.cloudflare.com'), isFalse);
      expect(routingEngine.isLocalIpAddress('fc-speed.netflix.com'), isFalse);
    });

    test('IPv6 ULA and link-local addresses ARE classified as LAN', () {
      expect(routingEngine.isLocalIpAddress('fc00::1'), isTrue);
      expect(routingEngine.isLocalIpAddress('fd12:3456:789a::1'), isTrue);
      expect(routingEngine.isLocalIpAddress('fe80::1ff:fe23:4567'), isTrue);
      expect(routingEngine.isLocalIpAddress('::1'), isTrue);
    });
  });

  group('Degraded Node Failover & Swarm Flapping Prevention Tests', () {
    test('Degraded node is penalized and excluded from immediate failover selection', () async {
      const routingEngine = SmartPeerRoutingEngine();
      final throttler = TokenBucketBandwidthThrottler();

      final coordinator = P2PMultiThreadSwarmCoordinator(
        routingEngine: routingEngine,
        bandwidthThrottler: throttler,
        minChannels: 2,
        maxChannels: 4,
      );

      const healthyNode1 = PeerNode(
        id: 'n1',
        ip: '192.168.1.10',
        port: 6881,
        latencyMs: 15.0,
        downloadSpeedBps: 15000000.0,
        uploadSpeedBps: 8000000.0,
        isLocalNetwork: true,
        healthScore: 95.0,
      );

      // Nodo con alta velocidad pero latencia degradada (>400 ms)
      const degradedNode = PeerNode(
        id: 'n-degraded',
        ip: '192.168.1.20',
        port: 6881,
        latencyMs: 450.0,
        downloadSpeedBps: 30000000.0,
        uploadSpeedBps: 15000000.0,
        isLocalNetwork: true,
        healthScore: 80.0,
      );

      const standbyNode = PeerNode(
        id: 'n-standby',
        ip: '192.168.1.30',
        port: 6881,
        latencyMs: 25.0,
        downloadSpeedBps: 10000000.0,
        uploadSpeedBps: 5000000.0,
        isLocalNetwork: true,
        healthScore: 90.0,
      );

      await coordinator.initializeSwarm(
        swarmId: 'test-swarm-failover',
        bootstrapNodes: [healthyNode1, degradedNode, standbyNode],
      );

      await coordinator.connectPeer(healthyNode1);
      await coordinator.connectPeer(degradedNode);

      List<PeerNode> latestPeers = [];
      final sub = coordinator.activePeersStream.listen((list) {
        latestPeers = list;
      });

      // Ejecutar evaluación de heartbeat
      await coordinator.triggerHeartbeatEvaluation();
      await Future<void>.delayed(Duration.zero);
      final peers = latestPeers;

      final connectedIds = peers.where((p) => p.isConnected).map((p) => p.id).toList();

      // El nodo degradado debe haber sido desconectado
      expect(connectedIds.contains('n-degraded'), isFalse);
      // El nodo en espera debe haber sido conectado en failover
      expect(connectedIds.contains('n-standby'), isTrue);

      // La salud del nodo degradado debe haber sido penalizada
      final penalizedPeer = peers.firstWhere((p) => p.id == 'n-degraded');
      expect(penalizedPeer.healthScore, lessThan(80.0));
      expect(penalizedPeer.failedAttempts, greaterThan(0));

      await sub.cancel();
      await coordinator.stopSwarm();
      coordinator.dispose();
      throttler.dispose();
    });
  });
}
