import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/app_theme_config.dart';
import 'package:iptv_stream_app/features/theme/domain/entities/neon_accent.dart';

void main() {
  group('AppThemeConfig OLED Pure Black (#000000) Specifications', () {
    test('Default constructor defaults oledPureBlack to true', () {
      // Arrange & Act
      const config = AppThemeConfig();

      // Assert
      expect(config.oledPureBlack, isTrue);
    });

    test('Constructor accepts explicit oledPureBlack parameter (true and false)', () {
      // Arrange & Act
      const configOledTrue = AppThemeConfig(oledPureBlack: true);
      const configOledFalse = AppThemeConfig(oledPureBlack: false);

      // Assert
      expect(configOledTrue.oledPureBlack, isTrue);
      expect(configOledFalse.oledPureBlack, isFalse);
    });

    test('copyWith updates oledPureBlack correctly', () {
      // Arrange
      const initial = AppThemeConfig(oledPureBlack: true);

      // Act
      final updatedToFalse = initial.copyWith(oledPureBlack: false);
      final updatedBackToTrue = updatedToFalse.copyWith(oledPureBlack: true);

      // Assert
      expect(updatedToFalse.oledPureBlack, isFalse);
      expect(updatedBackToTrue.oledPureBlack, isTrue);
    });

    test('copyWith preserves existing oledPureBlack value when omitted', () {
      // Arrange
      const configFalse = AppThemeConfig(
        neonAccent: NeonAccent.mint,
        oledPureBlack: false,
      );
      const configTrue = AppThemeConfig(
        neonAccent: NeonAccent.purple,
        oledPureBlack: true,
      );

      // Act
      final copiedFalse = configFalse.copyWith(contrastMultiplier: 1.2);
      final copiedTrue = configTrue.copyWith(reduceMotion: true);

      // Assert
      expect(copiedFalse.oledPureBlack, isFalse);
      expect(copiedFalse.contrastMultiplier, equals(1.2));
      expect(copiedTrue.oledPureBlack, isTrue);
      expect(copiedTrue.reduceMotion, isTrue);
    });

    test('toJson serializes oledPureBlack field', () {
      // Arrange
      const configTrue = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        oledPureBlack: true,
      );
      const configFalse = AppThemeConfig(
        neonAccent: NeonAccent.racingYellow,
        oledPureBlack: false,
      );

      // Act
      final jsonTrue = configTrue.toJson();
      final jsonFalse = configFalse.toJson();

      // Assert
      expect(jsonTrue['oledPureBlack'], isTrue);
      expect(jsonFalse['oledPureBlack'], isFalse);
    });

    test('fromJson deserializes oledPureBlack field correctly', () {
      // Arrange
      final jsonTrue = <String, dynamic>{
        'neonAccent': 'cyan',
        'contrastMultiplier': 1.0,
        'reduceMotion': false,
        'oledPureBlack': true,
      };
      final jsonFalse = <String, dynamic>{
        'neonAccent': 'cyan',
        'contrastMultiplier': 1.0,
        'reduceMotion': false,
        'oledPureBlack': false,
      };

      // Act
      final configTrue = AppThemeConfig.fromJson(jsonTrue);
      final configFalse = AppThemeConfig.fromJson(jsonFalse);

      // Assert
      expect(configTrue.oledPureBlack, isTrue);
      expect(configFalse.oledPureBlack, isFalse);
    });

    test('fromJson maintains backwards compatibility (defaults to true when key is absent or null)', () {
      // Arrange: legacy JSON without 'oledPureBlack'
      final legacyJsonMissing = <String, dynamic>{
        'neonAccent': 'mint',
        'contrastMultiplier': 1.15,
        'reduceMotion': true,
      };
      final legacyJsonNull = <String, dynamic>{
        'neonAccent': 'mint',
        'contrastMultiplier': 1.15,
        'reduceMotion': true,
        'oledPureBlack': null,
      };

      // Act
      final configMissing = AppThemeConfig.fromJson(legacyJsonMissing);
      final configNull = AppThemeConfig.fromJson(legacyJsonNull);

      // Assert
      expect(configMissing.oledPureBlack, isTrue);
      expect(configNull.oledPureBlack, isTrue);
      expect(configMissing.neonAccent, equals(NeonAccent.mint));
    });

    test('operator == considers oledPureBlack differentiation', () {
      // Arrange
      const baseA = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        contrastMultiplier: 1.0,
        reduceMotion: false,
        oledPureBlack: true,
      );
      const baseB = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        contrastMultiplier: 1.0,
        reduceMotion: false,
        oledPureBlack: true,
      );
      const baseDiff = AppThemeConfig(
        neonAccent: NeonAccent.cyan,
        contrastMultiplier: 1.0,
        reduceMotion: false,
        oledPureBlack: false,
      );

      // Assert
      expect(baseA, equals(baseB));
      expect(baseA, isNot(equals(baseDiff)));
    });

    test('hashCode incorporates oledPureBlack', () {
      // Arrange
      const configTrue = AppThemeConfig(oledPureBlack: true);
      const configFalse = AppThemeConfig(oledPureBlack: false);
      const configTrueClone = AppThemeConfig(oledPureBlack: true);

      // Assert
      expect(configTrue.hashCode, equals(configTrueClone.hashCode));
      expect(configTrue.hashCode, isNot(equals(configFalse.hashCode)));
    });

    test('toString representation reflects oledPureBlack state', () {
      // Arrange
      const config = AppThemeConfig(oledPureBlack: true);

      // Act & Assert
      expect(config.toString(), contains('oledPureBlack: true'));
    });
  });
}
