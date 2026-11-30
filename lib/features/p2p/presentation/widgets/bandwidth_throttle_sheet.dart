import 'package:flutter/material.dart';
import '../../domain/entities/bandwidth_throttle_config.dart';

/// Modal interactivo para configurar los límites de ancho de banda y la reserva hogareña.
class BandwidthThrottleSheet extends StatefulWidget {
  final BandwidthThrottleConfig initialConfig;
  final ValueChanged<BandwidthThrottleConfig> onSave;

  const BandwidthThrottleSheet({
    super.key,
    required this.initialConfig,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required BandwidthThrottleConfig config,
    required ValueChanged<BandwidthThrottleConfig> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141824),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BandwidthThrottleSheet(
        initialConfig: config,
        onSave: onSave,
      ),
    );
  }

  @override
  State<BandwidthThrottleSheet> createState() => _BandwidthThrottleSheetState();
}

class _BandwidthThrottleSheetState extends State<BandwidthThrottleSheet> {
  late int _dlLimit;
  late int _ulLimit;
  late bool _reserveHome;
  late ThrottlePriorityMode _priorityMode;

  @override
  void initState() {
    super.initState();
    _dlLimit = widget.initialConfig.maxDownloadSpeedBps;
    _ulLimit = widget.initialConfig.maxUploadSpeedBps;
    _reserveHome = widget.initialConfig.reserveHomeBandwidth;
    _priorityMode = widget.initialConfig.priorityMode;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme),
          const SizedBox(height: 12),
          _buildSpeedSelector(
            title: 'Límite de Bajada P2P',
            currentValue: _dlLimit,
            options: [
              {'label': 'Ilimitado', 'val': 0},
              {'label': '10 MB/s', 'val': 10 * 1024 * 1024},
              {'label': '25 MB/s', 'val': 25 * 1024 * 1024},
              {'label': '50 MB/s', 'val': 50 * 1024 * 1024},
            ],
            onChanged: (val) => setState(() => _dlLimit = val),
          ),
          const SizedBox(height: 14),
          _buildSpeedSelector(
            title: 'Límite de Subida (Siembra)',
            currentValue: _ulLimit,
            options: [
              {'label': '1 MB/s', 'val': 1024 * 1024},
              {'label': '5 MB/s', 'val': 5 * 1024 * 1024},
              {'label': '10 MB/s', 'val': 10 * 1024 * 1024},
              {'label': 'Ilimitado', 'val': 0},
            ],
            onChanged: (val) => setState(() => _ulLimit = val),
          ),
          const SizedBox(height: 16),
          _buildHomeReserveSection(),
          const SizedBox(height: 20),
          _buildApplyButton(),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Límites de Ancho de Banda P2P',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white54),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildHomeReserveSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2030),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _reserveHome
              ? const Color(0xFF00FF66).withValues(alpha: 0.3)
              : const Color(0xFF262D42),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.home_outlined, color: Color(0xFF00FF66), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reserva de Conexión Doméstica',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  'Protege el 25% del ancho de banda para llamadas, teletrabajo y navegación del hogar.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
                ),
              ],
            ),
          ),
          Switch(
            value: _reserveHome,
            activeThumbColor: const Color(0xFF00FF66),
            onChanged: (val) => setState(() => _reserveHome = val),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00E5FF),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () {
          final updated = widget.initialConfig.copyWith(
            maxDownloadSpeedBps: _dlLimit,
            maxUploadSpeedBps: _ulLimit,
            reserveHomeBandwidth: _reserveHome,
            priorityMode: _priorityMode,
          );
          widget.onSave(updated);
          Navigator.of(context).pop();
        },
        child: const Text('Aplicar Límites P2P', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSpeedSelector({
    required String title,
    required int currentValue,
    required List<Map<String, dynamic>> options,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final val = opt['val'] as int;
              final label = opt['label'] as String;
              final isSelected = currentValue == val;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: isSelected,
                  selectedColor: const Color(0xFF00E5FF),
                  backgroundColor: const Color(0xFF1B2030),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  onSelected: (selected) {
                    if (selected) onChanged(val);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
