import 'dart:convert';

import '../../features/player/domain/entities/subtitle_encoding.dart';

/// Detector automático de codificación de caracteres y corrector de artefactos Mojibake
/// para subtítulos de streaming (SRT, VTT, ASS) en entornos multi-idioma.
class SubtitleEncodingDetector {
  const SubtitleEncodingDetector._();

  static const List<int> _utf8Bom = [0xEF, 0xBB, 0xBF];

  /// Detecta si una secuencia de bytes corresponde a UTF-8, Latin-1 o Windows-1252.
  static SubtitleEncoding detectEncoding(List<int> bytes) {
    if (bytes.isEmpty) return SubtitleEncoding.utf8;

    if (_hasUtf8Bom(bytes)) {
      return SubtitleEncoding.utf8;
    }

    try {
      utf8.decode(bytes);
      return SubtitleEncoding.utf8;
    } on FormatException {
      // No es UTF-8 válido: distinguir entre Windows-1252 y Latin-1 (ISO-8859-1)
      if (_containsWindows1252SpecificBytes(bytes)) {
        return SubtitleEncoding.cp1252;
      }
      return SubtitleEncoding.latin1;
    }
  }

  /// Decodifica un flujo de bytes a texto limpio corrigiendo automáticamente codificación y mojibake.
  static String decodeText(List<int> bytes) {
    if (bytes.isEmpty) return '';

    final effectiveBytes = _hasUtf8Bom(bytes) ? bytes.sublist(3) : bytes;
    final encoding = detectEncoding(effectiveBytes);

    String rawText;
    if (encoding == SubtitleEncoding.utf8) {
      try {
        rawText = utf8.decode(effectiveBytes);
      } catch (_) {
        rawText = latin1.decode(effectiveBytes);
      }
    } else {
      rawText = latin1.decode(effectiveBytes);
    }

    return fixMojibake(rawText);
  }

  /// Corrige artefactos de doble codificación (Mojibake) producidos por decodificar UTF-8 como Latin-1.
  static String fixMojibake(String text) {
    if (text.isEmpty || !_hasMojibakeSignatures(text)) {
      return text;
    }

    // Intento algorítmico 1: recodificación reversible Latin-1 -> UTF-8
    try {
      final bytes = latin1.encode(text);
      final candidate = utf8.decode(bytes);
      if (!candidate.contains('\uFFFD')) {
        return candidate;
      }
    } catch (_) {}

    // Intento 2: reemplazo de diccionario para firmas de mojibake conocidas
    return _applyDictionaryReplacements(text);
  }

  static bool _hasUtf8Bom(List<int> bytes) {
    if (bytes.length < 3) return false;
    return bytes[0] == _utf8Bom[0] && bytes[1] == _utf8Bom[1] && bytes[2] == _utf8Bom[2];
  }

  static bool _containsWindows1252SpecificBytes(List<int> bytes) {
    // El rango 0x80..0x9F en CP-1252 son caracteres gráficos (comillas curvas, euro, etc.)
    // mientras que en ISO-8859-1 son controles C1 en desuso.
    return bytes.any((b) => b >= 0x80 && b <= 0x9F);
  }

  static bool _hasMojibakeSignatures(String text) {
    return text.contains('Ã') ||
        text.contains('Â') ||
        text.contains('â€') ||
        text.contains('ï»¿');
  }

  static String _applyDictionaryReplacements(String input) {
    return input
        .replaceAll('ï»¿', '')
        .replaceAll('Ã¡', 'á')
        .replaceAll('Ã©', 'é')
        .replaceAll('Ã­', 'í')
        .replaceAll('Ã³', 'ó')
        .replaceAll('Ãº', 'ú')
        .replaceAll('Ã±', 'ñ')
        .replaceAll('Ã‘', 'Ñ')
        .replaceAll('Ã', 'Á')
        .replaceAll('Ã‰', 'É')
        .replaceAll('Ã', 'Í')
        .replaceAll('Ã“', 'Ó')
        .replaceAll('Ãš', 'Ú')
        .replaceAll('Ã¼', 'ü')
        .replaceAll('Ãœ', 'Ü')
        .replaceAll('Â¿', '¿')
        .replaceAll('Â¡', '¡')
        .replaceAll('â€™', '’')
        .replaceAll('â€œ', '“')
        .replaceAll('â€', '”')
        .replaceAll('â€”', '—')
        .replaceAll('â€“', '–')
        .replaceAll('Â«', '«')
        .replaceAll('Â»', '»')
        .replaceAll('Â', '');
  }
}
