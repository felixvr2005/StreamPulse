import 'package:flutter/foundation.dart';

/// Pista de Subtítulo Inyectada Dinámicamente por un Addon (OpenSubtitles v3, etc.)
@immutable
class SubtitleTrack {
  final String id;
  final String langCode; // ej. 'spa', 'eng', 'fra'
  final String label; // ej. 'Español (Castellano)', 'English'
  final String url; // Enlace directo al archivo .srt o .vtt
  final String sourceAddonId; // ID del complemento proveedor (ej. 'org.stremio.opensubtitlesv3')
  final String encoding;
  final bool isDefault;

  const SubtitleTrack({
    required this.id,
    required this.langCode,
    required this.label,
    required this.url,
    required this.sourceAddonId,
    this.encoding = 'UTF-8',
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'langCode': langCode,
        'label': label,
        'url': url,
        'sourceAddonId': sourceAddonId,
        'encoding': encoding,
        'isDefault': isDefault,
      };

  factory SubtitleTrack.fromJson(Map<String, dynamic> json) => SubtitleTrack(
        id: json['id'] as String,
        langCode: json['langCode'] as String? ?? 'und',
        label: json['label'] as String? ?? 'Subtítulo',
        url: json['url'] as String,
        sourceAddonId: json['sourceAddonId'] as String? ?? 'unknown',
        encoding: json['encoding'] as String? ?? 'UTF-8',
        isDefault: json['isDefault'] as bool? ?? false,
      );
}
