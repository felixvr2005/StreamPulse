import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/pairing_payload.dart';
import '../providers/sync_providers.dart';

class PairingQrDialog extends ConsumerStatefulWidget {
  const PairingQrDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const PairingQrDialog(),
    );
  }

  @override
  ConsumerState<PairingQrDialog> createState() => _PairingQrDialogState();
}

class _PairingQrDialogState extends ConsumerState<PairingQrDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _portController =
      TextEditingController(text: '7890');
  final TextEditingController _tokenController = TextEditingController();

  PairingPayload? _currentPayload;
  Timer? _countdownTimer;
  int _secondsRemaining = 300;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _generateLocalPayload();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _countdownTimer?.cancel();
    _ipController.dispose();
    _portController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _generateLocalPayload() {
    final syncService = ref.read(cloudSyncServiceProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final exp = now + (5 * 60 * 1000); // 5 minutos

    _currentPayload = PairingPayload(
      deviceId: syncService.deviceId,
      deviceName: syncService.deviceName,
      localIps: const ['192.168.1.100'],
      port: 7890,
      pairingToken: 'SYNC-${now.toString().substring(7)}',
      publicKeyHex: '04a1b2c3d4e5f6',
      expiresAtEpochMs: exp,
    );

    _countdownTimer?.cancel();
    _secondsRemaining = 300;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 16,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          const SizedBox(height: 12),
          _buildHeader(),
          const SizedBox(height: 16),
          _buildTabBar(),
          const SizedBox(height: 16),
          SizedBox(
            height: 330,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildQrTab(),
                _buildManualIpTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.qr_code_scanner_rounded,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Emparejamiento P2P & AP Isolation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Conexión directa por QR o IP para redes restringidas',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      indicatorColor: AppTheme.primary,
      labelColor: AppTheme.primary,
      unselectedLabelColor: Colors.white60,
      tabs: const [
        Tab(icon: Icon(Icons.qr_code_2_rounded), text: 'Código QR'),
        Tab(icon: Icon(Icons.settings_ethernet_rounded), text: 'IP Directa'),
      ],
    );
  }

  Widget _buildQrTab() {
    final payload = _currentPayload;
    if (payload == null) return const SizedBox.shrink();

    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    final timeFormatted =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.qr_code_rounded,
            size: 130,
            color: Colors.black.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Token: ${payload.pairingToken}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Expira en: $timeFormatted',
          style: TextStyle(
            color: _secondsRemaining > 30 ? Colors.white60 : Colors.redAccent,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildManualIpTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: _ipController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Dirección IP Local (Ej: 192.168.1.45)',
              labelStyle: TextStyle(color: Colors.white60),
              prefixIcon: Icon(Icons.wifi_tethering, color: Colors.white60),
            ),
          ),
          const SizedBox(height: 10),
          _buildPortAndTokenRow(),
          const SizedBox(height: 18),
          _buildConnectButton(),
        ],
      ),
    );
  }

  Widget _buildPortAndTokenRow() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: TextField(
            controller: _portController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Puerto',
              labelStyle: TextStyle(color: Colors.white60),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TextField(
            controller: _tokenController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Token Efímero',
              labelStyle: TextStyle(color: Colors.white60),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectButton() {
    return ElevatedButton.icon(
      onPressed: _isConnecting ? null : _handleManualConnect,
      icon: _isConnecting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.link_rounded),
      label: Text(
        _isConnecting ? 'Conectando...' : 'Conectar por IP Directa',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.black,
        minimumSize: const Size.fromHeight(46),
      ),
    );
  }

  Future<void> _handleManualConnect() async {
    final ip = _ipController.text.trim();
    final portStr = _portController.text.trim();
    if (ip.isEmpty) return;

    setState(() => _isConnecting = true);
    final port = int.tryParse(portStr) ?? 7890;
    final wsUrl = 'ws://$ip:$port';

    try {
      final success =
          await ref.read(cloudSyncServiceProvider).connectToRemoteHub(wsUrl);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Conectado exitosamente con $ip'
                  : 'Fallo al conectar con $ip',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }
}
