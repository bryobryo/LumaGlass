import 'package:flutter/material.dart';

/// Four colors used by [LumaGlassBackdrop].
///
/// The first three colors render the ambient light field. [accent] is intended
/// for rims, controls and other foreground highlights.
class LumaGlassPalette {
  const LumaGlassPalette({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.accent,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color accent;

  static const midnight = LumaGlassPalette(
    primary: Color(0xFF3987E8),
    secondary: Color(0xFF7656D8),
    tertiary: Color(0xFF22BFA1),
    accent: Color(0xFF7EC6FF),
  );

  static const ocean = LumaGlassPalette(
    primary: Color(0xFF34AAA5),
    secondary: Color(0xFF477FB2),
    tertiary: Color(0xFF7068C8),
    accent: Color(0xFF74E0DC),
  );

  static const petal = LumaGlassPalette(
    primary: Color(0xFFE76F9D),
    secondary: Color(0xFFA06FDC),
    tertiary: Color(0xFF668DD5),
    accent: Color(0xFFFFA4C4),
  );

  static const pine = LumaGlassPalette(
    primary: Color(0xFF2FB58F),
    secondary: Color(0xFF6DA56E),
    tertiary: Color(0xFF3F7EB9),
    accent: Color(0xFF69DCB7),
  );

  static const ember = LumaGlassPalette(
    primary: Color(0xFFF05F68),
    secondary: Color(0xFFE58C59),
    tertiary: Color(0xFF9B5ACB),
    accent: Color(0xFFFF9992),
  );

  static const gold = LumaGlassPalette(
    primary: Color(0xFFD6A43E),
    secondary: Color(0xFFB86D4E),
    tertiary: Color(0xFF6B78A9),
    accent: Color(0xFFFFD37D),
  );

  static const mist = LumaGlassPalette(
    primary: Color(0xFF61A5D7),
    secondary: Color(0xFF6E84D5),
    tertiary: Color(0xFF4FC0B5),
    accent: Color(0xFF9FD7FF),
  );

  static const violet = LumaGlassPalette(
    primary: Color(0xFF9C6DE0),
    secondary: Color(0xFFD45B9B),
    tertiary: Color(0xFF4D96C2),
    accent: Color(0xFFD3A4FF),
  );

  static const presets = <LumaGlassPalette>[
    midnight,
    ocean,
    petal,
    pine,
    ember,
    gold,
    mist,
    violet,
  ];
}

Color lumaWithOpacity(Color color, double opacity) {
  final alpha = (opacity.clamp(0.0, 1.0) * 255).round();
  return color.withAlpha(alpha);
}
