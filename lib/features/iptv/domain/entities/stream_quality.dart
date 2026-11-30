enum StreamQuality implements Comparable<StreamQuality> {
  uhd4k,
  fhd,
  hd,
  sd,
  unknown;

  /// Prioridad numérica para ordenamiento descendente (4K > FHD > HD > SD > unknown)
  int get priority {
    switch (this) {
      case StreamQuality.uhd4k:
        return 4;
      case StreamQuality.fhd:
        return 3;
      case StreamQuality.hd:
        return 2;
      case StreamQuality.sd:
        return 1;
      case StreamQuality.unknown:
        return 0;
    }
  }

  /// Etiqueta legible para la UI
  String get displayName {
    switch (this) {
      case StreamQuality.uhd4k:
        return '4K UHD';
      case StreamQuality.fhd:
        return '1080p FHD';
      case StreamQuality.hd:
        return '720p HD';
      case StreamQuality.sd:
        return 'SD';
      case StreamQuality.unknown:
        return 'Auto';
    }
  }

  String get label => displayName;

  @override
  int compareTo(StreamQuality other) => other.priority.compareTo(priority);
}
