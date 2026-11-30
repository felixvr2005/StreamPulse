import 'dart:convert';
import 'dart:io';
import '../../domain/entities/scraping_execution_request.dart';
import '../../domain/entities/scraping_execution_result.dart';
import '../../domain/entities/scraping_execution_status.dart';
import '../../domain/entities/scraping_rule_type.dart';
import '../../domain/entities/scraping_script_rule.dart';

/// Motor de scraping puro en Dart con protección Anti-SSRF y límites de memoria
class IsolatedScrapingEngine {
  const IsolatedScrapingEngine();

  /// Valida si una URL es segura contra ataques SSRF
  bool isSsrfSafe(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || (!uri.hasScheme) || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }

    final rawHost = uri.host.toLowerCase().replaceAll('[', '').replaceAll(']', '').trim();
    if (rawHost.isEmpty) return false;

    // Bloqueo de notaciones alternativas enteras o hexadecimales (e.g. 2130706433 o 0x7f000001)
    if (RegExp(r'^\d+$').hasMatch(rawHost) || rawHost.startsWith('0x')) {
      return false;
    }

    // Bloqueo de loopback directo, nombres locales y comodines
    if (rawHost == 'localhost' || rawHost == '0.0.0.0' || rawHost == '::' || rawHost == '::1') {
      return false;
    }

    // Bloqueo de IPv6 ULA (fc00::/7), link-local (fe80::/10) e IPv4-mapped (::ffff:)
    if (rawHost.startsWith('fe80:') ||
        rawHost.startsWith('fc') ||
        rawHost.startsWith('fd') ||
        rawHost.startsWith('::ffff:')) {
      return false;
    }

    // Validación mediante InternetAddress
    final parsedIp = InternetAddress.tryParse(rawHost);
    if (parsedIp != null) {
      if (parsedIp.isLoopback || parsedIp.isLinkLocal || parsedIp.isMulticast) {
        return false;
      }
      if (parsedIp.type == InternetAddressType.IPv4) {
        final raw = parsedIp.rawAddress;
        if (_isPrivateIpv4(raw[0], raw[1], raw[2], raw[3])) return false;
      }
      return true;
    }

    // Verificar IPv4 decimal separado por puntos
    final ipv4Parts = rawHost.split('.');
    if (ipv4Parts.length == 4) {
      final octets = ipv4Parts.map((p) => int.tryParse(p)).toList();
      if (octets.every((o) => o != null && o >= 0 && o <= 255)) {
        return !_isPrivateIpv4(octets[0]!, octets[1]!, octets[2]!, octets[3]!);
      }
    }

    return true;
  }

  /// Verifica rangos privados RFC 1918, loopbacks y link-local de IPv4
  bool _isPrivateIpv4(int o1, int o2, int o3, int o4) {
    if (o1 == 127) return true; // 127.0.0.0/8 Loopback
    if (o1 == 0) return true; // 0.0.0.0/8 "This" network
    if (o1 == 10) return true; // 10.0.0.0/8 RFC1918
    if (o1 == 172 && o2 >= 16 && o2 <= 31) return true; // 172.16.0.0/12 RFC1918
    if (o1 == 192 && o2 == 168) return true; // 192.168.0.0/16 RFC1918
    if (o1 == 169 && o2 == 254) return true; // 169.254.0.0/16 Link-local / AWS meta-data
    return false;
  }

  /// Ejecuta el proceso de scraping sobre la petición provista
  ScrapingExecutionResult execute(ScrapingExecutionRequest request) {
    final sw = Stopwatch()..start();

    // 1. Barrera Anti-SSRF
    if (!isSsrfSafe(request.targetUrl)) {
      return _buildSsrfBlockedResult(request.targetUrl, sw);
    }

    // 2. Control de Memoria Inicial del Payload
    final html = request.customHtmlPayload ?? '';
    final payloadBytes = html.length * 2;
    if (payloadBytes > request.maxMemoryBytes) {
      return _buildMemoryExceededResult(payloadBytes, request.maxMemoryBytes, sw);
    }

    final logs = <String>[
      '[INFO] Execution started in isolated sandbox partition.',
      '[INFO] Target: ${request.targetUrl}',
      '[INFO] Payload length: ${html.length} chars (~$payloadBytes bytes)',
    ];

    try {
      final record = _evaluateRules(request.rules, html, logs);
      final records = record.isNotEmpty ? [record] : <Map<String, dynamic>>[];
      final totalMemoryBytes = payloadBytes + (record.toString().length * 2) + 1024;

      if (totalMemoryBytes > request.maxMemoryBytes) {
        return _buildOutputMemoryExceededResult(totalMemoryBytes, logs, sw);
      }

      sw.stop();
      logs.add('[SUCCESS] Scraping completed in ${sw.elapsedMilliseconds}ms. Extracted ${records.length} record(s).');
      final preview = html.length > 300 ? '${html.substring(0, 300)}...' : html;

      return ScrapingExecutionResult(
        status: ScrapingExecutionStatus.completed,
        extractedRecords: records,
        logs: logs,
        executionTimeMs: sw.elapsedMilliseconds,
        memoryEstimateBytes: totalMemoryBytes,
        rawOutputPreview: preview,
      );
    } catch (e, stack) {
      sw.stop();
      logs.add('[ERROR] Extraction error: $e');
      return ScrapingExecutionResult(
        status: ScrapingExecutionStatus.executionError,
        extractedRecords: const [],
        logs: logs,
        executionTimeMs: sw.elapsedMilliseconds,
        memoryEstimateBytes: payloadBytes,
        errorMessage: 'Execution error: $e\n$stack',
      );
    }
  }

  Map<String, dynamic> _evaluateRules(
    List<ScrapingScriptRule> rules,
    String html,
    List<String> logs,
  ) {
    final record = <String, dynamic>{};
    for (final rule in rules) {
      final extracted = _applyRule(rule, html, logs);
      if (extracted != null) {
        record[rule.name] = extracted;
      } else if (rule.defaultValue != null) {
        record[rule.name] = rule.defaultValue;
        logs.add('[RULE] Applied default value for "${rule.name}"');
      }
    }
    return record;
  }

  ScrapingExecutionResult _buildSsrfBlockedResult(String targetUrl, Stopwatch sw) {
    sw.stop();
    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.blockedSsrf,
      extractedRecords: const [],
      logs: [
        '[SECURITY] Anti-SSRF Check failed: Target URL resolves to a restricted/private network.',
        '[SECURITY] Blocked host: $targetUrl',
      ],
      executionTimeMs: sw.elapsedMilliseconds,
      memoryEstimateBytes: 512,
      errorMessage: 'SSRF Attack Blocked: Target URL resolves to a private or restricted network.',
    );
  }

  ScrapingExecutionResult _buildMemoryExceededResult(int bytes, int maxBytes, Stopwatch sw) {
    sw.stop();
    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.memoryLimitExceeded,
      extractedRecords: const [],
      logs: [
        '[MEMORY] HTML payload size ($bytes bytes) exceeds maxMemoryBytes ($maxBytes bytes).',
      ],
      executionTimeMs: sw.elapsedMilliseconds,
      memoryEstimateBytes: bytes,
      errorMessage: 'Memory limit exceeded: Input payload is too large for sandbox partition.',
    );
  }

  ScrapingExecutionResult _buildOutputMemoryExceededResult(int totalBytes, List<String> logs, Stopwatch sw) {
    sw.stop();
    return ScrapingExecutionResult(
      status: ScrapingExecutionStatus.memoryLimitExceeded,
      logs: logs..add('[MEMORY] Total memory estimate ($totalBytes bytes) exceeded threshold.'),
      executionTimeMs: sw.elapsedMilliseconds,
      memoryEstimateBytes: totalBytes,
      errorMessage: 'Memory limit exceeded: Extraction output exceeded threshold.',
    );
  }

  /// Aplica una regla declarativa según su tipo
  dynamic _applyRule(ScrapingScriptRule rule, String html, List<String> logs) {
    switch (rule.type) {
      case ScrapingRuleType.jsonLd:
        return _extractJsonLd(rule, html, logs);
      case ScrapingRuleType.regex:
        return _extractRegex(rule, html, logs);
      case ScrapingRuleType.htmlCss:
      case ScrapingRuleType.selector:
      case ScrapingRuleType.attribute:
        return _extractHtmlElement(rule, html, logs);
    }
  }

  /// Extrae datos de bloques JSON-LD Schema
  dynamic _extractJsonLd(ScrapingScriptRule rule, String html, List<String> logs) {
    final pattern = RegExp(
      r'<script[^>]*type=["\x27]application/ld\+json["\x27][^>]*>(.*?)</script>',
      caseSensitive: false,
      dotAll: true,
    );

    final matches = pattern.allMatches(html);
    for (final match in matches) {
      final jsonRaw = match.group(1)?.trim();
      if (jsonRaw == null || jsonRaw.isEmpty) continue;

      try {
        final decoded = jsonDecode(jsonRaw);
        final keyToFind = rule.attribute ?? rule.name;
        final value = _findInDecodedJson(decoded, keyToFind, rule.selector);
        if (value != null) {
          logs.add('[JSON-LD] Extracted "${rule.name}" -> $value');
          return value;
        }
      } catch (e) {
        logs.add('[JSON-LD] JSON parse warning: $e');
      }
    }
    return null;
  }

  /// Busca recursivamente una clave en JSON-LD (soportando @graph y objetos anidados)
  dynamic _findInDecodedJson(dynamic obj, String key, String? typeFilter) {
    if (obj is Map<String, dynamic>) {
      if (typeFilter != null && obj['@type'] != null) {
        final typeVal = obj['@type'].toString();
        if (!typeVal.toLowerCase().contains(typeFilter.toLowerCase())) {
          return null;
        }
      }
      if (obj.containsKey(key)) return obj[key];
      for (final val in obj.values) {
        final found = _findInDecodedJson(val, key, typeFilter);
        if (found != null) return found;
      }
    } else if (obj is List) {
      for (final item in obj) {
        final found = _findInDecodedJson(item, key, typeFilter);
        if (found != null) return found;
      }
    }
    return null;
  }

  /// Extrae datos mediante Expresiones Regulares con soporte de flags
  String? _extractRegex(ScrapingScriptRule rule, String html, List<String> logs) {
    if (rule.regexPattern == null || rule.regexPattern!.isEmpty) return null;

    final caseInsensitive = rule.flags.contains('caseInsensitive') || rule.flags.contains('i');
    final multiline = rule.flags.contains('multiline') || rule.flags.contains('m');
    final dotAll = rule.flags.contains('dotAll') || rule.flags.contains('s');

    final regExp = RegExp(
      rule.regexPattern!,
      caseSensitive: !caseInsensitive,
      multiLine: multiline,
      dotAll: dotAll,
    );

    final match = regExp.firstMatch(html);
    if (match != null) {
      final value = match.groupCount >= 1 ? match.group(1) : match.group(0);
      if (value != null) {
        logs.add('[REGEX] Extracted "${rule.name}" via pattern ${rule.regexPattern}');
        return value;
      }
    }
    return null;
  }

  /// Extrae atributos o texto de elementos HTML basados en etiquetas y clases
  String? _extractHtmlElement(ScrapingScriptRule rule, String html, List<String> logs) {
    final selector = rule.selector?.trim();
    if (selector == null || selector.isEmpty) return null;

    final elementHtml = _findElementHtml(selector, html);
    if (elementHtml == null) return null;

    // Si se especifica un atributo (como poster, src, content, href)
    if (rule.attribute != null && rule.attribute != 'text') {
      final attrRegex = RegExp(
        '\\b${rule.attribute}\\s*=\\s*["\']([^"\']+)["\']',
        caseSensitive: false,
      );
      final attrMatch = attrRegex.firstMatch(elementHtml);
      if (attrMatch != null) {
        final val = attrMatch.group(1);
        logs.add('[HTML] Extracted attribute "${rule.attribute}" for "${rule.name}" -> $val');
        return val;
      }
    }

    // De lo contrario, extraer el texto interior
    final text = _extractTextContent(elementHtml);
    logs.add('[HTML] Extracted text content for "${rule.name}" -> $text');
    return text;
  }

  /// Localiza el bloque HTML del elemento que coincide con el selector
  String? _findElementHtml(String selector, String html) {
    // Caso 1: meta con property o name (e.g. meta[property="og:title"])
    final attrSelectorMatch = RegExp(r'(\w+)\[([\w:-]+)=["\x27]([^"\x27]+)["\x27]\]').firstMatch(selector);
    if (attrSelectorMatch != null) {
      final tag = attrSelectorMatch.group(1)!;
      final attr = attrSelectorMatch.group(2)!;
      final val = attrSelectorMatch.group(3)!;
      final metaRegex = RegExp(
        '<$tag[^>]*\\b$attr=["\x27]${RegExp.escape(val)}["\x27][^>]*>',
        caseSensitive: false,
      );
      return metaRegex.firstMatch(html)?.group(0);
    }

    // Caso 2: Tag con id o class (e.g. video#main-video, h1.stream-title, .channel-name)
    String tag = r'[\w-]+';
    String? id;
    String? className;

    if (selector.contains('#')) {
      final parts = selector.split('#');
      if (parts[0].isNotEmpty) tag = parts[0];
      id = parts[1];
    } else if (selector.contains('.')) {
      final parts = selector.split('.');
      if (parts[0].isNotEmpty) tag = parts[0];
      className = parts[1];
    } else {
      tag = selector;
    }

    String patternStr;
    if (id != null) {
      patternStr = '<$tag[^>]*\\bid=["\x27]${RegExp.escape(id)}["\x27][^>]*>(?:.*?</$tag>)?';
    } else if (className != null) {
      patternStr = '<$tag[^>]*\\bclass=["\x27][^"\x27]*${RegExp.escape(className)}[^"\x27]*["\x27][^>]*>(?:.*?</$tag>)?';
    } else {
      patternStr = '<$tag(?:\\s+[^>]*)?>.*?</$tag>|<$tag(?:\\s+[^>]*)?/?>';
    }

    final match = RegExp(patternStr, caseSensitive: false, dotAll: true).firstMatch(html);
    return match?.group(0);
  }

  /// Limpia etiquetas HTML para obtener texto plano
  String _extractTextContent(String elementHtml) {
    // Quita la etiqueta de apertura y cierre
    final insideTags = elementHtml.replaceFirst(RegExp(r'^<[^>]+>'), '').replaceFirst(RegExp(r'</[^>]+>$'), '');
    // Quita cualquier etiqueta interna
    return insideTags.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
