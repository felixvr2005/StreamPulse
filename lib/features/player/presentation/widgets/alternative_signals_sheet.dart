import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sports/domain/entities/alternative_signal_entity.dart';
import '../../../sports/domain/entities/signal_quality_tier.dart';

class AlternativeSignalsSheet extends StatefulWidget {
  final List<AlternativeSignalEntity> signals;
  final AlternativeSignalEntity? currentSignal;
  final ValueChanged<AlternativeSignalEntity> onSelectSignal;

  const AlternativeSignalsSheet({
    super.key,
    required this.signals,
    this.currentSignal,
    required this.onSelectSignal,
  });

  static void show({
    required BuildContext context,
    required List<AlternativeSignalEntity> signals,
    AlternativeSignalEntity? currentSignal,
    required ValueChanged<AlternativeSignalEntity> onSelectSignal,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => AlternativeSignalsSheet(
        signals: signals,
        currentSignal: currentSignal,
        onSelectSignal: onSelectSignal,
      ),
    );
  }

  @override
  State<AlternativeSignalsSheet> createState() => _AlternativeSignalsSheetState();
}

class _AlternativeSignalsSheetState extends State<AlternativeSignalsSheet> {
  SignalQualityTier? _selectedTierFilter;

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedTierFilter == null
        ? widget.signals
        : widget.signals.where((s) => s.tier == _selectedTierFilter).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.70,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF16161C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            _buildHeader(context),
            _buildTierFilterChips(),
            const Divider(color: Colors.white12, height: 1),
            Flexible(
              child: filtered.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final signal = filtered[index];
                        final isSelected = widget.currentSignal?.id == signal.id;
                        return _buildSignalTile(context, signal, isSelected);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.satellite_alt_rounded, color: AppTheme.primary, size: 22),
          const SizedBox(width: 10),
          Text(
            'Señales Alternativas (${widget.signals.length})',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildTierFilterChips() {
    final tiers = [
      null, // All
      SignalQualityTier.tier4K,
      SignalQualityTier.tierFHD,
      SignalQualityTier.tierHD,
      SignalQualityTier.tierInternational,
      SignalQualityTier.tierBackup,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: tiers.map((tier) {
          final isSelected = _selectedTierFilter == tier;
          final label = tier?.displayName ?? 'Todas';
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedTierFilter = tier),
              selectedColor: AppTheme.primary,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.primary : Colors.white12,
              ),
              visualDensity: VisualDensity.compact,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSignalTile(BuildContext context, AlternativeSignalEntity signal, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTierColor(signal.tier).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _getTierColor(signal.tier), width: 0.8),
            ),
            child: Text(
              signal.tier.displayName,
              style: TextStyle(
                color: _getTierColor(signal.tier),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            signal.name,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Row(
            children: [
              if (signal.broadcaster != null) ...[
                Text(
                  signal.broadcaster!,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const Text(' • ', style: TextStyle(color: Colors.white30)),
              ],
              Icon(Icons.speed_rounded, size: 12, color: _getLatencyColor(signal.latencyMs)),
              const SizedBox(width: 3),
              Text(
                '${signal.latencyMs}ms',
                style: TextStyle(color: _getLatencyColor(signal.latencyMs), fontSize: 11),
              ),
            ],
          ),
          trailing: isSelected
              ? const Icon(Icons.check_circle_rounded, color: AppTheme.primary)
              : const Icon(Icons.play_circle_outline_rounded, color: Colors.white38),
          onTap: () {
            Navigator.pop(context);
            widget.onSelectSignal(signal);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          'No hay señales para el filtro seleccionado',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ),
    );
  }

  Color _getTierColor(SignalQualityTier tier) {
    switch (tier) {
      case SignalQualityTier.tier4K:
        return const Color(0xFF00E676);
      case SignalQualityTier.tierFHD:
        return const Color(0xFF2979FF);
      case SignalQualityTier.tierHD:
        return const Color(0xFFFF9100);
      case SignalQualityTier.tierInternational:
        return const Color(0xFFE040FB);
      case SignalQualityTier.tierBackup:
        return Colors.white54;
    }
  }

  Color _getLatencyColor(int latencyMs) {
    if (latencyMs < 100) return const Color(0xFF00E676);
    if (latencyMs < 250) return const Color(0xFFFFD600);
    return const Color(0xFFFF5252);
  }
}
