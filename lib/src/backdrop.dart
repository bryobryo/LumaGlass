import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'config.dart';
import 'palette.dart';

/// Full-screen ambient background intended to sit behind [LumaGlassSurface].
///
/// The implementation uses one deterministic animation phase for the ambient
/// lights and all optional textures. This makes the scene cheap to animate and
/// also makes it possible to reproduce a frozen frame in a bitmap renderer.
class LumaGlassBackdrop extends StatefulWidget {
  const LumaGlassBackdrop({
    super.key,
    required this.child,
    this.mode = LumaGlassBackdropMode.flow,
    this.texture = LumaGlassTexture.none,
    this.palette = LumaGlassPalette.midnight,
    this.brightness = Brightness.dark,
    this.motionDuration = const Duration(seconds: 36),
    this.staticPhase = 0.18,
    this.onPhaseChanged,
  });

  final Widget child;
  final LumaGlassBackdropMode mode;
  final LumaGlassTexture texture;
  final LumaGlassPalette palette;
  final Brightness brightness;
  final Duration motionDuration;

  /// Deterministic frame used by [LumaGlassBackdropMode.static].
  final double staticPhase;

  /// Reports the normalized shared scene phase, useful for export renderers.
  final ValueChanged<double>? onPhaseChanged;

  @override
  State<LumaGlassBackdrop> createState() => _LumaGlassBackdropState();
}

class _LumaGlassBackdropState extends State<LumaGlassBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  bool get _motionEnabled => widget.mode != LumaGlassBackdropMode.static;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: widget.motionDuration,
    )..addListener(_publishPhase);
    _syncMotion();
    _publishPhase();
  }

  @override
  void didUpdateWidget(covariant LumaGlassBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motionDuration != widget.motionDuration) {
      _motion.duration = widget.motionDuration;
    }
    if (oldWidget.mode != widget.mode ||
        oldWidget.staticPhase != widget.staticPhase ||
        oldWidget.motionDuration != widget.motionDuration) {
      _syncMotion();
    }
  }

  double get _safeStaticPhase {
    var value = widget.staticPhase % 1.0;
    if (value < 0) value += 1.0;
    return value;
  }

  void _syncMotion() {
    if (_motionEnabled) {
      if (!_motion.isAnimating) _motion.repeat();
    } else {
      _motion.stop();
      _motion.value = _safeStaticPhase;
    }
  }

  void _publishPhase() => widget.onPhaseChanged?.call(_motion.value);

  @override
  void dispose() {
    _motion.removeListener(_publishPhase);
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.brightness == Brightness.dark;
    final snow = widget.texture == LumaGlassTexture.snowflakes;
    final baseTop = snow
        ? (isDark ? const Color(0xFF081321) : const Color(0xFFD7EBF5))
        : (isDark ? const Color(0xFF121A2D) : const Color(0xFFEAF2F8));
    final baseBottom = snow
        ? (isDark ? const Color(0xFF040A12) : const Color(0xFFC9D7D9))
        : (isDark ? const Color(0xFF0B111E) : const Color(0xFFDCE7EE));

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [baseTop, baseBottom],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: _AmbientLightField(
              animation: _motion,
              palette: widget.palette,
              isDark: isDark,
              interior: widget.mode == LumaGlassBackdropMode.aurora,
            ),
          ),
        ),
        if (widget.texture != LumaGlassTexture.none)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _motion,
                  builder: (context, _) => CustomPaint(
                    painter: _AtmospherePainter(
                      texture: widget.texture,
                      isDark: isDark,
                      phase: _motion.value,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}

class _AmbientLightField extends StatelessWidget {
  const _AmbientLightField({
    required this.animation,
    required this.palette,
    required this.isDark,
    required this.interior,
  });

  final Animation<double> animation;
  final LumaGlassPalette palette;
  final bool isDark;
  final bool interior;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.isEmpty) return const SizedBox.shrink();

        final orbSize = math.max(
          430.0,
          math.min(600.0, size.shortestSide * 1.28),
        );
        final radiusX = interior
            ? math.max(56.0, size.width * 0.30)
            : (size.width / 2) + (orbSize * 0.22);
        final radiusY = interior
            ? math.max(120.0, size.height * 0.30)
            : (size.height / 2) + (orbSize * 0.12);

        final primaryOrb = RepaintBoundary(
          child: _AmbientOrb(
            color: palette.primary,
            opacity: isDark ? 0.50 : 0.33,
          ),
        );
        final secondaryOrb = RepaintBoundary(
          child: _AmbientOrb(
            color: palette.secondary,
            opacity: isDark ? 0.43 : 0.29,
          ),
        );
        final tertiaryOrb = RepaintBoundary(
          child: _AmbientOrb(
            color: palette.tertiary,
            opacity: isDark ? 0.46 : 0.27,
          ),
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final baseAngle = animation.value * math.pi * 2;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                _OrbitingAmbientOrb(
                  viewport: size,
                  orbSize: orbSize,
                  radiusX: radiusX,
                  radiusY: radiusY,
                  angle: baseAngle + 0.10,
                  breathing: 0.028,
                  organicShape: interior,
                  shapeX: 1.30,
                  shapeY: 0.82,
                  shapePhase: 0.35,
                  rotationBase: -0.30,
                  child: primaryOrb,
                ),
                _OrbitingAmbientOrb(
                  viewport: size,
                  orbSize: orbSize * 0.98,
                  radiusX: radiusX * 1.02,
                  radiusY: radiusY * 0.99,
                  angle: baseAngle + ((math.pi * 2) / 3) + 0.18,
                  breathing: 0.024,
                  organicShape: interior,
                  shapeX: 0.84,
                  shapeY: 1.26,
                  shapePhase: 2.10,
                  rotationBase: 0.42,
                  child: secondaryOrb,
                ),
                _OrbitingAmbientOrb(
                  viewport: size,
                  orbSize: orbSize * 1.07,
                  radiusX: radiusX * 0.98,
                  radiusY: radiusY * 1.02,
                  angle: baseAngle + ((math.pi * 4) / 3) - 0.10,
                  breathing: 0.032,
                  organicShape: interior,
                  shapeX: 1.38,
                  shapeY: 0.74,
                  shapePhase: 4.30,
                  rotationBase: -0.62,
                  child: tertiaryOrb,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _OrbitingAmbientOrb extends StatelessWidget {
  const _OrbitingAmbientOrb({
    required this.viewport,
    required this.orbSize,
    required this.radiusX,
    required this.radiusY,
    required this.angle,
    required this.breathing,
    required this.organicShape,
    required this.shapeX,
    required this.shapeY,
    required this.shapePhase,
    required this.rotationBase,
    required this.child,
  });

  final Size viewport;
  final double orbSize;
  final double radiusX;
  final double radiusY;
  final double angle;
  final double breathing;
  final bool organicShape;
  final double shapeX;
  final double shapeY;
  final double shapePhase;
  final double rotationBase;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final centre = Offset(
      (viewport.width / 2) + (math.cos(angle) * radiusX),
      (viewport.height / 2) + (math.sin(angle) * radiusY),
    );
    final scale = 1.0 + math.sin((angle * 2) + 0.6) * breathing;
    final shapePulseX = organicShape
        ? 1.0 + math.sin((angle * 2) + shapePhase) * 0.075
        : 1.0;
    final shapePulseY = organicShape
        ? 1.0 + math.cos((angle * 3) + shapePhase) * 0.065
        : 1.0;
    final rotation = organicShape
        ? rotationBase + math.sin(angle + shapePhase) * 0.18
        : 0.0;

    return Positioned(
      left: centre.dx - (orbSize / 2),
      top: centre.dy - (orbSize / 2),
      width: orbSize,
      height: orbSize,
      child: Transform.rotate(
        angle: rotation,
        child: Transform.scale(
          scaleX: scale * shapeX * shapePulseX,
          scaleY: scale * shapeY * shapePulseY,
          child: child,
        ),
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            lumaWithOpacity(color, opacity),
            lumaWithOpacity(color, opacity * 0.42),
            Colors.transparent,
          ],
          stops: const [0.0, 0.46, 1.0],
        ),
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  const _AtmospherePainter({
    required this.texture,
    required this.isDark,
    required this.phase,
  });

  final LumaGlassTexture texture;
  final bool isDark;
  final double phase;

  Color _tone(double opacity) =>
      lumaWithOpacity(isDark ? Colors.white : Colors.black, opacity);

  Color _color(Color color, double opacity) =>
      lumaWithOpacity(color, opacity);

  double _cycle(double seconds) {
    const ambientSeconds = 36.0;
    return (phase * (ambientSeconds / seconds)) % 1.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (texture) {
      case LumaGlassTexture.none:
        return;
      case LumaGlassTexture.rain:
        _paintRain(canvas, size, _cycle(4.2));
        break;
      case LumaGlassTexture.snowflakes:
        _paintSnow(canvas, size, _cycle(9.2));
        break;
      case LumaGlassTexture.meteors:
        _paintMeteors(canvas, size, _cycle(8.2));
        break;
      case LumaGlassTexture.galaxy:
        _paintGalaxy(canvas, size, _cycle(8.2));
        break;
      case LumaGlassTexture.hearts:
        _paintHearts(canvas, size);
        break;
    }
  }

  void _paintRain(Canvas canvas, Size size, double progress) {
    final rng = math.Random(0x4A21);
    final travel = size.height * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Faint persistent rain provides a readable static frame.
    for (var i = 0; i < 48; i++) {
      final baseX = rng.nextDouble() * (size.width + 40) - 20;
      final baseY = rng.nextDouble() * (size.height + 30) - 15;
      final speed = 0.58 + rng.nextDouble() * 0.66;
      final y = ((baseY + (travel * speed)) % (size.height + 48)) - 24;
      final length = size.shortestSide * (0.030 + rng.nextDouble() * 0.032);
      final dx = length * (0.14 + rng.nextDouble() * 0.08);
      final dy = length * (0.82 + rng.nextDouble() * 0.12);
      paint
        ..strokeWidth = 0.85 + rng.nextDouble() * 0.45
        ..color = _tone(isDark ? 0.085 : 0.055);
      canvas.drawLine(
        Offset(baseX, y),
        Offset(baseX - dx, y + dy),
        paint,
      );
    }

    // A smaller foreground set creates depth without simulating heavy rain.
    final foreground = math.Random(0x6D12);
    for (var i = 0; i < 24; i++) {
      final baseX = foreground.nextDouble() * (size.width + 60) - 30;
      final baseY = foreground.nextDouble() * size.height;
      final speed = 0.72 + foreground.nextDouble() * 0.62;
      final y = ((baseY + (travel * speed)) % (size.height + 52)) - 26;
      final length = size.shortestSide *
          (0.044 + foreground.nextDouble() * 0.030);
      final dx = length * (0.16 + foreground.nextDouble() * 0.07);
      final dy = length * (0.86 + foreground.nextDouble() * 0.08);
      paint
        ..strokeWidth = 1.0 + foreground.nextDouble() * 0.45
        ..color = _tone(isDark ? 0.15 : 0.095);
      canvas.drawLine(
        Offset(baseX, y),
        Offset(baseX - dx, y + dy),
        paint,
      );
    }
  }

  void _paintSnow(Canvas canvas, Size size, double progress) {
    final w = size.width;
    final h = size.height;

    // Very light bottom accumulation; intentionally no elliptical "snow bank".
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.70, w, h * 0.30),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.70),
          Offset(0, h),
          <Color>[
            Colors.transparent,
            _color(const Color(0xFFEAF3FF), isDark ? 0.045 : 0.030),
            _color(const Color(0xFFF6FAFF), isDark ? 0.085 : 0.055),
          ],
          const <double>[0.0, 0.58, 1.0],
        ),
    );

    final rng = math.Random(0x5F21);
    final fall = h * 0.46 * progress;
    for (var i = 0; i < 70; i++) {
      final baseX = rng.nextDouble() * w;
      final baseY = rng.nextDouble() * h;
      final radius = 0.9 + rng.nextDouble() * 2.4;
      final speed = 0.40 + rng.nextDouble() * 0.85;
      final drift = math.sin((progress * math.pi * 2) + (i * 0.41)) *
          (2.5 + rng.nextDouble() * 4.0);
      final y = ((baseY + (fall * speed)) % (h + 26)) - 13;
      final opacity = (isDark ? 0.11 : 0.08) + (radius * 0.018);
      canvas.drawCircle(
        Offset(baseX + drift, y),
        radius,
        Paint()..color = _color(const Color(0xFFF7FBFF), opacity),
      );
    }

    final nearRng = math.Random(0x7319);
    for (var i = 0; i < 18; i++) {
      final baseX = nearRng.nextDouble() * w;
      final baseY = nearRng.nextDouble() * h;
      final radius = 2.0 + nearRng.nextDouble() * 3.6;
      final speed = 0.28 + nearRng.nextDouble() * 0.42;
      final sway = math.cos((progress * math.pi * 2) + (i * 0.53)) *
          (4.0 + nearRng.nextDouble() * 6.0);
      final y = ((baseY + (h * 0.34 * progress * speed)) % (h + 32)) - 16;
      canvas.drawCircle(
        Offset(baseX + sway, y),
        radius,
        Paint()..color = _color(Colors.white, isDark ? 0.10 : 0.06),
      );
    }
  }

  void _paintMeteors(Canvas canvas, Size size, double progress) {
    final rng = math.Random(0x5A31);
    for (var i = 0; i < 24; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.84;
      final radius = 0.6 + rng.nextDouble() * 1.1;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = _tone(isDark ? 0.12 : 0.08),
      );
    }

    // Four deterministic meteors move from upper-left toward lower-right.
    final meteorRng = math.Random(0x2F57);
    for (var i = 0; i < 4; i++) {
      final startX = size.width * (0.02 + meteorRng.nextDouble() * 0.68);
      final laneY = size.height * (0.03 + meteorRng.nextDouble() * 0.44);
      final travelX = size.width * 0.34 * progress;
      final travelY = size.height * 0.30 * progress;
      final head = Offset(startX + travelX, laneY + travelY);
      final length = size.shortestSide *
          (0.12 + meteorRng.nextDouble() * 0.08);
      final angle = 0.72 + meteorRng.nextDouble() * 0.12;
      final tail = Offset(
        head.dx - math.cos(angle) * length,
        head.dy - math.sin(angle) * length,
      );
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 1.1 + meteorRng.nextDouble() * 0.35
          ..strokeCap = StrokeCap.round
          ..color = _tone(isDark ? 0.18 : 0.12),
      );
      canvas.drawCircle(
        head,
        1.4 + meteorRng.nextDouble() * 0.5,
        Paint()..color = _tone(isDark ? 0.28 : 0.17),
      );
    }
  }

  void _paintGalaxy(Canvas canvas, Size size, double progress) {
    final rng = math.Random(0x51A7);
    final points = <Offset>[];
    final strengths = <double>[];
    for (var i = 0; i < 30; i++) {
      final yRatio = math.pow(rng.nextDouble(), 0.72).toDouble();
      points.add(Offset(rng.nextDouble() * size.width, yRatio * size.height));
      strengths.add(0.80 + ((i % 5) * 0.05));
    }

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..color = _tone(isDark ? 0.076 : 0.052);
    for (var i = 0; i + 1 < points.length; i += 3) {
      final a = points[i];
      final b = points[i + 1];
      if ((a - b).distance < 150) canvas.drawLine(a, b, linePaint);
      if (i + 2 < points.length) {
        final c = points[i + 2];
        if ((b - c).distance < 150) canvas.drawLine(b, c, linePaint);
      }
    }

    for (var i = 0; i < points.length; i++) {
      final strength = strengths[i] * strengths[i];
      final pulse = 0.82 +
          (math.sin((progress * math.pi * 2) + i * 0.81) * 0.18);
      final radius = i % 7 == 0 ? 1.65 : 0.85 + (i % 3) * 0.18;
      canvas.drawCircle(
        points[i],
        radius,
        Paint()
          ..color = _tone((isDark ? 0.175 : 0.120) * strength * pulse),
      );
      if (i % 9 == 0) {
        final reach = 3.5 + pulse * 1.2;
        final flare = Paint()
          ..color = _tone((isDark ? 0.125 : 0.085) * strength * pulse)
          ..strokeWidth = 0.55;
        canvas.drawLine(
          points[i] - Offset(reach, 0),
          points[i] + Offset(reach, 0),
          flare,
        );
        canvas.drawLine(
          points[i] - Offset(0, reach),
          points[i] + Offset(0, reach),
          flare,
        );
      }
    }
  }

  void _paintHearts(Canvas canvas, Size size) {
    final rng = math.Random(0x7E41);
    for (var i = 0; i < 15; i++) {
      final center = Offset(
        size.width * (0.08 + rng.nextDouble() * 0.84),
        size.height * (0.10 + rng.nextDouble() * 0.80),
      );
      final heartSize = 6.0 + rng.nextDouble() * 7.0;
      canvas.drawPath(
        _heartPath(center, heartSize),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = _tone(isDark ? 0.11 : 0.07),
      );
    }
  }

  Path _heartPath(Offset center, double size) {
    final x = center.dx;
    final y = center.dy;
    return Path()
      ..moveTo(x, y + size * 0.34)
      ..cubicTo(
        x - size * 0.80,
        y - size * 0.18,
        x - size * 0.82,
        y - size * 0.86,
        x,
        y - size * 0.28,
      )
      ..cubicTo(
        x + size * 0.82,
        y - size * 0.86,
        x + size * 0.80,
        y - size * 0.18,
        x,
        y + size * 0.34,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) =>
      oldDelegate.texture != texture ||
      oldDelegate.isDark != isDark ||
      oldDelegate.phase != phase;
}
