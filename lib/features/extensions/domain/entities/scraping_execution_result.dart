import 'package:flutter/foundation.dart';
import 'scraping_execution_status.dart';

/// Resultado consolidado de la ejecución en sandbox de scraping
@immutable
class ScrapingExecutionResult {
  final ScrapingExecutionStatus status;
  final List<Map<String, dynamic>> extractedRecords;
  final List<String> logs;
  final int executionTimeMs;
  final int memoryEstimateBytes;
  final String? rawOutputPreview;
  final String? errorMessage;

  const ScrapingExecutionResult({
    required this.status,
    this.extractedRecords = const [],
    this.logs = const [],
    this.executionTimeMs = 0,
    this.memoryEstimateBytes = 0,
    this.rawOutputPreview,
    this.errorMessage,
  });

  factory ScrapingExecutionResult.idle() {
    return const ScrapingExecutionResult(
      status: ScrapingExecutionStatus.idle,
      extractedRecords: [],
      logs: [],
      executionTimeMs: 0,
      memoryEstimateBytes: 0,
    );
  }

  ScrapingExecutionResult copyWith({
    ScrapingExecutionStatus? status,
    List<Map<String, dynamic>>? extractedRecords,
    List<String>? logs,
    int? executionTimeMs,
    int? memoryEstimateBytes,
    String? rawOutputPreview,
    String? errorMessage,
  }) {
    return ScrapingExecutionResult(
      status: status ?? this.status,
      extractedRecords: extractedRecords ?? this.extractedRecords,
      logs: logs ?? this.logs,
      executionTimeMs: executionTimeMs ?? this.executionTimeMs,
      memoryEstimateBytes: memoryEstimateBytes ?? this.memoryEstimateBytes,
      rawOutputPreview: rawOutputPreview ?? this.rawOutputPreview,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'extractedRecords': extractedRecords,
      'logs': logs,
      'executionTimeMs': executionTimeMs,
      'memoryEstimateBytes': memoryEstimateBytes,
      if (rawOutputPreview != null) 'rawOutputPreview': rawOutputPreview,
      if (errorMessage != null) 'errorMessage': errorMessage,
    };
  }

  factory ScrapingExecutionResult.fromJson(Map<String, dynamic> json) {
    final rawRecords = json['extractedRecords'] as List<dynamic>? ?? const [];
    final records = rawRecords
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final rawLogs = json['logs'] as List<dynamic>? ?? const [];
    final logs = rawLogs.map((e) => e.toString()).toList();

    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.values.byName(json['status'] as String),
      extractedRecords: records,
      logs: logs,
      executionTimeMs: json['executionTimeMs'] as int? ?? 0,
      memoryEstimateBytes: json['memoryEstimateBytes'] as int? ?? 0,
      rawOutputPreview: json['rawOutputPreview'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ScrapingExecutionResult) return false;
    if (other.status != status ||
        other.executionTimeMs != executionTimeMs ||
        other.memoryEstimateBytes != memoryEstimateBytes ||
        other.rawOutputPreview != rawOutputPreview ||
        other.errorMessage != errorMessage ||
        !listEquals(other.logs, logs)) {
      return false;
    }
    if (other.extractedRecords.length != extractedRecords.length) return false;
    for (int i = 0; i < extractedRecords.length; i++) {
      if (!mapEquals(other.extractedRecords[i], extractedRecords[i])) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        status,
        Object.hashAll(logs),
        executionTimeMs,
        memoryEstimateBytes,
        rawOutputPreview,
        errorMessage,
      );

  @override
  String toString() =>
      'ScrapingExecutionResult(status: ${status.name}, records: ${extractedRecords.length}, time: ${executionTimeMs}ms)';
}
