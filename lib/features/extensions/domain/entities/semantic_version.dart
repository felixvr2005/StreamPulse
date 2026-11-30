import 'package:flutter/foundation.dart';

/// Representación Inmutable de Versión Semántica (SemVer 2.0.0).
/// Permite parsear, comparar y clasificar saltos de versión (major, minor, patch).
@immutable
class SemanticVersion implements Comparable<SemanticVersion> {
  final int major;
  final int minor;
  final int patch;
  final String? preRelease;
  final String? build;

  static final RegExp _semVerRegex = RegExp(
    r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+([0-9A-Za-z.-]+))?$',
  );

  const SemanticVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.preRelease,
    this.build,
  });

  /// Parsea una cadena de versión semántica o lanza [FormatException] si es inválida.
  static SemanticVersion parse(String version) {
    final parsed = tryParse(version);
    if (parsed == null) {
      throw FormatException('Formato de versión semántica no válido: "$version"');
    }
    return parsed;
  }

  /// Intenta parsear una cadena de versión semántica, retornando `null` ante cadenas no válidas.
  static SemanticVersion? tryParse(String? version) {
    if (version == null) return null;
    final trimmed = version.trim();
    if (trimmed.isEmpty) return null;

    final match = _semVerRegex.firstMatch(trimmed);
    if (match == null) return null;

    final major = int.tryParse(match.group(1)!);
    final minor = int.tryParse(match.group(2)!);
    final patch = int.tryParse(match.group(3)!);

    if (major == null || minor == null || patch == null) return null;

    return SemanticVersion(
      major: major,
      minor: minor,
      patch: patch,
      preRelease: match.group(4),
      build: match.group(5),
    );
  }

  /// Determina si esta versión es estrictamente más reciente que [other].
  bool isNewerThan(SemanticVersion other) => compareTo(other) > 0;

  /// Determina si representa un salto de versión mayor (Breaking Change).
  bool isMajorBump(SemanticVersion other) =>
      isNewerThan(other) && major > other.major;

  /// Determina si representa un salto de versión menor (Nuevas funcionalidades compatibles).
  bool isMinorBump(SemanticVersion other) =>
      isNewerThan(other) && major == other.major && minor > other.minor;

  /// Determina si representa un parche de corrección de errores compatible.
  bool isPatchBump(SemanticVersion other) =>
      isNewerThan(other) &&
      major == other.major &&
      minor == other.minor &&
      patch > other.patch;

  @override
  int compareTo(SemanticVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);

    // Si una es versión final y otra es pre-release, la final tiene mayor precedencia
    if (preRelease == null && other.preRelease != null) return 1;
    if (preRelease != null && other.preRelease == null) return -1;
    if (preRelease != null && other.preRelease != null) {
      return preRelease!.compareTo(other.preRelease!);
    }

    return 0;
  }

  bool operator <(SemanticVersion other) => compareTo(other) < 0;
  bool operator >(SemanticVersion other) => compareTo(other) > 0;
  bool operator <=(SemanticVersion other) => compareTo(other) <= 0;
  bool operator >=(SemanticVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SemanticVersion &&
          runtimeType == other.runtimeType &&
          major == other.major &&
          minor == other.minor &&
          patch == other.patch &&
          preRelease == other.preRelease;

  @override
  int get hashCode => Object.hash(major, minor, patch, preRelease);

  @override
  String toString() {
    final buffer = StringBuffer('$major.$minor.$patch');
    if (preRelease != null) {
      buffer.write('-$preRelease');
    }
    if (build != null) {
      buffer.write('+$build');
    }
    return buffer.toString();
  }
}
