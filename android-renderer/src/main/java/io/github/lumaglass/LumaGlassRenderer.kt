package io.github.lumaglass

import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.SweepGradient
import java.util.Random
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sin

/**
 * Static Android Canvas reference renderer for the LumaGlass visual model.
 *
 * This is intentionally not a Compose widget and it does not perform true
 * backdrop blur. It is useful for exported bitmaps, thumbnails, generated
 * images, or as a readable native reference when porting the live Flutter
 * implementation to another Android renderer.
 */
object LumaGlassRenderer {
    fun drawBackdrop(canvas: Canvas, bounds: RectF, style: LumaGlassStyle) {
        if (bounds.width() <= 0f || bounds.height() <= 0f) return
        drawBase(canvas, bounds, style)
        drawAmbientLights(canvas, bounds, style)
        drawTexture(canvas, bounds, style)
    }

    /**
     * Draws the translucent fill and three narrow optical rim rings.
     *
     * For exported images, blur the background region before calling this if a
     * true frosted-glass look is required.
     */
    fun drawGlassChrome(
        canvas: Canvas,
        bounds: RectF,
        radius: Float,
        style: LumaGlassStyle,
    ) {
        if (bounds.width() <= 0f || bounds.height() <= 0f) return
        val t = (style.clarity.coerceIn(0, 100) / 100f)
        val fade = 1f - t
        val fillAlpha = ((if (style.isDark) 0.285f else 0.46f) * fade * fade * 255f)
            .toInt()
            .coerceIn(0, 255)
        canvas.drawRoundRect(
            bounds,
            radius,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb(fillAlpha, 255, 255, 255)
            },
        )

        val rim = style.rimIntensity.coerceAtLeast(0f)
        val edgeAlpha = (lerp(0.35f, 0.275f, t) * rim).coerceIn(0f, 1f)
        val outer = RectF(bounds).apply { inset(0.52f, 0.52f) }
        canvas.drawRoundRect(
            outer,
            max(0f, radius - 0.52f),
            max(0f, radius - 0.52f),
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.style = Paint.Style.STROKE
                strokeWidth = 1.04f
                shader = LinearGradient(
                    outer.left,
                    outer.top,
                    outer.right,
                    outer.bottom,
                    intArrayOf(
                        withAlpha(Color.WHITE, (edgeAlpha * 255f).toInt()),
                        withAlpha(Color.WHITE, (edgeAlpha * 0.72f * 255f).toInt()),
                        withAlpha(style.accent, (edgeAlpha * 0.46f * 255f).toInt()),
                        withAlpha(Color.WHITE, (edgeAlpha * 0.13f * 255f).toInt()),
                    ),
                    floatArrayOf(0f, 0.24f, 0.58f, 1f),
                    Shader.TileMode.CLAMP,
                )
            },
        )

        val refract = RectF(bounds).apply { inset(1.28f, 1.28f) }
        if (refract.width() > 0f && refract.height() > 0f) {
            canvas.drawRoundRect(
                refract,
                max(0f, radius - 1.28f),
                max(0f, radius - 1.28f),
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    this.style = Paint.Style.STROKE
                    strokeWidth = 0.72f
                    shader = SweepGradient(
                        refract.centerX(),
                        refract.centerY(),
                        intArrayOf(
                            withAlpha(Color.WHITE, (0.045f * rim * 255f).toInt()),
                            withAlpha(Color.WHITE, (0.19f * rim * 255f).toInt()),
                            withAlpha(style.accent, (0.095f * rim * 255f).toInt()),
                            Color.TRANSPARENT,
                            withAlpha(Color.BLACK, (0.07f * rim * 255f).toInt()),
                            Color.TRANSPARENT,
                            withAlpha(Color.WHITE, (0.12f * rim * 255f).toInt()),
                            withAlpha(Color.WHITE, (0.045f * rim * 255f).toInt()),
                        ),
                        floatArrayOf(0f, 0.10f, 0.19f, 0.34f, 0.53f, 0.69f, 0.88f, 1f),
                    )
                },
            )
        }

        val inner = RectF(bounds).apply { inset(1.88f, 1.88f) }
        if (inner.width() > 0f && inner.height() > 0f) {
            canvas.drawRoundRect(
                inner,
                max(0f, radius - 1.88f),
                max(0f, radius - 1.88f),
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    this.style = Paint.Style.STROKE
                    strokeWidth = 0.56f
                    shader = LinearGradient(
                        inner.left,
                        inner.top,
                        inner.right,
                        inner.bottom,
                        intArrayOf(
                            withAlpha(
                                Color.WHITE,
                                ((if (style.isDark) 0.145f else 0.20f) * rim * 255f).toInt(),
                            ),
                            Color.TRANSPARENT,
                            withAlpha(
                                Color.BLACK,
                                ((if (style.isDark) 0.115f else 0.065f) * rim * 255f).toInt(),
                            ),
                        ),
                        floatArrayOf(0f, 0.48f, 1f),
                        Shader.TileMode.CLAMP,
                    )
                },
            )
        }
    }

    private fun drawBase(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val snow = style.texture == LumaGlassTexture.SNOWFLAKES
        val top = if (snow) {
            if (style.isDark) Color.rgb(8, 19, 33) else Color.rgb(215, 235, 245)
        } else {
            if (style.isDark) Color.rgb(18, 26, 45) else Color.rgb(234, 242, 248)
        }
        val bottom = if (snow) {
            if (style.isDark) Color.rgb(4, 10, 18) else Color.rgb(201, 215, 217)
        } else {
            if (style.isDark) Color.rgb(11, 17, 30) else Color.rgb(220, 231, 238)
        }
        canvas.drawRect(
            rect,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                shader = LinearGradient(
                    rect.left,
                    rect.top,
                    rect.right,
                    rect.bottom,
                    top,
                    bottom,
                    Shader.TileMode.CLAMP,
                )
            },
        )
    }

    private fun drawAmbientLights(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val interior = style.mode == LumaGlassBackdropMode.AURORA
        val minSide = min(rect.width(), rect.height())
        val orbSize = min(600f, max(430f, minSide * 1.28f))
        val radiusX = if (interior) max(56f, rect.width() * 0.30f)
        else (rect.width() / 2f) + (orbSize * 0.22f)
        val radiusY = if (interior) max(120f, rect.height() * 0.30f)
        else (rect.height() / 2f) + (orbSize * 0.12f)
        val normalized = if (style.mode == LumaGlassBackdropMode.STATIC) 0.18f else normalize(style.phase)
        val angle = normalized * (PI * 2.0)

        drawOrbAt(
            canvas, rect, orbSize, radiusX, radiusY, angle + 0.10,
            style.primary, if (style.isDark) 128 else 84,
            interior, 1.30f, 0.82f, 0.35, -0.30f,
        )
        drawOrbAt(
            canvas, rect, orbSize * 0.98f, radiusX * 1.02f, radiusY * 0.99f,
            angle + ((PI * 2.0) / 3.0) + 0.18,
            style.secondary, if (style.isDark) 110 else 74,
            interior, 0.84f, 1.26f, 2.10, 0.42f,
        )
        drawOrbAt(
            canvas, rect, orbSize * 1.07f, radiusX * 0.98f, radiusY * 1.02f,
            angle + ((PI * 4.0) / 3.0) - 0.10,
            style.tertiary, if (style.isDark) 118 else 69,
            interior, 1.38f, 0.74f, 4.30, -0.62f,
        )
    }

    private fun drawOrbAt(
        canvas: Canvas,
        rect: RectF,
        orbSize: Float,
        radiusX: Float,
        radiusY: Float,
        angle: Double,
        color: Int,
        alpha: Int,
        organic: Boolean,
        shapeX: Float,
        shapeY: Float,
        shapePhase: Double,
        rotationBase: Float,
    ) {
        val cx = rect.centerX() + (cos(angle) * radiusX).toFloat()
        val cy = rect.centerY() + (sin(angle) * radiusY).toFloat()
        val pulseX = if (organic) 1f + (sin((angle * 2.0) + shapePhase) * 0.075).toFloat() else 1f
        val pulseY = if (organic) 1f + (cos((angle * 3.0) + shapePhase) * 0.065).toFloat() else 1f
        val rotation = if (organic) rotationBase + (sin(angle + shapePhase) * 0.18).toFloat() else 0f
        val radius = max(1f, orbSize / 2f)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                cx,
                cy,
                radius,
                intArrayOf(
                    withAlpha(color, alpha),
                    withAlpha(color, (alpha * 0.42f).toInt()),
                    Color.TRANSPARENT,
                ),
                floatArrayOf(0f, 0.46f, 1f),
                Shader.TileMode.CLAMP,
            )
        }
        val save = canvas.save()
        canvas.rotate(Math.toDegrees(rotation.toDouble()).toFloat(), cx, cy)
        canvas.scale(if (organic) shapeX * pulseX else 1f, if (organic) shapeY * pulseY else 1f, cx, cy)
        canvas.drawCircle(cx, cy, radius, paint)
        canvas.restoreToCount(save)
    }

    private fun drawTexture(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        when (style.texture) {
            LumaGlassTexture.NONE -> Unit
            LumaGlassTexture.RAIN -> drawRain(canvas, rect, style)
            LumaGlassTexture.SNOWFLAKES -> drawSnow(canvas, rect, style)
            LumaGlassTexture.METEORS -> drawMeteors(canvas, rect, style)
            LumaGlassTexture.GALAXY -> drawGalaxy(canvas, rect, style)
            LumaGlassTexture.HEARTS -> drawHearts(canvas, rect, style)
        }
    }

    private fun drawRain(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val progress = texturePhase(style.phase, 4.2f)
        val random = Random(0x4A21)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.style = Paint.Style.STROKE
            strokeCap = Paint.Cap.ROUND
        }
        repeat(48) {
            val x = rect.left + random.nextFloat() * (rect.width() + 40f) - 20f
            val baseY = rect.top + random.nextFloat() * (rect.height() + 30f) - 15f
            val speed = 0.58f + random.nextFloat() * 0.66f
            val y = rect.top + (((baseY - rect.top) + rect.height() * progress * speed) % (rect.height() + 48f)) - 24f
            val length = min(rect.width(), rect.height()) * (0.030f + random.nextFloat() * 0.032f)
            val dx = length * (0.14f + random.nextFloat() * 0.08f)
            val dy = length * (0.82f + random.nextFloat() * 0.12f)
            paint.strokeWidth = 0.85f + random.nextFloat() * 0.45f
            paint.color = tone(style, if (style.isDark) 22 else 14)
            canvas.drawLine(x, y, x - dx, y + dy, paint)
        }
    }

    private fun drawSnow(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val progress = texturePhase(style.phase, 9.2f)
        val h = rect.height()
        val random = Random(0x5F21)
        repeat(70) { index ->
            val baseX = rect.left + random.nextFloat() * rect.width()
            val baseY = rect.top + random.nextFloat() * h
            val radius = 0.9f + random.nextFloat() * 2.4f
            val speed = 0.40f + random.nextFloat() * 0.85f
            val drift = (sin((progress * (PI * 2.0)) + index * 0.41) * (2.5 + random.nextFloat() * 4.0)).toFloat()
            val y = rect.top + (((baseY - rect.top) + h * 0.46f * progress * speed) % (h + 26f)) - 13f
            val alpha = (((if (style.isDark) 0.11f else 0.08f) + radius * 0.018f) * 255f).toInt()
            canvas.drawCircle(baseX + drift, y, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = withAlpha(Color.rgb(247, 251, 255), alpha)
            })
        }
    }

    private fun drawMeteors(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val progress = texturePhase(style.phase, 8.2f)
        val random = Random(0x5A31)
        repeat(24) {
            val x = rect.left + random.nextFloat() * rect.width()
            val y = rect.top + random.nextFloat() * rect.height() * 0.84f
            val radius = 0.6f + random.nextFloat() * 1.1f
            canvas.drawCircle(x, y, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = tone(style, if (style.isDark) 31 else 20)
            })
        }
        val meteor = Random(0x2F57)
        repeat(4) {
            val x = rect.left + rect.width() * (0.02f + meteor.nextFloat() * 0.68f) + rect.width() * 0.34f * progress
            val y = rect.top + rect.height() * (0.03f + meteor.nextFloat() * 0.44f) + rect.height() * 0.30f * progress
            val length = min(rect.width(), rect.height()) * (0.12f + meteor.nextFloat() * 0.08f)
            val angle = 0.72 + meteor.nextDouble() * 0.12
            val tx = x - (cos(angle) * length).toFloat()
            val ty = y - (sin(angle) * length).toFloat()
            canvas.drawLine(tx, ty, x, y, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                strokeCap = Paint.Cap.ROUND
                strokeWidth = 1.1f + meteor.nextFloat() * 0.35f
                color = tone(style, if (style.isDark) 46 else 31)
            })
            canvas.drawCircle(x, y, 1.5f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = tone(style, if (style.isDark) 72 else 43)
            })
        }
    }

    private fun drawGalaxy(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val progress = texturePhase(style.phase, 8.2f)
        val random = Random(0x51A7)
        val points = ArrayList<Pair<Float, Float>>(30)
        repeat(30) {
            val yRatio = random.nextDouble().pow(0.72).toFloat()
            points += Pair(
                rect.left + random.nextFloat() * rect.width(),
                rect.top + yRatio * rect.height(),
            )
        }
        val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.style = Paint.Style.STROKE
            strokeWidth = 0.55f
            color = tone(style, if (style.isDark) 19 else 13)
        }
        var i = 0
        while (i + 1 < points.size) {
            val a = points[i]
            val b = points[i + 1]
            val maxDistance = rect.width() * 0.375f
            val dx = a.first - b.first
            val dy = a.second - b.second
            if (dx * dx + dy * dy < maxDistance * maxDistance) {
                canvas.drawLine(a.first, a.second, b.first, b.second, linePaint)
            }
            i += 3
        }
        points.forEachIndexed { index, point ->
            val pulse = 0.82f + (sin(progress * (PI * 2.0) + index * 0.81) * 0.18).toFloat()
            val radius = if (index % 7 == 0) 1.65f else 0.85f + (index % 3) * 0.18f
            canvas.drawCircle(point.first, point.second, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = tone(style, ((if (style.isDark) 45f else 31f) * pulse).toInt())
            })
        }
    }

    private fun drawHearts(canvas: Canvas, rect: RectF, style: LumaGlassStyle) {
        val random = Random(0x7E41)
        repeat(15) {
            val cx = rect.left + rect.width() * (0.08f + random.nextFloat() * 0.84f)
            val cy = rect.top + rect.height() * (0.10f + random.nextFloat() * 0.80f)
            val size = 6f + random.nextFloat() * 7f
            canvas.drawPath(heartPath(cx, cy, size), Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.style = Paint.Style.STROKE
                strokeWidth = 0.9f
                color = tone(style, if (style.isDark) 28 else 18)
            })
        }
    }

    private fun heartPath(x: Float, y: Float, size: Float): Path = Path().apply {
        moveTo(x, y + size * 0.34f)
        cubicTo(x - size * 0.80f, y - size * 0.18f, x - size * 0.82f, y - size * 0.86f, x, y - size * 0.28f)
        cubicTo(x + size * 0.82f, y - size * 0.86f, x + size * 0.80f, y - size * 0.18f, x, y + size * 0.34f)
        close()
    }

    private fun texturePhase(phase: Float, cycleSeconds: Float): Float =
        normalize(phase * (36f / cycleSeconds))

    private fun normalize(value: Float): Float {
        var result = value % 1f
        if (result < 0f) result += 1f
        return result
    }

    private fun tone(style: LumaGlassStyle, alpha: Int): Int =
        if (style.isDark) Color.argb(alpha.coerceIn(0, 255), 255, 255, 255)
        else Color.argb(alpha.coerceIn(0, 255), 0, 0, 0)

    private fun withAlpha(color: Int, alpha: Int): Int = Color.argb(
        alpha.coerceIn(0, 255),
        Color.red(color),
        Color.green(color),
        Color.blue(color),
    )

    private fun lerp(a: Float, b: Float, t: Float): Float = a + ((b - a) * t)
}
