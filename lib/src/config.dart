/// How the three ambient light orbs move behind the glass.
enum LumaGlassBackdropMode {
  /// Freezes the scene at a deterministic phase.
  static,

  /// Moves the light orbs around the outside of the viewport.
  flow,

  /// Moves organic, elliptical light orbs through the interior.
  aurora,
}

/// Optional lightweight atmosphere layered above the ambient background.
enum LumaGlassTexture {
  none,
  rain,
  snowflakes,
  meteors,
  galaxy,
  hearts,
}
