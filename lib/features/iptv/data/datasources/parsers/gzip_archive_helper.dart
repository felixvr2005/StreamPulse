import 'dart:convert';
import 'package:archive/archive.dart';

abstract class GzipArchiveHelper {
  /// Magic bytes de cabecera GZIP estándar RFC 1952 (0x1F, 0x8B)
  static const int gzipByte1 = 0x1F;
  static const int gzipByte2 = 0x8B;

  /// Detecta si el array de bytes corresponde a un flujo comprimido con GZIP
  static bool isGzip(List<int> bytes) {
    if (bytes.length < 2) return false;
    return bytes[0] == gzipByte1 && bytes[1] == gzipByte2;
  }

  /// Descomprime los bytes usando GZipDecoder si están comprimidos; de lo contrario devuelve los originales
  static List<int> decompressBytes(List<int> bytes) {
    if (!isGzip(bytes)) {
      return bytes;
    }
    try {
      return const GZipDecoder().decodeBytes(bytes);
    } catch (_) {
      return bytes;
    }
  }

  /// Descomprime (si aplica) y decodifica a String UTF-8 tolerando caracteres mal formados
  static String decodeToString(List<int> bytes) {
    final decompressed = decompressBytes(bytes);
    try {
      return utf8.decode(decompressed, allowMalformed: true);
    } catch (_) {
      return latin1.decode(decompressed);
    }
  }
}
