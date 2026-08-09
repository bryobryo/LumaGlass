# LumaGlass

**Liquid-glass-inspired rendering for Flutter on Android, with a small native Android Canvas reference renderer.**

LumaGlass is a compact rendering template for developers who want translucent, depth-aware glass surfaces without turning an entire screen into a blur-heavy shader experiment. It focuses on a few reusable ideas:

- a real backdrop blur for live Flutter surfaces;
- a clarity-dependent translucent fill;
- narrow optical rims that suggest refraction and thickness;
- depth shadows kept outside the clipping region;
- a lightweight three-light ambient backdrop;
- optional low-cost atmosphere layers such as rain, snowflakes, meteors, galaxy lines and hearts;
- a deterministic shared animation phase that can be mirrored by an export renderer.

This repository is intentionally **not a complete app UI kit**. It is a rendering reference, reusable widget package and starting point for experimentation.

> LumaGlass is an independent implementation. It is not affiliated with or endorsed by Apple Inc. “Liquid glass” is used here only as a descriptive visual term.

## What is included

### Flutter package

The public API is intentionally small:

```dart
LumaGlassBackdrop(
  mode: LumaGlassBackdropMode.aurora,
  texture: LumaGlassTexture.snowflakes,
  palette: LumaGlassPalette.midnight,
  child: Scaffold(
    backgroundColor: Colors.transparent,
    body: ...,
  ),
)
```

Then place content inside a glass surface:

```dart
LumaGlassSurface(
  clarity: 55,
  radius: 28,
  padding: const EdgeInsets.all(20),
  child: const Text('Glass content'),
)
```

`clarity` ranges from `0` to `100`:

- `0` → milkier fill and stronger blur;
- `100` → nearly clear, with the rim/depth treatment retained.

### Ambient backdrop modes

- `static` — freezes the scene at a deterministic phase;
- `flow` — three soft lights orbit around the outside of the viewport;
- `aurora` — the same three-light system moves through the interior, with elliptical shape, rotation and slow breathing.

### Atmosphere textures

- `none`
- `rain`
- `snowflakes`
- `meteors`
- `galaxy`
- `hearts`

These are deliberately simple. They are atmosphere, not physics simulations.

### Native Android reference renderer

`android-renderer/` contains a small `Canvas` implementation for static rendering. It can reproduce:

- the ambient three-light background;
- Flow/Aurora positioning from a normalized phase;
- the optional textures;
- the translucent fill and three narrow glass rim rings.

It does **not** provide true live backdrop blur. Its purpose is bitmap export, generated images, thumbnails, and serving as a readable starting point for a future Compose port.

## Why the glass edge is narrow

A common glass implementation is roughly:

```text
blur + translucent white rectangle + bright border
```

That works, but it often reads as a frosted card rather than a thick optical material.

LumaGlass instead keeps most of the extra optical treatment within roughly the first 2–2.5 logical pixels of the edge:

1. directional outer rim;
2. thin sweep-gradient refractive ring;
3. inner transmission rim;
4. depth shadow outside the clip.

The center remains comparatively quiet. This preserves text contrast and prevents the entire card from looking illuminated.

See [docs/rendering-model.md](docs/rendering-model.md).

## Performance philosophy

The backdrop intentionally favors:

```text
few gradients
+ transforms
+ deterministic animation
+ RepaintBoundary
+ narrow edge effects
```

over:

```text
large full-screen blur painters
+ dozens of animated paths
+ per-frame random allocation
+ particle-heavy simulation
```

For the Aurora mode, the apparent organic movement comes from three radial-gradient orbs whose position, `scaleX`, `scaleY` and rotation change slowly. The implementation does not redraw a realistic aurora field every frame.

See [docs/performance.md](docs/performance.md).

## Repository layout

```text
LumaGlass/
├── lib/
│   ├── luma_glass.dart
│   └── src/
│       ├── backdrop.dart
│       ├── config.dart
│       ├── palette.dart
│       └── surface.dart
├── example/
│   └── lib/main.dart
├── android-renderer/
│   └── src/main/java/io/github/lumaglass/
├── docs/
├── CHANGELOG.md
├── CONTRIBUTING.md
└── LICENSE
```

## Running the example

The repository keeps the example source small and does not commit generated platform scaffolding. If `example/android/` does not exist yet:

```bash
cd example
flutter create --platforms=android .
flutter pub get
flutter run
```

The example exposes backdrop mode, texture, clarity, radius and palette controls.

## Using the package from a local checkout

```yaml
dependencies:
  luma_glass:
    path: ../LumaGlass
```

Then:

```dart
import 'package:luma_glass/luma_glass.dart';
```

## Current scope

`0.1.0` is a **reference-quality first release**, not a claim that the rendering model is finished or physically accurate.

The current focus is:

- readable code;
- good behavior on Android Flutter apps;
- predictable performance;
- easy experimentation;
- a clear path toward native Android/Compose ports.

Possible future work includes a Compose implementation, a reusable glass navigation bar, golden-image tests and a more formal renderer parity test suite.

## License

Apache License 2.0. See [LICENSE](LICENSE).
