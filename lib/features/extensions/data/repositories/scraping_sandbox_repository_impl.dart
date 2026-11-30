import 'dart:async';
import 'dart:isolate';
import 'package:dio/dio.dart';
import '../../domain/entities/scraping_execution_request.dart';
import '../../domain/entities/scraping_execution_result.dart';
import '../../domain/entities/scraping_execution_status.dart';
import '../../domain/repositories/scraping_sandbox_partition.dart';
import '../engine/isolated_scraping_engine.dart';
import '../worker/isolate_scraping_worker.dart';

/// Implementación del repositorio de ejecución sandbox particionado
class ScrapingSandboxRepositoryImpl implements ScrapingSandboxPartition {
  final Dio _dio;
  final IsolatedScrapingEngine _engine;

  ScrapingSandboxRepositoryImpl({
    Dio? dio,
    this._engine = const IsolatedScrapingEngine(),
  }) : _dio = dio ?? Dio();

  @override
  Future<ScrapingExecutionResult> executeScraping(ScrapingExecutionRequest request) async {
    // 1. Barrera de seguridad Anti-SSRF antes de tocar red o Isolate
    if (!_engine.isSsrfSafe(request.targetUrl)) {
      return _buildSsrfPreBlockResult(request.targetUrl);
    }

    // 2. Obtención de HTML si no se proveyó en el payload de prueba
    if (request.customHtmlPayload == null) {
      final fetchResult = await _fetchRemoteHtml(request);
      if (fetchResult is ScrapingExecutionResult) {
        return fetchResult;
      }
      return _runInPartitionedIsolate(fetchResult as ScrapingExecutionRequest);
    }

    // 3. Ejecución en Isolate particionado con Watchdog Preemptivo
    return _runInPartitionedIsolate(request);
  }

  Future<dynamic> _fetchRemoteHtml(ScrapingExecutionRequest request) async {
    try {
      final response = await _dio.get<String>(
        request.targetUrl,
        options: Options(
          followRedirects: false, // Prevents SSRF redirection hopping
          maxRedirects: 0,
          receiveTimeout: request.timeout,
          headers: {'User-Agent': 'Mozilla/5.0 (StreamPulse Scraping Sandbox v1.0)'},
          validateStatus: (status) => status != null && status < 400,
        ),
      );

      final body = response.data ?? '';
      final bodyBytes = body.length * 2;
      if (bodyBytes > request.maxMemoryBytes) {
        return ScrapingExecutionResult(
          status: ScrapingExecutionStatus.memoryLimitExceeded,
          extractedRecords: const [],
          logs: [
            '[MEMORY] Remote body size ($bodyBytes bytes) exceeds maxMemoryBytes (${request.maxMemoryBytes} bytes).',
          ],
          executionTimeMs: 0,
          memoryEstimateBytes: bodyBytes,
          errorMessage: 'Response size exceeds maximum permitted partition memory.',
        );
      }
      return request.copyWith(customHtmlPayload: body);
    } catch (e) {
      return ScrapingExecutionResult(
        status: ScrapingExecutionStatus.executionError,
        logs: ['[NETWORK ERROR] Failed to fetch targetUrl: $e'],
        errorMessage: 'Network error fetching HTML: $e',
      );
    }
  }

  ScrapingExecutionResult _buildSsrfPreBlockResult(String targetUrl) {
    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.blockedSsrf,
      extractedRecords: const [],
      logs: [
        '[SECURITY] Anti-SSRF check failed before isolate spawn.',
        '[SECURITY] Target: $targetUrl',
      ],
      executionTimeMs: 0,
      memoryEstimateBytes: 256,
      errorMessage: 'SSRF Attack Blocked: Attempted access to private address space.',
    );
  }

  /// Despacha la tarea a un Isolate de Dart con temporizador watchdog de cancelación forzosa
  Future<ScrapingExecutionResult> _runInPartitionedIsolate(ScrapingExecutionRequest request) async {
    final completer = Completer<ScrapingExecutionResult>();
    final hostReceivePort = ReceivePort();
    Isolate? isolate;
    Timer? watchdogTimer;

    void cleanup() {
      watchdogTimer?.cancel();
      isolate?.kill(priority: Isolate.immediate);
      hostReceivePort.close();
    }

    try {
      isolate = await Isolate.spawn(isolateScrapingWorkerEntryPoint, hostReceivePort.sendPort);
      watchdogTimer = _startWatchdog(request, completer, cleanup);
      _setupHostPortListener(hostReceivePort, request, completer, cleanup);
    } catch (e) {
      cleanup();
      completer.complete(_buildSpawnErrorResult(e));
    }

    return completer.future;
  }

  Timer _startWatchdog(
    ScrapingExecutionRequest request,
    Completer<ScrapingExecutionResult> completer,
    void Function() cleanup,
  ) {
    return Timer(request.timeout, () {
      if (!completer.isCompleted) {
        cleanup();
        completer.complete(
          ScrapingExecutionResult(
            status: ScrapingExecutionStatus.timeoutKilled,
            extractedRecords: const [],
            logs: [
              '[WATCHDOG] Execution exceeded timeout limit of ${request.timeout.inMilliseconds}ms.',
              '[WATCHDOG] Preemptive isolate.kill(priority: Isolate.immediate) executed.',
              '[WATCHDOG] Total heap reclaimed.',
            ],
            executionTimeMs: request.timeout.inMilliseconds,
            memoryEstimateBytes: 1024,
            errorMessage: 'Script execution exceeded allocated timeout.',
          ),
        );
      }
    });
  }

  void _setupHostPortListener(
    ReceivePort hostReceivePort,
    ScrapingExecutionRequest request,
    Completer<ScrapingExecutionResult> completer,
    void Function() cleanup,
  ) {
    hostReceivePort.listen((message) {
      if (message is SendPort) {
        message.send(request.toJson());
      } else if (message is Map<String, dynamic> && !completer.isCompleted) {
        final result = ScrapingExecutionResult.fromJson(message);
        cleanup();
        completer.complete(result);
      }
    });
  }

  ScrapingExecutionResult _buildSpawnErrorResult(Object error) {
    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.executionError,
      logs: ['[SPAWN ERROR] Failed to spawn isolate: $error'],
      errorMessage: 'Isolate spawn failure: $error',
    );
  }
}
