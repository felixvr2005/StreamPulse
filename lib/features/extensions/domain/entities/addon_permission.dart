import 'package:flutter/material.dart';

/// Permisos y Capacidades Granulares por Complemento (Addon Sandbox Security)
/// Cada addon debe declarar explícitamente qué recursos necesita.
/// El usuario tiene control total para otorgar o revocar cualquier permiso.
enum AddonPermission {
  /// Inyección de catálogos y listas multimedia (Películas, Series, Anime, IPTV)
  catalogRead,

  /// Enriquecimiento de metadatos (Sinopsis, carátulas, puntuaciones, directores, reparto)
  metadataRead,

  /// Descarga e inyección dinámica de subtítulos sincronizados (OpenSubtitles v3)
  subtitlesRead,

  /// Resolución de enlaces de vídeo y fuentes de streaming
  streamsRead,

  /// Acceso a endpoints externos mediante peticiones de red seguras HTTP/HTTPS
  networkExternal,
}

extension AddonPermissionExtension on AddonPermission {
  String get id => name;

  String get label {
    switch (this) {
      case AddonPermission.catalogRead:
        return 'Inyectar Catálogos';
      case AddonPermission.metadataRead:
        return 'Leer Metadatos y Carátulas';
      case AddonPermission.subtitlesRead:
        return 'Descargar Subtítulos';
      case AddonPermission.streamsRead:
        return 'Resolver Fuentes de Vídeo';
      case AddonPermission.networkExternal:
        return 'Acceso a Red Externa';
    }
  }

  String get description {
    switch (this) {
      case AddonPermission.catalogRead:
        return 'Permite al addon añadir listas de películas, series, anime o canales.';
      case AddonPermission.metadataRead:
        return 'Permite obtener información enriquecida, pósters oficiales y valoraciones.';
      case AddonPermission.subtitlesRead:
        return 'Permite buscar e inyectar pistas de subtítulos en varios idiomas.';
      case AddonPermission.streamsRead:
        return 'Permite resolver enlaces de transmisión directa para reproducir vídeos.';
      case AddonPermission.networkExternal:
        return 'Permite realizar peticiones seguras a servidores externos declarados.';
    }
  }

  IconData get icon {
    switch (this) {
      case AddonPermission.catalogRead:
        return Icons.auto_awesome_motion_rounded;
      case AddonPermission.metadataRead:
        return Icons.info_outline_rounded;
      case AddonPermission.subtitlesRead:
        return Icons.subtitles_rounded;
      case AddonPermission.streamsRead:
        return Icons.play_circle_outline_rounded;
      case AddonPermission.networkExternal:
        return Icons.language_rounded;
    }
  }

  Color get color {
    switch (this) {
      case AddonPermission.catalogRead:
        return Colors.blueAccent;
      case AddonPermission.metadataRead:
        return Colors.purpleAccent;
      case AddonPermission.subtitlesRead:
        return Colors.amberAccent;
      case AddonPermission.streamsRead:
        return Colors.greenAccent;
      case AddonPermission.networkExternal:
        return Colors.cyanAccent;
    }
  }

  bool get isSensitive => this == AddonPermission.streamsRead || this == AddonPermission.networkExternal;
}
