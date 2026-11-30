/// Estados de ejecución del sandbox de scraping particionado
enum ScrapingExecutionStatus {
  idle,
  running,
  completed,
  timeoutKilled,
  memoryLimitExceeded,
  blockedSsrf,
  executionError;

  bool get isSuccess => this == ScrapingExecutionStatus.completed;

  bool get isKilled =>
      this == ScrapingExecutionStatus.timeoutKilled ||
      this == ScrapingExecutionStatus.memoryLimitExceeded;

  bool get isError =>
      this == ScrapingExecutionStatus.blockedSsrf ||
      this == ScrapingExecutionStatus.executionError;

  String get label {
    switch (this) {
      case ScrapingExecutionStatus.idle:
        return 'En espera';
      case ScrapingExecutionStatus.running:
        return 'Ejecutando';
      case ScrapingExecutionStatus.completed:
        return 'Completado con éxito';
      case ScrapingExecutionStatus.timeoutKilled:
        return 'Terminado por Timeout';
      case ScrapingExecutionStatus.memoryLimitExceeded:
        return 'Límite de Memoria Excedido';
      case ScrapingExecutionStatus.blockedSsrf:
        return 'Bloqueado por Anti-SSRF';
      case ScrapingExecutionStatus.executionError:
        return 'Error de Ejecución';
    }
  }
}
