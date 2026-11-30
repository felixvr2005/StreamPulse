import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sync/presentation/models/catalog_sync_state.dart';
import '../../../sync/presentation/providers/catalog_sync_providers.dart';

class LogEvent {
  final DateTime timestamp;
  final String level; // 'INFO', 'WARN', 'ERROR'
  final String message;
  final String? details;

  const LogEvent({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  String get formattedTime {
    final t = timestamp.toLocal();
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    final s = t.second.toString().padLeft(2, '0');
    final ms = t.millisecond.toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }
}

class AppLogger {
  static final AppLogger instance = AppLogger._();
  AppLogger._();

  static const int _maxLogs = 500;
  final List<LogEvent> _logs = [];
  final ValueNotifier<int> logCountNotifier = ValueNotifier(0);

  List<LogEvent> get logs => List.unmodifiable(_logs);

  void log(String level, String message, [String? details]) {
    if (_logs.length >= _maxLogs) {
      _logs.removeAt(0);
    }
    _logs.add(
      LogEvent(
        timestamp: DateTime.now(),
        level: level,
        message: message,
        details: details,
      ),
    );
    logCountNotifier.value++;
  }

  void info(String message) => log('INFO', message);
  void warn(String message) => log('WARN', message);
  void error(String message, [String? details]) => log('ERROR', message, details);

  void clear() {
    _logs.clear();
    logCountNotifier.value = 0;
  }
}

class DebugConsoleScreen extends ConsumerStatefulWidget {
  const DebugConsoleScreen({super.key});

  @override
  ConsumerState<DebugConsoleScreen> createState() => _DebugConsoleScreenState();
}

class _DebugConsoleScreenState extends ConsumerState<DebugConsoleScreen> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        title: const Text(
          'TERMINAL DIAGNÓSTICO (DEBUGGER)',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: Color(0xFF00FF66),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.white70),
            tooltip: 'Limpiar logs',
            onPressed: () {
              AppLogger.instance.clear();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const _CatalogSyncDiagnosticsPanel(),
          _buildFilterBar(),
          Expanded(child: _buildLogViewer()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: const Color(0xFF161616),
      child: Row(
        children: ['ALL', 'INFO', 'WARN', 'ERROR'].map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
              selected: isSelected,
              selectedColor: const Color(0xFF00FF66),
              backgroundColor: const Color(0xFF222222),
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (val) => setState(() => _selectedFilter = filter),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogViewer() {
    return ValueListenableBuilder<int>(
      valueListenable: AppLogger.instance.logCountNotifier,
      builder: (context, count, child) {
        final allLogs = AppLogger.instance.logs;
        final filteredLogs = _selectedFilter == 'ALL'
            ? allLogs
            : allLogs.where((l) => l.level == _selectedFilter).toList();

        if (filteredLogs.isEmpty) {
          return const Center(
            child: Text(
              'No hay logs registrados en memoria.',
              style: TextStyle(color: Colors.white30, fontFamily: 'monospace'),
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(12),
          itemCount: filteredLogs.length,
          itemBuilder: (context, index) => _buildLogItem(filteredLogs[index]),
        );
      },
    );
  }

  Widget _buildLogItem(LogEvent item) {
    Color levelColor = const Color(0xFF00FF66);
    if (item.level == 'WARN') levelColor = Colors.amber;
    if (item.level == 'ERROR') levelColor = Colors.redAccent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '[${item.formattedTime}] ',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
            TextSpan(
              text: '${item.level}: ',
              style: TextStyle(color: levelColor, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            TextSpan(
              text: item.message,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            if (item.details != null)
              TextSpan(
                text: '\n   -> ${item.details}',
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
          ],
        ),
        style: const TextStyle(fontFamily: 'monospace'),
      ),
    );
  }
}

class _CatalogSyncDiagnosticsPanel extends ConsumerWidget {
  const _CatalogSyncDiagnosticsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(catalogSyncNotifierProvider);

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF181818),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _resolveStatusColor(syncState.status), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(syncState),
          const SizedBox(height: 8),
          _buildMetrics(syncState),
          const SizedBox(height: 10),
          _buildActionButton(ref, syncState),
        ],
      ),
    );
  }

  Widget _buildHeader(CatalogSyncState syncState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.sync_rounded, color: _resolveStatusColor(syncState.status), size: 18),
            const SizedBox(width: 8),
            const Text(
              'MOTOR DE CATÁLOGO (SYNC ENGINE)',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        _buildStatusBadge(syncState.status),
      ],
    );
  }

  Widget _buildMetrics(CatalogSyncState syncState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ítems indexados: ${syncState.totalItemsIndexed} | Duración: ${syncState.elapsedDuration.inSeconds}s',
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white70),
        ),
        if (syncState.currentPlatform != null)
          Text(
            'Plataforma en proceso: ${syncState.currentPlatform}',
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Color(0xFF00FF66)),
          ),
      ],
    );
  }

  Widget _buildActionButton(WidgetRef ref, CatalogSyncState syncState) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00FF66),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: syncState.isSyncing
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
              )
            : const Icon(Icons.refresh_rounded, size: 16),
        label: Text(
          syncState.isSyncing ? 'Sincronizando...' : 'Forzar Sincronización',
          style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12),
        ),
        onPressed: syncState.isSyncing
            ? null
            : () => ref.read(catalogSyncNotifierProvider.notifier).forceFullSync(),
      ),
    );
  }

  Widget _buildStatusBadge(SyncEngineStatus status) {
    final color = _resolveStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _resolveStatusColor(SyncEngineStatus status) {
    switch (status) {
      case SyncEngineStatus.syncing:
        return Colors.cyanAccent;
      case SyncEngineStatus.completed:
        return const Color(0xFF00FF66);
      case SyncEngineStatus.error:
        return Colors.redAccent;
      case SyncEngineStatus.idle:
        return Colors.white54;
    }
  }
}
