import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/services/cloud_sync_service.dart';
import '../../domain/entities/sync_device.dart';
import '../providers/sync_providers.dart';

class CloudSyncDialog extends ConsumerStatefulWidget {
  const CloudSyncDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const CloudSyncDialog(),
    );
  }

  @override
  ConsumerState<CloudSyncDialog> createState() => _CloudSyncDialogState();
}

class _CloudSyncDialogState extends ConsumerState<CloudSyncDialog> {
  final TextEditingController _urlController = TextEditingController(text: 'ws://192.168.1.100:7890');
  final TextEditingController _nameController = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    final service = ref.read(cloudSyncServiceProvider);
    _nameController.text = service.deviceName;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  IconData _iconForDevice(DeviceType type) {
    switch (type) {
      case DeviceType.tv:
        return Icons.tv_rounded;
      case DeviceType.desktop:
        return Icons.computer_rounded;
      case DeviceType.tablet:
        return Icons.tablet_mac_rounded;
      case DeviceType.mobile:
        return Icons.phone_iphone_rounded;
      default:
        return Icons.devices_other_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(cloudSyncServiceProvider);
    final mode = service.mode;
    final devices = service.server.connectedDevices;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.cloud_sync_rounded, color: Colors.blueAccent, size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Sincronización en Tiempo Real',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mode == CloudSyncMode.disabled
                        ? Colors.grey.withValues(alpha: 0.2)
                        : Colors.greenAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: mode == CloudSyncMode.disabled ? Colors.white24 : Colors.greenAccent,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    mode == CloudSyncMode.hubServer
                        ? 'HUB SERVIDOR'
                        : mode == CloudSyncMode.client
                            ? 'CONECTADO'
                            : 'OFFLINE',
                    style: TextStyle(
                      color: mode == CloudSyncMode.disabled ? Colors.white70 : Colors.greenAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Sincroniza el segundo exacto de reproducción, historial y favoritos entre PC, Mac, Fire Stick, Google TV y Móviles.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const Divider(color: Colors.white12, height: 24),

            // 1. Nombre de este dispositivo
            Row(
              children: [
                const Icon(Icons.badge_rounded, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                const Text('Nombre de este dispositivo:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const Spacer(),
                SizedBox(
                  width: 160,
                  height: 36,
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      filled: true,
                      fillColor: Colors.black26,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onSubmitted: (val) => service.setCustomDeviceName(val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Opciones de Sincronización
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Modo de Operación',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  // Botón Activar Hub Local (Smart TV / Mac / PC)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.router_rounded, color: Colors.white, size: 20),
                    ),
                    title: const Text('Activar como Hub Servidor Local',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Ideal para tu Smart TV, Mac o PC principal en el hogar (Puerto 7890).',
                        style: TextStyle(color: Colors.white54, fontSize: 11)),
                    trailing: Switch(
                      value: mode == CloudSyncMode.hubServer,
                      activeThumbColor: Colors.blueAccent,
                      onChanged: _isProcessing
                          ? null
                          : (val) async {
                              setState(() => _isProcessing = true);
                              if (val) {
                                await service.startLocalHubServer();
                              } else {
                                await service.stopSync();
                              }
                              setState(() => _isProcessing = false);
                            },
                    ),
                  ),
                  const Divider(color: Colors.white10),

                  // Conectar a Servidor Remoto o Hub
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.link_rounded, color: Colors.white, size: 20),
                    ),
                    title: const Text('Conectar a Hub Remoto (WebSocket)',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 38,
                                child: TextField(
                                  controller: _urlController,
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                    hintText: 'ws://192.168.1.X:7890',
                                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                                    filled: true,
                                    fillColor: Colors.black38,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: mode == CloudSyncMode.client ? Colors.redAccent : AppTheme.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              onPressed: _isProcessing
                                  ? null
                                  : () async {
                                      setState(() => _isProcessing = true);
                                      if (mode == CloudSyncMode.client) {
                                        await service.stopSync();
                                      } else {
                                        await service.connectToRemoteHub(_urlController.text.trim());
                                      }
                                      setState(() => _isProcessing = false);
                                    },
                              child: Text(
                                mode == CloudSyncMode.client ? 'Desconectar' : 'Conectar',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Dispositivos Sincronizados
            if (devices.isNotEmpty) ...[
              const Text(
                'Dispositivos Conectados en Tiempo Real',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 140),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final dev = devices[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_iconForDevice(dev.type), color: Colors.blueAccent, size: 20),
                      title: Text(dev.name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      subtitle: Text('Plataforma: ${dev.platform}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
                      trailing: const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 16),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],

            // 4. Botón de Cerrar
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
