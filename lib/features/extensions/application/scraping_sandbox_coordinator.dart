import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/scraping_execution_request.dart';
import '../domain/entities/scraping_execution_result.dart';
import '../domain/entities/scraping_execution_status.dart';
import '../domain/entities/scraping_rule_type.dart';
import '../domain/entities/scraping_script_rule.dart';
import '../presentation/providers/scraping_sandbox_providers.dart';

/// Preset preconfigurado para pruebas rápidas de desarrollador
@immutable
class ScrapingPreset {
  final String name;
  final String description;
  final ScrapingExecutionRequest request;

  const ScrapingPreset({
    required this.name,
    required this.description,
    required this.request,
  });
}

/// Estado global del playground interactivo de scraping
@immutable
class ScrapingPlaygroundState {
  final ScrapingExecutionRequest currentRequest;
  final ScrapingExecutionResult? currentResult;
  final bool isExecuting;
  final List<ScrapingPreset> presets;
  final List<ScrapingExecutionResult> history;

  const ScrapingPlaygroundState({
    required this.currentRequest,
    this.currentResult,
    this.isExecuting = false,
    this.presets = const [],
    this.history = const [],
  });

  ScrapingPlaygroundState copyWith({
    ScrapingExecutionRequest? currentRequest,
    ScrapingExecutionResult? currentResult,
    bool clearResult = false,
    bool? isExecuting,
    List<ScrapingPreset>? presets,
    List<ScrapingExecutionResult>? history,
  }) {
    return ScrapingPlaygroundState(
      currentRequest: currentRequest ?? this.currentRequest,
      currentResult: clearResult ? null : (currentResult ?? this.currentResult),
      isExecuting: isExecuting ?? this.isExecuting,
      presets: presets ?? this.presets,
      history: history ?? this.history,
    );
  }
}

/// Coordinador de aplicación para orquestar la ejecución del sandbox de scraping
class ScrapingSandboxCoordinator extends Notifier<ScrapingPlaygroundState> {
  @override
  ScrapingPlaygroundState build() {
    return ScrapingPlaygroundState(
      currentRequest: _defaultInitialRequest(),
      presets: _buildDefaultPresets(),
    );
  }

  static ScrapingExecutionRequest _defaultInitialRequest() {
    return ScrapingExecutionRequest(
      targetUrl: 'https://stream-demo.tv/live',
      customHtmlPayload: '''
<div class="channel-card">
  <h1 class="channel-title">BeIN Sports HD</h1>
  <video poster="https://img.stream.tv/poster1.jpg">
    <source src="https://stream.demo.tv/bein1/master.m3u8" type="application/x-mpegURL">
  </video>
</div>''',
      rules: const [
        ScrapingScriptRule(name: 'channelTitle', type: ScrapingRuleType.htmlCss, selector: 'h1.channel-title'),
        ScrapingScriptRule(name: 'streamUrl', type: ScrapingRuleType.attribute, selector: 'source', attribute: 'src'),
        ScrapingScriptRule(name: 'poster', type: ScrapingRuleType.attribute, selector: 'video', attribute: 'poster'),
      ],
    );
  }

  static List<ScrapingPreset> _buildDefaultPresets() {
    return [
      ScrapingPreset(
        name: 'Streaming Video',
        description: 'Extrae stream HLS m3u8, título y poster de etiquetas de video.',
        request: _defaultInitialRequest(),
      ),
      ScrapingPreset(
        name: 'JSON-LD Media',
        description: 'Extrae metadatos de películas y series desde bloques JSON-LD Schema.',
        request: ScrapingExecutionRequest(
          targetUrl: 'https://cinema-guide.tv/movie/99',
          customHtmlPayload: '''
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "Movie",
  "name": "Blade Runner 2049",
  "director": "Denis Villeneuve",
  "duration": "164 min"
}
</script>''',
          rules: const [
            ScrapingScriptRule(name: 'name', type: ScrapingRuleType.jsonLd, attribute: 'name'),
            ScrapingScriptRule(name: 'director', type: ScrapingRuleType.jsonLd, attribute: 'director'),
            ScrapingScriptRule(name: 'duration', type: ScrapingRuleType.jsonLd, attribute: 'duration'),
          ],
        ),
      ),
      ScrapingPreset(
        name: 'SSRF Security Probe',
        description: 'Prueba de ataque a subred loopback interna para verificar bloqueo Anti-SSRF.',
        request: ScrapingExecutionRequest(
          targetUrl: 'http://127.0.0.1:8080/internal/metrics',
          rules: const [
            ScrapingScriptRule(name: 'adminData', type: ScrapingRuleType.htmlCss, selector: 'body'),
          ],
        ),
      ),
      ScrapingPreset(
        name: 'Evil Backtrack Loop',
        description: 'Prueba de loop CPU intensivo para verificar watchdog preemptivo.',
        request: ScrapingExecutionRequest(
          targetUrl: 'https://example.com/slow',
          customHtmlPayload: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa!',
          timeout: const Duration(seconds: 1),
          rules: const [
            ScrapingScriptRule(name: 'catastrophicRegex', type: ScrapingRuleType.regex, regexPattern: r'^(a+)+$'),
          ],
        ),
      ),
    ];
  }

  void setTargetUrl(String url) {
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(targetUrl: url),
    );
  }

  void setCustomHtml(String? html) {
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(customHtmlPayload: html),
    );
  }

  void addRule(ScrapingScriptRule rule) {
    final updated = List<ScrapingScriptRule>.from(state.currentRequest.rules)..add(rule);
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(rules: updated),
    );
  }

  void removeRule(int index) {
    if (index < 0 || index >= state.currentRequest.rules.length) return;
    final updated = List<ScrapingScriptRule>.from(state.currentRequest.rules)..removeAt(index);
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(rules: updated),
    );
  }

  void updateRule(int index, ScrapingScriptRule rule) {
    if (index < 0 || index >= state.currentRequest.rules.length) return;
    final updated = List<ScrapingScriptRule>.from(state.currentRequest.rules)..[index] = rule;
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(rules: updated),
    );
  }

  void setTimeout(Duration timeout) {
    state = state.copyWith(
      currentRequest: state.currentRequest.copyWith(timeout: timeout),
    );
  }

  void loadPreset(ScrapingPreset preset) {
    state = state.copyWith(
      currentRequest: preset.request,
    );
  }

  void clearResults() {
    state = state.copyWith(clearResult: true);
  }

  Future<void> executeCurrentRequest() async {
    if (state.isExecuting) return;

    state = state.copyWith(isExecuting: true);

    try {
      final partition = ref.read(scrapingSandboxRepositoryProvider);
      final result = await partition.executeScraping(state.currentRequest);
      final history = [result, ...state.history];
      if (history.length > 20) history.removeLast();

      state = state.copyWith(
        isExecuting: false,
        currentResult: result,
        history: history,
      );
    } catch (e, stack) {
      final fallbackResult = ScrapingExecutionResult(
        status: ScrapingExecutionStatus.executionError,
        logs: ['[COORDINATOR ERROR] $e', '$stack'],
        errorMessage: 'Coordinator failure: $e',
      );
      state = state.copyWith(
        isExecuting: false,
        currentResult: fallbackResult,
      );
    }
  }
}
