import 'dart:convert';
import 'package:flutter/material.dart';
import '../../domain/entities/scraping_execution_result.dart';

/// Visor de salida interactiva para registros extraídos y logs de sandbox
class ScrapingOutputViewer extends StatefulWidget {
  final ScrapingExecutionResult? result;

  const ScrapingOutputViewer({
    super.key,
    this.result,
  });

  @override
  State<ScrapingOutputViewer> createState() => _ScrapingOutputViewerState();
}

class _ScrapingOutputViewerState extends State<ScrapingOutputViewer>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('scraping_output_viewer'),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTabBar(context),
          SizedBox(
            height: 240,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecordsTab(context),
                _buildLogsTab(context),
                _buildRawTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: Colors.cyanAccent,
        unselectedLabelColor: Colors.white60,
        indicatorColor: Colors.cyanAccent,
        indicatorSize: TabBarIndicatorSize.label,
        tabs: const [
          Tab(text: 'Registros Extraídos'),
          Tab(text: 'Logs del Sandbox'),
          Tab(text: 'Previsualización'),
        ],
      ),
    );
  }

  Widget _buildRecordsTab(BuildContext context) {
    final records = widget.result?.extractedRecords ?? [];
    if (records.isEmpty) {
      return Center(
        child: Text(
          'Sin registros extraídos todavía.',
          style: TextStyle(color: Colors.grey[500], fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return Card(
          color: const Color(0xFF252525),
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: record.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key}: ',
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${entry.value}',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogsTab(BuildContext context) {
    final logs = widget.result?.logs ?? [];
    if (logs.isEmpty) {
      return Center(
        child: Text(
          'Sin logs generados.',
          style: TextStyle(color: Colors.grey[500], fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        final isError = log.contains('[ERROR]') || log.contains('[SECURITY]');
        final isWarn = log.contains('[WATCHDOG]') || log.contains('[MEMORY]');

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            log,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: isError
                  ? Colors.redAccent
                  : isWarn
                      ? Colors.orangeAccent
                      : Colors.white70,
            ),
          ),
        );
      },
    );
  }

  Widget _buildRawTab(BuildContext context) {
    final preview = widget.result?.rawOutputPreview ??
        (widget.result?.extractedRecords.isNotEmpty == true
            ? const JsonEncoder.withIndent('  ').convert(widget.result!.extractedRecords)
            : 'Sin previsualización de datos.');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: SelectableText(
        preview,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 11,
          color: Colors.greenAccent,
        ),
      ),
    );
  }
}
