# Rendering model

LumaGlass is not a physically accurate optical simulation. It is a layered visual approximation designed to be readable, inexpensive and tunable.

## 1. Backdrop blur

The Flutter surface begins with `BackdropFilter` and `ImageFilter.blur`.

Clarity controls the blur sigma approximately as a linear interpolation from 30 down to 0:

```text
clarity 0   -> sigma ~30
clarity 50  -> sigma ~15
clarity 100 -> sigma ~0
```

The blurred layer is clipped to the rounded surface.

## 2. Translucent fill

The white fill becomes much lighter as clarity increases. The current implementation uses a squared fade curve rather than a linear one:

```text
fade = 1 - clarity
fill ~ baseAlpha * fade²
```

The squared curve makes the high-clarity end stay visually cleaner instead of retaining a milky veil.

## 3. Depth outside the clip

The drop shadows are drawn by the outer `DecoratedBox`, not inside `ClipRRect`.

This detail matters. If the shadow is clipped together with the glass interior, the surface appears visually flattened against the moving background.

## 4. Optical rim stack

The glass edge is formed from three rings.

### Directional outer rim

A thin linear gradient runs from upper-left to lower-right. It mixes white and the selected accent color.

Purpose: establish a readable light direction without illuminating the center.

### Refractive sweep ring

A second sub-pixel `SweepGradient` alternates subtle bright, accent and dark segments around the perimeter.

Purpose: make the edge feel slightly swollen or lens-like.

### Inner transmission rim

A final narrow gradient places a slightly brighter upper/left edge and a darker lower/right edge.

Purpose: imply material thickness rather than a flat border.

Together the three rings remain roughly within 2–2.5 logical pixels from the edge.

## 5. Ambient light field

The backdrop uses three radial-gradient orbs about 120 degrees apart.

Flow mode sends the centers around an ellipse outside the viewport. Aurora mode pulls the orbit inside and adds:

- different width/height ratios;
- slightly different base rotation;
- slow shape breathing;
- small rotation sway.

The organic appearance comes primarily from transforms, not from complex per-frame path generation.

## 6. Shared deterministic phase

LumaGlass drives the full scene from one normalized phase in the range `[0, 1)`.

The optional textures derive their own apparent cycle lengths from that phase. This gives two useful properties:

1. Static mode can always freeze to a deterministic frame.
2. A native export renderer can reproduce approximately the same visual state if it receives the same phase.

## 7. What this model deliberately does not simulate

LumaGlass does not attempt to implement:

- physical refraction through arbitrary scene geometry;
- chromatic aberration derived from a real optical model;
- real-time distortion of content behind the surface;
- realistic rain, snow or aurora physics;
- per-pixel ray tracing.

Those can be interesting experiments, but they belong in a different performance envelope.
