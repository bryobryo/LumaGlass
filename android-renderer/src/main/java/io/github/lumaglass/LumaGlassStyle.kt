package io.github.lumaglass

import android.graphics.Color

enum class LumaGlassBackdropMode {
    STATIC,
    FLOW,
    AURORA,
}

enum class LumaGlassTexture {
    NONE,
    RAIN,
    SNOWFLAKES,
    METEORS,
    GALAXY,
    HEARTS,
}

data class LumaGlassStyle(
    val isDark: Boolean = true,
    val primary: Int = Color.rgb(57, 135, 232),
    val secondary: Int = Color.rgb(118, 86, 216),
    val tertiary: Int = Color.rgb(34, 191, 161),
    val accent: Int = Color.rgb(126, 198, 255),
    val mode: LumaGlassBackdropMode = LumaGlassBackdropMode.FLOW,
    val texture: LumaGlassTexture = LumaGlassTexture.NONE,
    /** Shared normalized scene phase in the range [0, 1). */
    val phase: Float = 0.18f,
    /** 0 is milkier / blurrier, 100 is visually clearer. */
    val clarity: Int = 55,
    val rimIntensity: Float = 1f,
)
