import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/ai_telemetry_models.dart';

/// Persisted snapshot of the local ML brain state.
@immutable
class AiBrainSnapshot {
  final AiModelWeights weights;
  final Map<String, AiServerTelemetry> serverTelemetry;
  final List<AiTrainingSample> samples;

  const AiBrainSnapshot({
    this.weights = const AiModelWeights(),
    this.serverTelemetry = const {},
    this.samples = const [],
  });
}

/// Handles atomic JSON persistence of the local AI weights, Bayesian server priors,
/// and training dataset so the app continuously improves from real device sessions.
class AiBrainStorage {
  static const String _fileName = 'streampulse_ai_brain_v1.json';
  static const int maxStoredSamples = 2000;

  final String? customFilePath;

  const AiBrainStorage({this.customFilePath});

  Future<File?> _resolveFile() async {
    if (kIsWeb) return null;
    if (customFilePath != null && customFilePath!.isNotEmpty) {
      return File(customFilePath!);
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/$_fileName');
    } catch (_) {
      return null;
    }
  }

  Future<AiBrainSnapshot> load() async {
    try {
      final file = await _resolveFile();
      if (file == null || !await file.exists()) {
        return const AiBrainSnapshot();
      }
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return const AiBrainSnapshot();

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final weights = map['weights'] is Map<String, dynamic>
          ? AiModelWeights.fromJson(map['weights'] as Map<String, dynamic>)
          : const AiModelWeights();

      final rawTelemetry = map['serverTelemetry'] as Map<String, dynamic>? ?? {};
      final telemetry = <String, AiServerTelemetry>{};
      for (final entry in rawTelemetry.entries) {
        if (entry.value is Map<String, dynamic>) {
          telemetry[entry.key] = AiServerTelemetry.fromJson(entry.value as Map<String, dynamic>);
        }
      }

      final rawSamples = map['samples'] as List<dynamic>? ?? [];
      final samples = rawSamples
          .whereType<Map<String, dynamic>>()
          .map(AiTrainingSample.fromJson)
          .toList();

      return AiBrainSnapshot(
        weights: weights,
        serverTelemetry: Map.unmodifiable(telemetry),
        samples: List.unmodifiable(samples),
      );
    } catch (_) {
      return const AiBrainSnapshot();
    }
  }

  Future<void> save(AiBrainSnapshot snapshot) async {
    try {
      final file = await _resolveFile();
      if (file == null) return;

      final trimmedSamples = snapshot.samples.length > maxStoredSamples
          ? snapshot.samples.sublist(snapshot.samples.length - maxStoredSamples)
          : snapshot.samples;

      final payload = {
        'version': 1,
        'updatedAt': DateTime.now().toIso8601String(),
        'weights': snapshot.weights.toJson(),
        'serverTelemetry': snapshot.serverTelemetry.map((k, v) => MapEntry(k, v.toJson())),
        'samples': trimmedSamples.map((s) => s.toJson()).toList(),
      };

      final tmpFile = File('${file.path}.tmp');
      await tmpFile.writeAsString(jsonEncode(payload));
      await tmpFile.rename(file.path);
    } catch (_) {}
  }

  String exportDatasetJson(AiBrainSnapshot snapshot) {
    final payload = {
      'schema': 'streampulse.ml.dataset.v1',
      'exportedAt': DateTime.now().toIso8601String(),
      'weights': snapshot.weights.toJson(),
      'serverTelemetry': snapshot.serverTelemetry.map((k, v) => MapEntry(k, v.toJson())),
      'sampleCount': snapshot.samples.length,
      'samples': snapshot.samples.map((s) => s.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
