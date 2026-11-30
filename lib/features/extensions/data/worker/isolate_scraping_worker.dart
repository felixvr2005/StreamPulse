import 'dart:isolate';
import '../../domain/entities/scraping_execution_request.dart';
import '../../domain/entities/scraping_execution_result.dart';
import '../../domain/entities/scraping_execution_status.dart';
import '../engine/isolated_scraping_engine.dart';

/// Punto de entrada del Isolate de scraping aislado
void isolateScrapingWorkerEntryPoint(SendPort hostSendPort) {
  final workerReceivePort = ReceivePort();
  hostSendPort.send(workerReceivePort.sendPort);

  workerReceivePort.listen((message) {
    if (message is Map<String, dynamic>) {
      try {
        final request = ScrapingExecutionRequest.fromJson(message);
        const engine = IsolatedScrapingEngine();
        final result = engine.execute(request);
        hostSendPort.send(result.toJson());
      } catch (e, stack) {
        final errorResult = ScrapingExecutionResult(
          status: ScrapingExecutionStatus.executionError,
          logs: ['[WORKER ERROR] $e', '[STACK] $stack'],
          errorMessage: 'Worker partition failure: $e',
        );
        hostSendPort.send(errorResult.toJson());
      } finally {
        workerReceivePort.close();
      }
    }
  });
}
