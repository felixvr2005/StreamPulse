import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/cast_service.dart';
import '../../domain/entities/cast_device_entity.dart';
import 'cast_remote_control_sheet.dart';

class CastDialog extends ConsumerStatefulWidget {
  final String? currentMediaUrl;
  final String? currentMediaTitle;

  const CastDialog({
    super.key,
    this.currentMediaUrl,
    this.currentMediaTitle,
  });

  static Future<void> show(
    BuildContext context, {
    String? mediaUrl,
    String? mediaTitle,
  }) {
    return showDialog(
      context: context,
      builder: (_) => CastDialog(
        currentMediaUrl: mediaUrl,
        currentMediaTitle: mediaTitle,
      ),
    );
  }

  @override
  ConsumerState<CastDialog> createState() => _CastDialogState();
}

class _CastDialogState extends ConsumerState<CastDialog> {
  CastProtocol? _selectedFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(castServiceProvider.notifier).startDiscovery();
    });
  }

  IconData _iconForProtocol(CastProtocol protocol) {
    switch (protocol) {
      case CastProtocol.chromecast:
        return Icons.cast_rounded;
      case CastProtocol.dlna:
        return Icons.settings_input_antenna_rounded;
      case CastProtocol.airplay:
        return Icons.airplay_rounded;
      case CastProtocol.genericSmartTv:
        return Icons.tv_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final castState = ref.watch(castServiceProvider);
    final connected = castState.connectedDevice;

    final filteredDevices = _selectedFilter == null
        ? castState.availableDevices
        : castState.availableDevices.where((d) => d.protocol == _selectedFilter).toList();

    return AlertDialog(
      backgroundColor: const Color(0xFF141824),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(
            connected != null ? Icons.cast_connected_rounded : Icons.cast_rounded,
            color: connected != null ? const Color(0xFF00FF66) : const Color(0xFF00E5FF),
            size: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Transmitir a Pantalla',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAirPlayBanner(),
              if (connected != null) ...[
                const SizedBox(height: 14),
                _buildConnectedDeviceCard(connected, castState.isCasting),
              ],
              const SizedBox(height: 14),
              _buildProtocolFilters(),
              const SizedBox(height: 12),
              _buildDiscoveryHeader(castState.isScanning),
              const SizedBox(height: 8),
              _buildDeviceList(filteredDevices, connected, castState.isScanning),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar', style: TextStyle(color: Colors.white60)),
        ),
      ],
    );
  }

  Widget _buildAirPlayBanner() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF202638),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
        ref.read(castServiceProvider.notifier).showNativeAirPlayPicker();
        Navigator.of(context).pop();
      },
      child: const Row(
        children: [
          Icon(Icons.airplay_rounded, color: Colors.white, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AirPlay Nativo',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  'Apple TV, Smart TVs Samsung, LG, Sony y Roku',
                  style: TextStyle(color: Colors.white60, fontSize: 10),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white54, size: 20),
        ],
      ),
    );
  }

  Widget _buildConnectedDeviceCard(CastDeviceEntity connected, bool isCasting) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF00FF66).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00FF66).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF00FF66), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  connected.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => ref.read(castServiceProvider.notifier).disconnect(),
                child: const Text('Desconectar', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.settings_remote_rounded, size: 16),
              label: const Text('Abrir Control Remoto'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00E5FF),
                side: const BorderSide(color: Color(0xFF00E5FF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                CastRemoteControlSheet.show(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProtocolFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Todos', null),
          const SizedBox(width: 6),
          _buildFilterChip('Chromecast', CastProtocol.chromecast),
          const SizedBox(width: 6),
          _buildFilterChip('AirPlay', CastProtocol.airplay),
          const SizedBox(width: 6),
          _buildFilterChip('DLNA', CastProtocol.dlna),
          const SizedBox(width: 6),
          _buildFilterChip('Smart TV', CastProtocol.genericSmartTv),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, CastProtocol? protocol) {
    final isSelected = _selectedFilter == protocol;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF00E5FF),
      backgroundColor: const Color(0xFF1B2032),
      labelStyle: TextStyle(
        color: isSelected ? Colors.black : Colors.white70,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 11,
      ),
      onSelected: (_) => setState(() => _selectedFilter = protocol),
    );
  }

  Widget _buildDiscoveryHeader(bool isScanning) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'DISPOSITIVOS DISPONIBLES',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        if (isScanning)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00E5FF)),
          )
        else
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white60),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => ref.read(castServiceProvider.notifier).startDiscovery(),
          ),
      ],
    );
  }

  Widget _buildDeviceList(
    List<CastDeviceEntity> devices,
    CastDeviceEntity? connected,
    bool isScanning,
  ) {
    if (devices.isEmpty && isScanning) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24.0),
        child: Center(
          child: Text(
            'Buscando Smart TVs y Chromecast en la red...',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ),
      );
    }

    if (devices.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20.0),
        child: Center(
          child: Text(
            'No se encontraron dispositivos en la misma red Wi-Fi.',
            style: TextStyle(color: Colors.white38, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: devices.length,
      separatorBuilder: (_, _) => const Divider(color: Color(0xFF262D42), height: 1),
      itemBuilder: (context, index) {
        final device = devices[index];
        final isCurrent = connected?.id == device.id;

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF202638),
            child: Icon(
              _iconForProtocol(device.protocol),
              color: isCurrent ? const Color(0xFF00FF66) : const Color(0xFF00E5FF),
              size: 18,
            ),
          ),
          title: Text(
            device.name,
            style: TextStyle(
              color: isCurrent ? const Color(0xFF00FF66) : Colors.white,
              fontSize: 13,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            '${device.protocol.name.toUpperCase()} • ${device.endpoint}',
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          trailing: isCurrent
              ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00FF66), size: 20)
              : null,
          onTap: () async {
            final nav = Navigator.of(context);
            await ref.read(castServiceProvider.notifier).connect(device);
            if (widget.currentMediaUrl != null) {
              await ref.read(castServiceProvider.notifier).castMedia(
                    url: widget.currentMediaUrl!,
                    title: widget.currentMediaTitle ?? 'En vivo',
                  );
            }
            if (mounted) nav.pop();
          },
        );
      },
    );
  }
}
