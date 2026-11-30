import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/peer_node.dart';
import '../providers/p2p_providers.dart';
import '../providers/p2p_state.dart';
import '../widgets/bandwidth_throttle_sheet.dart';
import '../widgets/peer_roster_card.dart';
import '../widgets/swarm_metric_tile.dart';
import '../widgets/swarm_speedometer_gauge.dart';

/// Pantalla principal de gestión y monitorización de la red P2P distribuida.
class P2PNetworkScreen extends ConsumerWidget {
  const P2PNetworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(p2pNotifierProvider);
    final notifier = ref.read(p2pNotifierProvider.notifier);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1019),
      appBar: AppBar(
        title: const Text('Red P2P & Enjambre Distribuido'),
        backgroundColor: const Color(0xFF131722),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              state.isSwarmActive ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
              color: state.isSwarmActive ? const Color(0xFF00FF66) : Colors.white70,
            ),
            tooltip: state.isSwarmActive ? 'Pausar Enjambre P2P' : 'Iniciar Enjambre P2P',
            onPressed: () {
              if (state.isSwarmActive) {
                notifier.stopSwarm();
              } else {
                notifier.startSwarm();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Configurar Límite de Ancho de Banda',
            onPressed: () => BandwidthThrottleSheet.show(
              context,
              config: state.throttleConfig,
              onSave: (cfg) => notifier.updateThrottleConfig(cfg),
            ),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00FF66)))
          : LayoutBuilder(
              builder: (context, constraints) {
                if (screenWidth >= 1200) {
                  return _buildTvLayout(context, ref, state, notifier);
                } else if (screenWidth >= 600) {
                  return _buildTabletLayout(context, ref, state, notifier);
                } else {
                  return _buildMobileLayout(context, ref, state, notifier);
                }
              },
            ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    WidgetRef ref,
    P2PState state,
    P2PNotifier notifier,
  ) {
    final filteredPeers = state.filteredPeers;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SwarmSpeedometerGauge(
            stats: state.stats,
            isSwarmActive: state.isSwarmActive,
          ),
        ),
        SliverToBoxAdapter(
          child: _buildMetricRow(state),
        ),
        SliverToBoxAdapter(
          child: _buildFilterChips(state, notifier),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        if (filteredPeers.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No hay nodos que coincidan con el filtro seleccionado',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final peer = filteredPeers[index];
                return PeerRosterCard(
                  key: ValueKey(peer.id),
                  peer: peer,
                  onToggleConnect: () => notifier.togglePeer(peer),
                );
              },
              childCount: filteredPeers.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildTabletLayout(
    BuildContext context,
    WidgetRef ref,
    P2PState state,
    P2PNotifier notifier,
  ) {
    final filteredPeers = state.filteredPeers;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SwarmSpeedometerGauge(
                  stats: state.stats,
                  isSwarmActive: state.isSwarmActive,
                ),
                _buildMetricRow(state),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              _buildFilterChips(state, notifier),
              const SizedBox(height: 8),
              Expanded(
                child: filteredPeers.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay nodos que coincidan con el filtro seleccionado',
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredPeers.length,
                        itemBuilder: (context, index) {
                          final peer = filteredPeers[index];
                          return PeerRosterCard(
                            key: ValueKey(peer.id),
                            peer: peer,
                            onToggleConnect: () => notifier.togglePeer(peer),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTvLayout(
    BuildContext context,
    WidgetRef ref,
    P2PState state,
    P2PNotifier notifier,
  ) {
    final filteredPeers = state.filteredPeers;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SwarmSpeedometerGauge(
                  stats: state.stats,
                  isSwarmActive: state.isSwarmActive,
                ),
                _buildMetricRow(state),
              ],
            ),
          ),
        ),
        const VerticalDivider(color: Color(0xFF242A3D), width: 1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTvMatrixHeader(state, notifier),
              Expanded(child: _buildTvGrid(filteredPeers, notifier)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTvMatrixHeader(P2PState state, P2PNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Matriz de Nodos en Vivo',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _buildFilterChips(state, notifier),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTvGrid(List<PeerNode> filteredPeers, P2PNotifier notifier) {
    if (filteredPeers.isEmpty) {
      return const Center(
        child: Text(
          'No hay nodos que coincidan con el filtro seleccionado',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredPeers.length,
      itemBuilder: (context, index) {
        final peer = filteredPeers[index];
        return PeerRosterCard(
          key: ValueKey(peer.id),
          peer: peer,
          onToggleConnect: () => notifier.togglePeer(peer),
        );
      },
    );
  }

  Widget _buildMetricRow(P2PState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: SwarmMetricTile(
              label: 'Hilos Conectados',
              value: '${state.stats.activeThreadsCount} Canales',
              icon: Icons.alt_route_rounded,
              accentColor: const Color(0xFF00E5FF),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SwarmMetricTile(
              label: 'Límite Hogareño',
              value: state.throttleConfig.reserveHomeBandwidth ? '25% Reserva' : 'Libre',
              icon: Icons.shield_outlined,
              accentColor: const Color(0xFF00FF66),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(P2PState state, P2PNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip('Todos (${state.peers.length})', PeerFilter.all, state.filter, notifier),
            const SizedBox(width: 8),
            _buildChip('Red Local (LAN)', PeerFilter.lanOnly, state.filter, notifier),
            const SizedBox(width: 8),
            _buildChip('Alta Velocidad', PeerFilter.highSpeed, state.filter, notifier),
            const SizedBox(width: 8),
            _buildChip('Conectados', PeerFilter.activeOnly, state.filter, notifier),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(
    String label,
    PeerFilter filter,
    PeerFilter current,
    P2PNotifier notifier,
  ) {
    final isSelected = filter == current;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF00FF66),
      backgroundColor: const Color(0xFF161A28),
      labelStyle: TextStyle(
        color: isSelected ? Colors.black : Colors.white70,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (selected) {
        if (selected) notifier.setFilter(filter);
      },
    );
  }
}
