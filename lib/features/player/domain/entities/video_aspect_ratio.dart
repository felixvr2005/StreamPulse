import 'package:flutter/material.dart';

/// Relaciones de aspecto y modos de escalado visual para la pantalla del reproductor.
enum VideoAspectRatio {
  contain(BoxFit.contain, 'Ajustar (Original)', null),
  cover(BoxFit.cover, 'Llenar Pantalla', null),
  fill16x9(BoxFit.fill, 'Estirar 16:9', 16 / 9),
  zoom21x9(BoxFit.cover, 'Cine 21:9 (Anamórfico)', 21 / 9),
  standard4x3(BoxFit.contain, 'Clásico 4:3', 4 / 3);

  final BoxFit fit;
  final String label;
  final double? targetRatio;

  const VideoAspectRatio(this.fit, this.label, this.targetRatio);

  /// Etiqueta compacta para botones rápidos y badges en pantalla
  String get compactLabel {
    switch (this) {
      case VideoAspectRatio.contain:
        return 'Ajustar';
      case VideoAspectRatio.cover:
        return 'Llenar';
      case VideoAspectRatio.fill16x9:
        return '16:9';
      case VideoAspectRatio.zoom21x9:
        return '21:9';
      case VideoAspectRatio.standard4x3:
        return '4:3';
    }
  }
}
