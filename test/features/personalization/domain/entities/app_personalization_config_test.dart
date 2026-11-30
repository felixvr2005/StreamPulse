import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/personalization/domain/entities/app_personalization_config.dart';

void main() {
  group('UiDensity Enum Unit Tests', () {
    test('defines expected display names and scale factors for each density tier', () {
      // Arrange & Act & Assert
      expect(UiDensity.compact.displayName, equals('Compacto'));
      expect(UiDensity.compact.scaleFactor, equals(0.8));

      expect(UiDensity.comfortable.displayName, equals('Cómodo'));
      expect(UiDensity.comfortable.scaleFactor, equals(1.0));

      expect(UiDensity.spacious.displayName, equals('Espacioso'));
      expect(UiDensity.spacious.scaleFactor, equals(1.25));
    });

    test('parses exact matching string names into corresponding enum values', () {
      // Act & Assert
      expect(UiDensity.fromName('compact'), equals(UiDensity.compact));
      expect(UiDensity.fromName('comfortable'), equals(UiDensity.comfortable));
      expect(UiDensity.fromName('spacious'), equals(UiDensity.spacious));
    });

    test('handles case-insensitivity and whitespace cleanly', () {
      // Act & Assert
      expect(UiDensity.fromName('COMPACT'), equals(UiDensity.compact));
      expect(UiDensity.fromName('  Comfortable  '), equals(UiDensity.comfortable));
      expect(UiDensity.fromName('SPACIOUS'), equals(UiDensity.spacious));
    });

    test('safely falls back to UiDensity.comfortable on null, empty, or unknown strings', () {
      // Act & Assert
      expect(UiDensity.fromName(null), equals(UiDensity.comfortable));
      expect(UiDensity.fromName(''), equals(UiDensity.comfortable));
      expect(UiDensity.fromName('invalid_density_tier'), equals(UiDensity.comfortable));
    });
  });

  group('AppPersonalizationConfig Domain Entity Tests', () {
    test('instantiates with expected production default settings', () {
      // Arrange & Act
      const config = AppPersonalizationConfig();

      // Assert
      expect(config.density, equals(UiDensity.comfortable));
      expect(config.cardBorderRadius, equals(12.0));
      expect(config.enableGradients, isTrue);
      expect(config.showLiveBadges, isTrue);
      expect(config.enablePosterGlow, isTrue);
      expect(config.enableHapticFeedback, isTrue);
      expect(config.maxSearchResults, equals(50));
      expect(config.compactDrawer, isFalse);
    });

    test('copyWith produces a new immutable copy with overridden properties without mutating original', () {
      // Arrange
      const original = AppPersonalizationConfig();

      // Act
      final modified = original.copyWith(
        density: UiDensity.compact,
        cardBorderRadius: 8.0,
        enableGradients: false,
        showLiveBadges: false,
        enablePosterGlow: false,
        enableHapticFeedback: false,
        maxSearchResults: 25,
        compactDrawer: true,
      );

      // Assert - Immutability of original verified
      expect(original.density, equals(UiDensity.comfortable));
      expect(original.cardBorderRadius, equals(12.0));
      expect(original.enableGradients, isTrue);
      expect(original.compactDrawer, isFalse);

      // Assert - Modified properties applied
      expect(modified.density, equals(UiDensity.compact));
      expect(modified.cardBorderRadius, equals(8.0));
      expect(modified.enableGradients, isFalse);
      expect(modified.showLiveBadges, isFalse);
      expect(modified.enablePosterGlow, isFalse);
      expect(modified.enableHapticFeedback, isFalse);
      expect(modified.maxSearchResults, equals(25));
      expect(modified.compactDrawer, isTrue);
    });

    test('copyWith without parameters produces an equivalent config object', () {
      // Arrange
      const original = AppPersonalizationConfig(
        density: UiDensity.spacious,
        cardBorderRadius: 16.0,
        compactDrawer: true,
      );

      // Act
      final copy = original.copyWith();

      // Assert
      expect(copy.density, equals(original.density));
      expect(copy.cardBorderRadius, equals(original.cardBorderRadius));
      expect(copy.compactDrawer, equals(original.compactDrawer));
      expect(copy, equals(original));
    });

    test('serializes to JSON map with expected schema keys', () {
      // Arrange
      const config = AppPersonalizationConfig(
        density: UiDensity.spacious,
        cardBorderRadius: 16.0,
        enableGradients: false,
        showLiveBadges: true,
        enablePosterGlow: false,
        enableHapticFeedback: true,
        maxSearchResults: 75,
        compactDrawer: true,
      );

      // Act
      final json = config.toJson();

      // Assert
      expect(json['density'], equals('spacious'));
      expect(json['cardBorderRadius'], equals(16.0));
      expect(json['enableGradients'], isFalse);
      expect(json['showLiveBadges'], isTrue);
      expect(json['enablePosterGlow'], isFalse);
      expect(json['enableHapticFeedback'], isTrue);
      expect(json['maxSearchResults'], equals(75));
      expect(json['compactDrawer'], isTrue);
    });

    test('deserializes from JSON map accurately restoring identical config object', () {
      // Arrange
      final json = {
        'density': 'compact',
        'cardBorderRadius': 6.5,
        'enableGradients': true,
        'showLiveBadges': false,
        'enablePosterGlow': true,
        'enableHapticFeedback': false,
        'maxSearchResults': 30,
        'compactDrawer': true,
      };

      // Act
      final config = AppPersonalizationConfig.fromJson(json);

      // Assert
      expect(config.density, equals(UiDensity.compact));
      expect(config.cardBorderRadius, equals(6.5));
      expect(config.enableGradients, isTrue);
      expect(config.showLiveBadges, isFalse);
      expect(config.enablePosterGlow, isTrue);
      expect(config.enableHapticFeedback, isFalse);
      expect(config.maxSearchResults, equals(30));
      expect(config.compactDrawer, isTrue);
    });

    test('fromJson handles empty, null, or malformed JSON gracefully with fallback defaults', () {
      // Arrange & Act
      final fromEmpty = AppPersonalizationConfig.fromJson(const {});
      final fromMalformedTypes = AppPersonalizationConfig.fromJson(const {
        'density': 12345, // invalid type
        'cardBorderRadius': 14, // int instead of double
        'enableGradients': 'true', // string instead of bool
        'maxSearchResults': 'invalid',
      });

      // Assert
      expect(fromEmpty.density, equals(UiDensity.comfortable));
      expect(fromEmpty.cardBorderRadius, equals(12.0));
      expect(fromEmpty.enableGradients, isTrue);
      expect(fromEmpty.maxSearchResults, equals(50));

      expect(fromMalformedTypes.density, equals(UiDensity.comfortable));
      expect(fromMalformedTypes.cardBorderRadius, equals(14.0)); // correctly cast from num
      expect(fromMalformedTypes.maxSearchResults, equals(50));
    });

    test('equality and hashCode contract: identical values are equal and have matching hashCodes', () {
      // Arrange
      const instance1 = AppPersonalizationConfig(
        density: UiDensity.compact,
        cardBorderRadius: 10.0,
        enableGradients: false,
      );
      const instance2 = AppPersonalizationConfig(
        density: UiDensity.compact,
        cardBorderRadius: 10.0,
        enableGradients: false,
      );
      const instanceDifferent = AppPersonalizationConfig(
        density: UiDensity.spacious,
        cardBorderRadius: 10.0,
        enableGradients: false,
      );

      // Act & Assert
      expect(instance1, equals(instance2));
      expect(instance1.hashCode, equals(instance2.hashCode));
      expect(instance1 == instanceDifferent, isFalse);
      expect(instance1.hashCode == instanceDifferent.hashCode, isFalse);
    });
  });
}
