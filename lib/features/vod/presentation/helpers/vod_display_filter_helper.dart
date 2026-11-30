import 'dart:convert';
import 'package:flutter/material.dart';

import '../../../player/domain/entities/video_aspect_ratio.dart';

/// Helper de presentación para inyectar transformaciones visuales de aspect-ratio,
/// escala y filtros de nitidez/contraste CSS sobre elementos <video> en WebView/HTML5.
class VodDisplayFilterHelper {
  const VodDisplayFilterHelper._();

  /// Genera el script JS para reescalar el contenedor de video en WebView
  static String buildAspectRatioJs(VideoAspectRatio ratio) {
    final fitStr = switch (ratio.fit) {
      BoxFit.cover => 'cover',
      BoxFit.fill => 'fill',
      _ => 'contain',
    };
    final ratioStr = ratio.targetRatio != null
        ? ratio.targetRatio!.toStringAsFixed(4)
        : 'auto';
    final hasTargetRatio = ratio.targetRatio != null;

    return '''
      (function() {
        var applyRatio = function(v) {
          v.style.objectFit = ${jsonEncode(fitStr)};
          v.style.aspectRatio = ${jsonEncode(ratioStr)};
          if ($hasTargetRatio) {
            v.style.width = 'auto';
            v.style.height = 'auto';
            v.style.maxWidth = '100%';
            v.style.maxHeight = '100%';
            v.style.margin = 'auto';
          } else {
            v.style.width = '100%';
            v.style.height = '100%';
            v.style.maxWidth = 'none';
            v.style.maxHeight = 'none';
          }
          v.style.transform = 'none';
        };

        document.querySelectorAll('video').forEach(applyRatio);
        document.querySelectorAll('iframe').forEach(function(f) {
          try {
            var doc = f.contentDocument || f.contentWindow.document;
            if (doc) {
              doc.querySelectorAll('video').forEach(applyRatio);
            }
          } catch(e) {}
        });
      })();
    ''';
  }

  /// Genera el script JS para aplicar filtros de nitidez y contraste en tiempo real
  static String buildSharpnessFilterJs({required bool enabled, double intensity = 0.65}) {
    final filterStr = enabled
        ? 'contrast(${(100 + intensity.clamp(0.0, 1.0) * 20).toInt()}%) saturate(${(100 + intensity.clamp(0.0, 1.0) * 15).toInt()}%)'
        : 'none';

    return '''
      (function() {
        var applyFilter = function(v) {
          v.style.filter = ${jsonEncode(filterStr)};
        };

        document.querySelectorAll('video').forEach(applyFilter);
        document.querySelectorAll('iframe').forEach(function(f) {
          try {
            var doc = f.contentDocument || f.contentWindow.document;
            if (doc) {
              doc.querySelectorAll('video').forEach(applyFilter);
            }
          } catch(e) {}
        });
      })();
    ''';
  }
}
