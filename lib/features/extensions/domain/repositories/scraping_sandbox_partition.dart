import '../entities/scraping_execution_request.dart';
import '../entities/scraping_execution_result.dart';

/// Interfaz de dominio para la ejecución aislada y particionada de scrapers
abstract class ScrapingSandboxPartition {
  /// Ejecuta una solicitud de scraping en una partición de Isolate aislada
  /// con límites de memoria y watchdog preemptivo.
  Future<ScrapingExecutionResult> executeScraping(ScrapingExecutionRequest request);
}
