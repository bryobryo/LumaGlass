import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'palette.dart';

/// A reusable liquid-glass-inspired surface.
///
/// The effect is intentionally built from a small number of layers:
/// backdrop blur, a clarity-dependent translucent fill, depth shadows outside
/// the clip, and three narrow optical rim rings. Keeping the optical treatment
/// near the edge helps the center remain readable and avoids the "glowing card"
/// look that broad gradients often create.
class LumaGlassSurface extends StatelessWidget {
  const LumaGlassSurface({
    super.key,
    required this.child,
    this.clarity = 55,
    this.radius = 28,
    this.padding = EdgeInsets.zero,
    this.blur = true,
    this.rimIntensity = 1.0,
    this.accent,
    this.brightness,
    this.showDepthShadow = true,
  });

  final Widget child;

  /// 0 is the milkier, blurrier end; 100 is almost optically clear.
  final int clarity;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool blur;
  final double rimIntensity;
  final Color? accent;
  final Brightness? brightness;
  final bool showDepthShadow;

  double _mix(double start, double end, double t) =>
      start + ((end - start) * t);

  @override
  Widget build(BuildContext context) {
    final resolvedBrightness = brightness ?? Theme.of(context).brightness;
    final isDark = resolvedBrightness == Brightness.dark;
    final t = clarity.clamp(0, 100) / 100.0;
    final sigma = _mix(30, 0, t);
    final fade = 1.0 - t;
    final fillAlpha = (isDark ? 0.285 : 0.46) * fade * fade;
    final depthAlpha = _mix(0.20, 0.095, t);
    final tightShadowAlpha = _mix(0.16, 0.075, t);
    final borderRadius = BorderRadius.circular(radius);
    final resolvedAccent = accent ?? Theme.of(context).colorScheme.primary;

    Widget interior = Stack(
      fit: StackFit.passthrough,
      children: [
        if (blur && clarity < 100 && sigma > 0.1)
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: const ColoredBox(color: Colors.transparent),
            ),
          ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: lumaWithOpacity(Colors.white, fillAlpha),
              borderRadius: borderRadius,
            ),
          ),
        ),
        Padding(padding: padding, child: child),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LumaGlassDepthPainter(
                radius: radius,
                isDark: isDark,
                accent: resolvedAccent,
                rimIntensity: rimIntensity,
                clarity: clarity,
              ),
            ),
          ),
        ),
      ],
    );

    interior = ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: interior,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showDepthShadow
            ? [
                BoxShadow(
                  color: lumaWithOpacity(Colors.black, depthAlpha),
                  blurRadius: 30,
                  spreadRadius: -13,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: lumaWithOpacity(Colors.black, tightShadowAlpha),
                  blurRadius: 10,
                  spreadRadius: -7,
                  offset: const Offset(0, 5),
                ),
              ]
            : const [],
      ),
      child: interior,
    );
  }
}

class _LumaGlassDepthPainter extends CustomPainter {
  const _LumaGlassDepthPainter({
    required this.radius,
    required this.isDark,
    required this.accent,
    required this.rimIntensity,
    required this.clarity,
  });

  final double radius;
  final bool isDark;
  final Color accent;
  final double rimIntensity;
  final int clarity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = clarity.clamp(0, 100) / 100.0;
    final rect = Offset.zero & size;
    final edgeAlpha = (_lerp(0.35, 0.275, t) * rimIntensity)
        .clamp(0.0, 1.0)
        .toDouble();

    // Directional outer rim.
    final outer = RRect.fromRectAndRadius(
      rect.deflate(0.52),
      Radius.circular(math.max(0.0, radius - 0.52)),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.04
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          <Color>[
            lumaWithOpacity(Colors.white, edgeAlpha),
            lumaWithOpacity(Colors.white, edgeAlpha * 0.72),
            lumaWithOpacity(accent, edgeAlpha * 0.46),
            lumaWithOpacity(Colors.white, edgeAlpha * 0.13),
          ],
          const <double>[0.0, 0.24, 0.58, 1.0],
        ),
    );

    // A second sub-pixel ring gives the edge a refractive/lens-like swell.
    final refractRect = rect.deflate(1.28);
    if (refractRect.width > 0 && refractRect.height > 0) {
      final refract = RRect.fromRectAndRadius(
        refractRect,
        Radius.circular(math.max(0.0, radius - 1.28)),
      );
      canvas.drawRRect(
        refract,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.72
          ..shader = SweepGradient(
            center: Alignment.center,
            colors: <Color>[
              lumaWithOpacity(Colors.white, 0.045 * rimIntensity),
              lumaWithOpacity(Colors.white, 0.19 * rimIntensity),
              lumaWithOpacity(accent, 0.095 * rimIntensity),
              Colors.transparent,
              lumaWithOpacity(Colors.black, 0.07 * rimIntensity),
              Colors.transparent,
              lumaWithOpacity(Colors.white, 0.12 * rimIntensity),
              lumaWithOpacity(Colors.white, 0.045 * rimIntensity),
            ],
            stops: const <double>[
              0.0,
              0.10,
              0.19,
              0.34,
              0.53,
              0.69,
              0.88,
              1.0,
            ],
          ).createShader(refractRect),
      );
    }

    // Inner transmission rim: slightly bright upper/left, darker lower/right.
    final innerRect = rect.deflate(1.88);
    if (innerRect.width > 0 && innerRect.height > 0) {
      final inner = RRect.fromRectAndRadius(
        innerRect,
        Radius.circular(math.max(0.0, radius - 1.88)),
      );
      canvas.drawRRect(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.56
          ..shader = ui.Gradient.linear(
            innerRect.topLeft,
            innerRect.bottomRight,
            <Color>[
              lumaWithOpacity(
                Colors.white,
                (isDark ? 0.145 : 0.20) * rimIntensity,
              ),
              Colors.transparent,
              lumaWithOpacity(
                Colors.black,
                (isDark ? 0.115 : 0.065) * rimIntensity,
              ),
            ],
            const <double>[0.0, 0.48, 1.0],
          ),
      );
    }
  }

  double _lerp(double start, double end, double t) =>
      start + ((end - start) * t);

  @override
  bool shouldRepaint(covariant _LumaGlassDepthPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.isDark != isDark ||
        oldDelegate.accent != accent ||
        oldDelegate.rimIntensity != rimIntensity ||
        oldDelegate.clarity != clarity;
  }
}

/// Convenience circular glass button built from [LumaGlassSurface].
class LumaGlassRoundButton extends StatelessWidget {
  const LumaGlassRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.clarity = 55,
    this.tooltip,
    this.accent,
    this.brightness,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final int clarity;
  final String? tooltip;
  final Color? accent;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox.square(
      dimension: 44,
      child: LumaGlassSurface(
        clarity: clarity,
        radius: 22,
        blur: false,
        padding: EdgeInsets.zero,
        accent: accent,
        brightness: brightness,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Center(child: Icon(icon, size: 22)),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
