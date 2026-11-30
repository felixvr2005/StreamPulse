import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/scraping_sandbox_coordinator.dart';
import '../../domain/entities/scraping_rule_type.dart';
import '../../domain/entities/scraping_script_rule.dart';
import '../providers/scraping_sandbox_providers.dart';
import '../widgets/scraping_output_viewer.dart';
import '../widgets/scraping_preset_chips.dart';
import '../widgets/scraping_telemetry_card.dart';

/// Pantalla interactiva del playground de scraping para desarrolladores de addons
class ScrapingPlaygroundScreen extends ConsumerStatefulWidget {
  const ScrapingPlaygroundScreen({super.key});

  @override
  ConsumerState<ScrapingPlaygroundScreen> createState() => _ScrapingPlaygroundScreenState();
}

class _ScrapingPlaygroundScreenState extends ConsumerState<ScrapingPlaygroundScreen> {
  late TextEditingController _urlController;
  late TextEditingController _htmlController;

  @override
  void initState() {
    super.initState();
    final initialRequest = ref.read(scrapingPlaygroundCoordinatorProvider).currentRequest;
    _urlController = TextEditingController(text: initialRequest.targetUrl);
    _htmlController = TextEditingController(text: initialRequest.customHtmlPayload ?? '');
  }

  @override
  void dispose() {
    _urlController.dispose();
    _htmlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scrapingPlaygroundCoordinatorProvider);
    final coordinator = ref.read(scrapingPlaygroundCoordinatorProvider.notifier);

    ref.listen<ScrapingPlaygroundState>(
      scrapingPlaygroundCoordinatorProvider,
      (previous, next) {
        if (_urlController.text != next.currentRequest.targetUrl) {
          _urlController.text = next.currentRequest.targetUrl;
        }
        final nextPayload = next.currentRequest.customHtmlPayload ?? '';
        if (_htmlController.text != nextPayload) {
          _htmlController.text = nextPayload;
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Scraping Sandbox Playground'),
        ),
        elevation: 1,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: ElevatedButton.icon(
              key: const Key('scraping_run_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: state.isExecuting ? null : coordinator.executeCurrentRequest,
              icon: state.isExecuting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Icon(Icons.play_arrow, size: 18),
              label: Text(
                state.isExecuting ? '...' : 'Ejecutar',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 800;
          if (isTablet) {
            return _buildTabletDualPane(context, state, coordinator);
          }
          return _buildMobileSinglePane(context, state, coordinator);
        },
      ),
    );
  }

  Widget _buildTabletDualPane(
    BuildContext context,
    ScrapingPlaygroundState state,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPresetsSection(context, state, coordinator),
                const SizedBox(height: 12),
                _buildInputsSection(context, coordinator),
                const SizedBox(height: 12),
                _buildRulesSection(context, state, coordinator),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScrapingTelemetryCard(
                  result: state.currentResult,
                  isExecuting: state.isExecuting,
                ),
                const SizedBox(height: 16),
                ScrapingOutputViewer(result: state.currentResult),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileSinglePane(
    BuildContext context,
    ScrapingPlaygroundState state,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPresetsSection(context, state, coordinator),
          const SizedBox(height: 12),
          _buildInputsSection(context, coordinator),
          const SizedBox(height: 12),
          _buildRulesSection(context, state, coordinator),
          const SizedBox(height: 16),
          ScrapingTelemetryCard(
            result: state.currentResult,
            isExecuting: state.isExecuting,
          ),
          const SizedBox(height: 12),
          ScrapingOutputViewer(result: state.currentResult),
        ],
      ),
    );
  }

  Widget _buildPresetsSection(
    BuildContext context,
    ScrapingPlaygroundState state,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Presets Preconfigurados',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ScrapingPresetChips(
          presets: state.presets,
          onSelectPreset: coordinator.loadPreset,
        ),
      ],
    );
  }

  Widget _buildInputsSection(
    BuildContext context,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Parámetros de Entrada',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('scraping_url_input'),
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Target URL',
                hintText: 'https://ejemplo.com/stream.m3u8',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.link, size: 20),
              ),
              onChanged: coordinator.setTargetUrl,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('scraping_payload_input'),
              controller: _htmlController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'HTML / Text Payload de Prueba (Offline)',
                hintText: 'Pega aquí el HTML crudo para probar sin tocar la red',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: coordinator.setCustomHtml,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRulesSection(
    BuildContext context,
    ScrapingPlaygroundState state,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Reglas Declarativas (${state.currentRequest.rules.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.cyanAccent),
                  tooltip: 'Añadir Regla',
                  onPressed: () => _showAddRuleDialog(context, coordinator),
                ),
              ],
            ),
            const Divider(height: 16),
            if (state.currentRequest.rules.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Sin reglas configuradas.', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              )
            else
              ...state.currentRequest.rules.asMap().entries.map((entry) {
                final index = entry.key;
                final rule = entry.value;
                return _buildRuleTile(context, index, rule, coordinator);
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleTile(
    BuildContext context,
    int index,
    ScrapingScriptRule rule,
    ScrapingSandboxCoordinator coordinator,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.cyan.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              rule.type.name,
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rule.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                if (rule.selector != null)
                  Text(
                    'Selector: ${rule.selector}',
                    style: TextStyle(color: Colors.grey[400], fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (rule.regexPattern != null)
                  Text(
                    'Regex: ${rule.regexPattern}',
                    style: TextStyle(color: Colors.grey[400], fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
            tooltip: 'Eliminar Regla',
            onPressed: () => coordinator.removeRule(index),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddRuleDialog(
    BuildContext context,
    ScrapingSandboxCoordinator coordinator,
  ) async {
    await showDialog(
      context: context,
      builder: (dialogCtx) => _AddRuleDialog(
        onRuleAdded: (rule) => coordinator.addRule(rule),
      ),
    );
  }
}

class _AddRuleDialog extends StatefulWidget {
  final ValueChanged<ScrapingScriptRule> onRuleAdded;

  const _AddRuleDialog({required this.onRuleAdded});

  @override
  State<_AddRuleDialog> createState() => _AddRuleDialogState();
}

class _AddRuleDialogState extends State<_AddRuleDialog> {
  final _nameCtrl = TextEditingController();
  final _selectorCtrl = TextEditingController();
  ScrapingRuleType _selectedType = ScrapingRuleType.htmlCss;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _selectorCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isNotEmpty) {
      widget.onRuleAdded(
        ScrapingScriptRule(
          name: _nameCtrl.text.trim(),
          type: _selectedType,
          selector: _selectorCtrl.text.trim(),
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva Regla'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('rule_name_input'),
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Nombre Campo (e.g. title)'),
          ),
          DropdownButton<ScrapingRuleType>(
            value: _selectedType,
            isExpanded: true,
            items: ScrapingRuleType.values.map((t) {
              return DropdownMenuItem(value: t, child: Text(t.label));
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedType = val);
            },
          ),
          TextField(
            controller: _selectorCtrl,
            decoration: const InputDecoration(labelText: 'Selector CSS / Regex / Attr'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Añadir'),
        ),
      ],
    );
  }
}
