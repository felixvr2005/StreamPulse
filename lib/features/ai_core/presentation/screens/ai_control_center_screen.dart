import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/ai_telemetry_models.dart';
import '../providers/ai_controller_provider.dart';

/// Centro de Control de la IA Autónoma Local y Entrenamiento ML ("Mano Derecha").
class AiControlCenterScreen extends ConsumerWidget {
  const AiControlCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(streamPulseAiControllerProvider);
    final controller = ref.read(streamPulseAiControllerProvider.notifier);

    final sortedServers = aiState.serverTelemetry.values.toList()
      ..sort((a, b) => b.successRate.compareTo(a.successRate));

    return Scaffold(
      backgroundColor: const Color(0xFF090B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10141A),
        title: const Text(
          'Asistente IA Local & ML',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Copiar Dataset ML (JSON)',
            icon: const Icon(Icons.download_rounded, color: Color(0xFF00FFA3)),
            onPressed: () {
              final json = controller.exportDatasetJson();
              Clipboard.setData(ClipboardData(text: json));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Dataset ML copiado (${aiState.totalSamples} episodios reales)'),
                  backgroundColor: const Color(0xFF1E1E24),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeaderCard(aiState, controller, context),
          const SizedBox(height: 16),
          _buildWeightsCard(aiState.weights),
          const SizedBox(height: 16),
          _buildSectionTitle('Ranking Inteligente de Servidores'),
          const SizedBox(height: 8),
          ...sortedServers.map(_buildServerTile),
          const SizedBox(height: 16),
          _buildSectionTitle('Acciones Autónomas Recientes'),
          const SizedBox(height: 8),
          if (aiState.recentDecisions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'La IA registrará aquí cada diagnóstico, carrera paralela y optimización en vivo.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            )
          else
            ...aiState.recentDecisions.take(12).map(_buildDecisionTile),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    AiControllerState aiState,
    StreamPulseAiController controller,
    BuildContext context,
  ) {
    final successPct = (aiState.averageSuccessRate * 100).toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF101C26), Color(0xFF111820)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF00FFA3).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded, color: Color(0xFF00FFA3), size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aiState.activeModeLabel,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      'Fiabilidad Media: $successPct% • ${aiState.totalSamples} muestras de aprendizaje',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: aiState.isHealing ? null : controller.runFullDiagnosticsAndHeal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00FFA3),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: aiState.isHealing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: Text(
                    aiState.isHealing ? 'Reparando...' : 'Optimizar & Sanar',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: aiState.totalSamples == 0
                      ? null
                      : () async {
                          await controller.retrainFromSamples();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Modelo ML re-entrenado con tus datos reales')),
                            );
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: const Icon(Icons.model_training_rounded, size: 18),
                  label: const Text('Entrenar Epoch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightsCard(AiModelWeights w) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF14171D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pesos del Modelo Neuronal Lineal (SGD Epoch ${w.trainedEpochs})',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _weightChip('Velocidad TTFB', w.wLatency),
              _weightChip('Fiabilidad', w.wSuccessRate),
              _weightChip('Castellano ES', w.wCastellano),
              _weightChip('Cero Pantalla Negra', w.wNoBlackScreen),
              _weightChip('Estabilidad 60fps', w.wFpsStability),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weightChip(String label, double val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1F242D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: ${val.toStringAsFixed(2)}',
        style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildServerTile(AiServerTelemetry t) {
    final pct = (t.successRate * 100).toStringAsFixed(0);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF14171D),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: t.isCircuitOpen ? Colors.redAccent.withValues(alpha: 0.4) : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Icon(
            t.isCircuitOpen ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: t.isCircuitOpen ? Colors.redAccent : const Color(0xFF00FFA3),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.serverKey,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  '${t.emaLatencyMs.round()}ms • Castellano: ${t.castellanoVerifiedCount} • Negro: ${t.blackScreenCount}',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '$pct%',
            style: TextStyle(
              color: t.successRate >= 0.7 ? const Color(0xFF00FFA3) : Colors.amberAccent,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecisionTile(AiDecisionEvent e) {
    final t = '${e.timestamp.hour.toString().padLeft(2, '0')}:${e.timestamp.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF12151B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$t • ${e.action}',
                style: const TextStyle(color: Color(0xFF00FFA3), fontWeight: FontWeight.bold, fontSize: 11),
              ),
              const Spacer(),
              Text(e.target, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 3),
          Text(e.reason, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
    );
  }
}
