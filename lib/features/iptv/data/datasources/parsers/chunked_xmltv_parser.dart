import '../../../domain/entities/epg_programme_entity.dart';
import 'gzip_archive_helper.dart';

class ChunkedXmltvParser {
  static final RegExp _programmeBlockRegex = RegExp(
    r'<programme\s+([^>]+)>(.*?)</programme>',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _channelAttrRegex =
      RegExp(r'''channel=["']([^"']+)["']''', caseSensitive: false);
  static final RegExp _startAttrRegex =
      RegExp(r'''start=["']([^"']+)["']''', caseSensitive: false);
  static final RegExp _stopAttrRegex =
      RegExp(r'''stop=["']([^"']+)["']''', caseSensitive: false);
  static final RegExp _titleRegex = RegExp(
    r'<title[^>]*>(.*?)</title>',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _descRegex = RegExp(
    r'<desc[^>]*>(.*?)</desc>',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _categoryRegex = RegExp(
    r'<category[^>]*>(.*?)</category>',
    dotAll: true,
    caseSensitive: false,
  );
  static final RegExp _iconRegex = RegExp(
    r'''<icon\s+[^>]*src=["']([^"']+)["']''',
    caseSensitive: false,
  );

  /// Parsea XMLTV en texto emitiendo lotes en [onChunk] (500 ítems por defecto)
  static List<EpgProgrammeEntity> parse(
    String xmlContent, {
    int chunkSize = 500,
    void Function(List<EpgProgrammeEntity> chunk)? onChunk,
  }) {
    if (xmlContent.isEmpty) return [];

    final programmes = <EpgProgrammeEntity>[];
    var currentBatch = <EpgProgrammeEntity>[];

    final matches = _programmeBlockRegex.allMatches(xmlContent);
    for (final match in matches) {
      final attrs = match.group(1) ?? '';
      final body = match.group(2) ?? '';

      final programme = _parseSingleProgramme(attrs, body);
      if (programme == null) continue;

      programmes.add(programme);
      currentBatch.add(programme);

      if (currentBatch.length >= chunkSize) {
        onChunk?.call(List.unmodifiable(currentBatch));
        currentBatch = [];
      }
    }

    if (currentBatch.isNotEmpty) {
      onChunk?.call(List.unmodifiable(currentBatch));
    }

    return programmes;
  }

  /// Descomprime bytes si aplica (GZIP) y parsea el XMLTV
  static List<EpgProgrammeEntity> parseBytes(
    List<int> bytes, {
    int chunkSize = 500,
    void Function(List<EpgProgrammeEntity> chunk)? onChunk,
  }) {
    final xmlContent = GzipArchiveHelper.decodeToString(bytes);
    return parse(xmlContent, chunkSize: chunkSize, onChunk: onChunk);
  }

  static EpgProgrammeEntity? _parseSingleProgramme(
    String attrs,
    String body,
  ) {
    final channelId = _channelAttrRegex.firstMatch(attrs)?.group(1)?.trim();
    final startRaw = _startAttrRegex.firstMatch(attrs)?.group(1)?.trim();
    final stopRaw = _stopAttrRegex.firstMatch(attrs)?.group(1)?.trim();

    if (channelId == null ||
        channelId.isEmpty ||
        startRaw == null ||
        stopRaw == null) {
      return null;
    }

    final start = parseXmltvDate(startRaw);
    final stop = parseXmltvDate(stopRaw);
    if (start == null || stop == null) return null;

    final title = _titleRegex.firstMatch(body)?.group(1)?.trim() ?? 'Sin título';
    final desc = _descRegex.firstMatch(body)?.group(1)?.trim();
    final category = _categoryRegex.firstMatch(body)?.group(1)?.trim();
    final iconUrl = _iconRegex.firstMatch(body)?.group(1)?.trim();

    return EpgProgrammeEntity(
      channelId: channelId,
      title: _cleanXmlEntities(title),
      description: desc != null ? _cleanXmlEntities(desc) : null,
      start: start,
      stop: stop,
      category: category != null ? _cleanXmlEntities(category) : null,
      iconUrl: iconUrl,
    );
  }

  static String _cleanXmlEntities(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'");
  }

  /// Parsea fechas XMLTV ("YYYYMMDDhhmmss +0100" o "YYYYMMDDhhmmss")
  static DateTime? parseXmltvDate(String raw) {
    try {
      final cleaned = raw.trim();
      if (cleaned.length < 14) return null;

      final year = int.parse(cleaned.substring(0, 4));
      final month = int.parse(cleaned.substring(4, 6));
      final day = int.parse(cleaned.substring(6, 8));
      final hour = int.parse(cleaned.substring(8, 10));
      final minute = int.parse(cleaned.substring(10, 12));
      final second = int.parse(cleaned.substring(12, 14));

      if (cleaned.length >= 19) {
        final sign = cleaned[15] == '-' ? -1 : 1;
        final offsetHours = int.parse(cleaned.substring(16, 18));
        final offsetMinutes = int.parse(cleaned.substring(18, 20));
        final totalOffsetMinutes = sign * (offsetHours * 60 + offsetMinutes);

        return DateTime.utc(year, month, day, hour, minute, second)
            .subtract(Duration(minutes: totalOffsetMinutes))
            .toLocal();
      }

      return DateTime(year, month, day, hour, minute, second);
    } catch (_) {
      return null;
    }
  }
}
