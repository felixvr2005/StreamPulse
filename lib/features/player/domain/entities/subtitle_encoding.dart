/// Codificaciones de caracteres soportadas por libmpv para subtítulos basados en texto (SRT, SUB, etc.).
enum SubtitleEncoding {
  auto(
    mpvValue: 'auto',
    displayName: 'Automática',
    description: 'Detección inteligente del juego de caracteres.',
  ),
  utf8(
    mpvValue: 'utf-8',
    displayName: 'UTF-8',
    description: 'Estándar moderno universal.',
  ),
  latin1(
    mpvValue: 'latin1',
    displayName: 'Latin-1 (ISO-8859-1)',
    description: 'Europa occidental, castellano, tildes y eñes clásicas.',
  ),
  windows1252(
    mpvValue: 'cp1252',
    displayName: 'Windows-1252',
    description: 'Codificación ANSI tradicional para archivos SRT antiguos.',
  );

  static const SubtitleEncoding cp1252 = SubtitleEncoding.windows1252;

  final String mpvValue;
  final String displayName;
  final String description;

  const SubtitleEncoding({
    required this.mpvValue,
    required this.displayName,
    required this.description,
  });
}
