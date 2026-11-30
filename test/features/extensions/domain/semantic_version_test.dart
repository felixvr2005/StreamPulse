import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/extensions/domain/entities/semantic_version.dart';

void main() {
  group('Prompt 87: SemanticVersion Value Object & Comparison Tests', () {
    group('Parsing standard semver', () {
      test('parses basic semantic version without prefix', () {
        // Arrange & Act
        final version = SemanticVersion.parse('1.2.3');

        // Assert
        expect(version.major, equals(1));
        expect(version.minor, equals(2));
        expect(version.patch, equals(3));
        expect(version.preRelease, isNull);
        expect(version.build, isNull);
        expect(version.toString(), equals('1.2.3'));
      });

      test('parses version with leading lowercase "v" prefix', () {
        // Arrange & Act
        final version = SemanticVersion.parse('v2.0.1');

        // Assert
        expect(version.major, equals(2));
        expect(version.minor, equals(0));
        expect(version.patch, equals(1));
        expect(version.preRelease, isNull);
        expect(version.build, isNull);
      });

      test('parses version with leading uppercase "V" prefix', () {
        // Arrange & Act
        final version = SemanticVersion.parse('V3.4.5');

        // Assert
        expect(version.major, equals(3));
        expect(version.minor, equals(4));
        expect(version.patch, equals(5));
      });

      test('parses version with pre-release tag', () {
        // Arrange & Act
        final version = SemanticVersion.parse('0.9.5-beta');

        // Assert
        expect(version.major, equals(0));
        expect(version.minor, equals(9));
        expect(version.patch, equals(5));
        expect(version.preRelease, equals('beta'));
        expect(version.build, isNull);
      });

      test('parses version with build metadata and prefix', () {
        // Arrange & Act
        final version = SemanticVersion.parse('v1.0.0+build123');

        // Assert
        expect(version.major, equals(1));
        expect(version.minor, equals(0));
        expect(version.patch, equals(0));
        expect(version.preRelease, isNull);
        expect(version.build, equals('build123'));
      });

      test('parses complex version with both pre-release and build metadata', () {
        // Arrange & Act
        final version = SemanticVersion.parse('2.1.0-alpha.1+20230101');

        // Assert
        expect(version.major, equals(2));
        expect(version.minor, equals(1));
        expect(version.patch, equals(0));
        expect(version.preRelease, equals('alpha.1'));
        expect(version.build, equals('20230101'));
      });

      test('trims surrounding whitespace before parsing', () {
        // Arrange & Act
        final version = SemanticVersion.parse('  1.2.3  ');

        // Assert
        expect(version.major, equals(1));
        expect(version.minor, equals(2));
        expect(version.patch, equals(3));
      });

      test('handles large major, minor, patch numbers correctly', () {
        // Arrange & Act
        final version = SemanticVersion.parse('100.2000.30000');

        // Assert
        expect(version.major, equals(100));
        expect(version.minor, equals(2000));
        expect(version.patch, equals(30000));
      });
    });

    group('Safe parsing with tryParse & error handling', () {
      test('tryParse returns null on null or empty input', () {
        // Arrange, Act & Assert
        expect(SemanticVersion.tryParse(null), isNull);
        expect(SemanticVersion.tryParse(''), isNull);
        expect(SemanticVersion.tryParse('   '), isNull);
      });

      test('tryParse returns null on incomplete semver representations', () {
        // Arrange, Act & Assert
        expect(SemanticVersion.tryParse('1'), isNull);
        expect(SemanticVersion.tryParse('1.2'), isNull);
        expect(SemanticVersion.tryParse('1.2.'), isNull);
        expect(SemanticVersion.tryParse('.1.2'), isNull);
        expect(SemanticVersion.tryParse('v'), isNull);
      });

      test('tryParse returns null on non-numeric or malformed tokens', () {
        // Arrange, Act & Assert
        expect(SemanticVersion.tryParse('1.2.x'), isNull);
        expect(SemanticVersion.tryParse('a.b.c'), isNull);
        expect(SemanticVersion.tryParse('1.two.3'), isNull);
        expect(SemanticVersion.tryParse('latest'), isNull);
        expect(SemanticVersion.tryParse('vNext'), isNull);
      });

      test('tryParse returns null on negative numbers', () {
        // Arrange, Act & Assert
        expect(SemanticVersion.tryParse('-1.0.0'), isNull);
        expect(SemanticVersion.tryParse('1.-2.0'), isNull);
        expect(SemanticVersion.tryParse('1.0.-3'), isNull);
      });

      test('parse throws FormatException on invalid input', () {
        // Arrange, Act & Assert
        expect(() => SemanticVersion.parse('invalid'), throwsFormatException);
        expect(() => SemanticVersion.parse('1.0'), throwsFormatException);
        expect(() => SemanticVersion.parse(''), throwsFormatException);
      });
    });

    group('Equality, hashCode, and comparison operators', () {
      test('implements value equality and hashCode consistency', () {
        // Arrange
        final v1 = SemanticVersion.parse('1.2.3');
        final v2 = SemanticVersion.parse('v1.2.3');
        final v3 = SemanticVersion.parse('1.2.4');

        // Assert
        expect(v1, equals(v2));
        expect(v1.hashCode, equals(v2.hashCode));
        expect(v1 == v3, isFalse);
      });

      test('evaluates greater-than (>) and less-than (<) operators correctly', () {
        // Arrange
        final v1 = SemanticVersion.parse('1.0.0');
        final v2 = SemanticVersion.parse('1.0.1');
        final v3 = SemanticVersion.parse('1.1.0');
        final v4 = SemanticVersion.parse('2.0.0');

        // Assert - Patch
        expect(v2 > v1, isTrue);
        expect(v1 < v2, isTrue);

        // Assert - Minor
        expect(v3 > v2, isTrue);
        expect(v2 < v3, isTrue);

        // Assert - Major
        expect(v4 > v3, isTrue);
        expect(v3 < v4, isTrue);
      });

      test('evaluates greater-or-equal (>=) and less-or-equal (<=) operators', () {
        // Arrange
        final a = SemanticVersion.parse('1.5.0');
        final b = SemanticVersion.parse('1.5.0');
        final c = SemanticVersion.parse('1.4.9');

        // Assert
        expect(a >= b, isTrue);
        expect(a <= b, isTrue);
        expect(a >= c, isTrue);
        expect(c <= a, isTrue);
        expect(c >= a, isFalse);
      });

      test('pre-release versions have lower precedence than normal versions', () {
        // Arrange
        final release = SemanticVersion.parse('1.0.0');
        final preRelease = SemanticVersion.parse('1.0.0-beta');

        // Assert
        expect(release > preRelease, isTrue);
        expect(preRelease < release, isTrue);
        expect(release.compareTo(preRelease) > 0, isTrue);
      });

      test('correctly sorts an unordered list of semantic versions', () {
        // Arrange
        final list = [
          SemanticVersion.parse('2.0.0'),
          SemanticVersion.parse('0.9.0'),
          SemanticVersion.parse('1.0.1'),
          SemanticVersion.parse('1.0.0'),
          SemanticVersion.parse('1.1.0'),
        ];

        // Act
        list.sort();

        // Assert
        expect(list.map((v) => v.toString()).toList(), equals([
          '0.9.0',
          '1.0.0',
          '1.0.1',
          '1.1.0',
          '2.0.0',
        ]));
      });
    });

    group('Bump classification and isNewerThan', () {
      test('isNewerThan returns true strictly for higher precedence versions', () {
        // Arrange
        final base = SemanticVersion.parse('1.2.0');
        final newerPatch = SemanticVersion.parse('1.2.1');
        final newerMinor = SemanticVersion.parse('1.3.0');
        final newerMajor = SemanticVersion.parse('2.0.0');
        final same = SemanticVersion.parse('1.2.0');
        final older = SemanticVersion.parse('1.1.9');

        // Assert
        expect(newerPatch.isNewerThan(base), isTrue);
        expect(newerMinor.isNewerThan(base), isTrue);
        expect(newerMajor.isNewerThan(base), isTrue);
        expect(same.isNewerThan(base), isFalse);
        expect(older.isNewerThan(base), isFalse);
      });

      test('isMajorBump identifies major breaking updates correctly', () {
        // Arrange
        final base = SemanticVersion.parse('1.5.3');
        final majorJump = SemanticVersion.parse('2.0.0');
        final largeMajorJump = SemanticVersion.parse('5.1.0');
        final minorJump = SemanticVersion.parse('1.6.0');
        final patchJump = SemanticVersion.parse('1.5.4');
        final downgrade = SemanticVersion.parse('0.9.9');

        // Assert
        expect(majorJump.isMajorBump(base), isTrue);
        expect(largeMajorJump.isMajorBump(base), isTrue);
        expect(minorJump.isMajorBump(base), isFalse);
        expect(patchJump.isMajorBump(base), isFalse);
        expect(downgrade.isMajorBump(base), isFalse);
        expect(base.isMajorBump(base), isFalse);
      });

      test('isMinorBump identifies minor feature additions correctly', () {
        // Arrange
        final base = SemanticVersion.parse('1.2.3');
        final minorJump = SemanticVersion.parse('1.3.0');
        final minorWithPatch = SemanticVersion.parse('1.4.1');
        final majorJump = SemanticVersion.parse('2.0.0');
        final patchJump = SemanticVersion.parse('1.2.4');
        final downgradeMinor = SemanticVersion.parse('1.1.9');

        // Assert
        expect(minorJump.isMinorBump(base), isTrue);
        expect(minorWithPatch.isMinorBump(base), isTrue);
        expect(majorJump.isMinorBump(base), isFalse);
        expect(patchJump.isMinorBump(base), isFalse);
        expect(downgradeMinor.isMinorBump(base), isFalse);
        expect(base.isMinorBump(base), isFalse);
      });

      test('isPatchBump identifies bug fix patches correctly', () {
        // Arrange
        final base = SemanticVersion.parse('2.4.1');
        final patchJump = SemanticVersion.parse('2.4.2');
        final largePatchJump = SemanticVersion.parse('2.4.10');
        final minorJump = SemanticVersion.parse('2.5.0');
        final majorJump = SemanticVersion.parse('3.0.0');
        final downgradePatch = SemanticVersion.parse('2.4.0');

        // Assert
        expect(patchJump.isPatchBump(base), isTrue);
        expect(largePatchJump.isPatchBump(base), isTrue);
        expect(minorJump.isPatchBump(base), isFalse);
        expect(majorJump.isPatchBump(base), isFalse);
        expect(downgradePatch.isPatchBump(base), isFalse);
        expect(base.isPatchBump(base), isFalse);
      });
    });
  });
}
