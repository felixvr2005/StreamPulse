import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/localization/subtitle_encoding_detector.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_encoding.dart';
import 'package:iptv_stream_app/features/player/domain/entities/subtitle_style_config.dart';

void main() {
  group('SubtitleEncodingDetector Tests', () {
    test('detects UTF-8 with BOM and without BOM correctly', () {
      final utf8BomBytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('Subtítulo')]);
      expect(SubtitleEncodingDetector.detectEncoding(utf8BomBytes), equals(SubtitleEncoding.utf8));

      final plainUtf8Bytes = Uint8List.fromList(utf8.encode('Canción de cuna'));
      expect(SubtitleEncodingDetector.detectEncoding(plainUtf8Bytes), equals(SubtitleEncoding.utf8));
    });

    test('detects Latin-1 encoding for non-UTF8 Spanish byte sequences', () {
      // Byte 0xF1 is 'ñ' in ISO-8859-1 (Latin-1), invalid standalone in UTF-8
      final latin1Bytes = Uint8List.fromList([
        0x65, 0x73, 0x70, 0x61, 0xF1, 0x6F, 0x6C // "español" in latin1
      ]);
      expect(SubtitleEncodingDetector.detectEncoding(latin1Bytes), equals(SubtitleEncoding.latin1));
    });

    test('detects CP-1252 encoding when Windows-1252 specific bytes are present', () {
      // 0x93 and 0x94 are smart quotes in Windows-1252
      final cp1252Bytes = Uint8List.fromList([
        0x93, 0x48, 0x6F, 0x6C, 0x61, 0x94 // “Hola”
      ]);
      expect(SubtitleEncodingDetector.detectEncoding(cp1252Bytes), equals(SubtitleEncoding.cp1252));
    });

    test('decodeText decodes UTF-8 and Latin-1 byte streams cleanly', () {
      final utf8Bytes = utf8.encode('¡Acción y emoción!');
      expect(SubtitleEncodingDetector.decodeText(utf8Bytes), equals('¡Acción y emoción!'));

      final latin1Bytes = [0xA1, 0x41, 0x63, 0x63, 0x69, 0xF3, 0x6E, 0x21]; // "¡Acción!"
      expect(SubtitleEncodingDetector.decodeText(latin1Bytes), equals('¡Acción!'));
    });

    test('fixMojibake corrects corrupted Latin-1/UTF-8 strings', () {
      // "Ã±" -> "ñ", "Ã¡" -> "á"
      expect(SubtitleEncodingDetector.fixMojibake('niÃ±o'), equals('niño'));
      expect(SubtitleEncodingDetector.fixMojibake('estÃ¡'), equals('está'));
      expect(SubtitleEncodingDetector.fixMojibake('canciÃ³n'), equals('canción'));
      expect(SubtitleEncodingDetector.fixMojibake('cafÃ©'), equals('café'));
      expect(SubtitleEncodingDetector.fixMojibake('difÃ­cil'), equals('difícil'));
      expect(SubtitleEncodingDetector.fixMojibake('Ãšltimo'), equals('Último'));
      expect(
        SubtitleEncodingDetector.fixMojibake('Â¿DÃ³nde estÃ¡ el niÃ±o?'),
        equals('¿Dónde está el niño?'),
      );
    });

    test('fixMojibake leaves already clean UTF-8 text untouched', () {
      const clean = '¿Dónde está el niño con el balón? ¡Golazo!';
      expect(SubtitleEncodingDetector.fixMojibake(clean), equals(clean));
    });
  });

  group('SubtitleStyleConfig.oled() Tests', () {
    test('creates OLED configuration with true black and high-contrast styling', () {
      final config = SubtitleStyleConfig.oled();

      expect(config.textColor, equals(const Color(0xFFFFEB3B)));
      expect(config.backgroundColor, equals(const Color(0xFF000000)));
      expect(config.borderColor, equals(Colors.black));
      expect(config.hasBackgroundBox, isTrue);
      expect(config.isBackgroundOpaque, isTrue);
      expect(config.overrideAssStyles, isTrue);

      final mpvProps = config.toMpvProperties();
      expect(mpvProps['sub-color'], equals('#FFEB3B'));
      expect(mpvProps['sub-border-color'], equals('#000000'));
      expect(mpvProps['sub-back-color'], equals('#FF000000'));
      expect(mpvProps['sub-ass-override'], equals('force'));
    });

    test('allows customizing font size and color while retaining OLED deep black box', () {
      final config = SubtitleStyleConfig.oled(
        fontSize: 48.0,
        textColor: Colors.white,
      );

      expect(config.fontSize, equals(48.0));
      expect(config.textColor, equals(Colors.white));
      expect(config.hasBackgroundBox, isTrue);
      expect(config.toMpvProperties()['sub-back-color'], equals('#FF000000'));
    });
  });
}
