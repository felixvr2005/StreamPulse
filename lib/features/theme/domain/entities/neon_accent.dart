import 'package:flutter/material.dart';

/// Paleta de acentos neón personalizables inspirada en Arc Browser.
enum NeonAccent {
  cyan(
    id: 'cyan',
    displayName: 'Electric Cyan',
    color: Color(0xFF00F0FF),
    glowColor: Color(0x3300F0FF),
    darkForeground: Color(0xFF08090C),
  ),
  mint(
    id: 'mint',
    displayName: 'Cyber Mint',
    color: Color(0xFF00FFA3),
    glowColor: Color(0x3300FFA3),
    darkForeground: Color(0xFF08090C),
  ),
  purple(
    id: 'purple',
    displayName: 'Neon Violet',
    color: Color(0xFFB026FF),
    glowColor: Color(0x33B026FF),
    darkForeground: Color(0xFFFFFFFF),
  ),
  racingYellow(
    id: 'racingYellow',
    displayName: 'Racing Volt',
    color: Color(0xFFFFE600),
    glowColor: Color(0x33FFE600),
    darkForeground: Color(0xFF08090C),
  );

  final String id;
  final String displayName;
  final Color color;
  final Color glowColor;
  final Color darkForeground;

  const NeonAccent({
    required this.id,
    required this.displayName,
    required this.color,
    required this.glowColor,
    required this.darkForeground,
  });

  static NeonAccent fromId(String? id) {
    switch (id?.toLowerCase()) {
      case 'mint':
        return NeonAccent.mint;
      case 'purple':
      case 'violet':
        return NeonAccent.purple;
      case 'racingyellow':
      case 'yellow':
      case 'volt':
        return NeonAccent.racingYellow;
      case 'cyan':
      default:
        return NeonAccent.cyan;
    }
  }
}
