# Performance notes

Glass UI is easy to make expensive because backdrop blur already has a meaningful raster/compositing cost. The rest of the scene should therefore stay disciplined.

## Preferred building blocks

LumaGlass favors:

- a very small number of large gradients;
- `Transform` for ambient movement and shape changes;
- `RepaintBoundary` around independently animated layers;
- deterministic positions instead of frame-random particles;
- thin edge painters rather than full-card animated lighting;
- low object churn in `CustomPainter.paint`.

## Avoid full-screen complexity on every frame

A visually impressive prototype can become unusable if each animation frame performs combinations such as:

- many sampled sine paths;
- dozens of blurred rays;
- broad `MaskFilter.blur` passes;
- repeated list/path allocation;
- multiple large full-screen painters under `BackdropFilter`.

The key lesson is that an effect does not need to be physically rich to look organic. Three radial gradients with good motion can be cheaper and more convincing than a large procedural field.

## Texture strategy

Rain, snowflakes and meteors use seeded deterministic layouts. The seed defines stable lanes/positions; the shared animation phase moves them.

That avoids changing the entire particle distribution every frame and also makes frozen/exported frames reproducible.

## Static mode

If the user disables motion, do not keep animation controllers ticking at zero visual amplitude. Freeze the phase and stop the controller.

## Profile on target hardware

The values in this repository were designed with Android in mind, but every app has a different widget tree, image load and blur budget.

Before shipping:

1. profile on a mid-range physical device;
2. watch raster and UI thread frame times;
3. test screens with several overlapping glass surfaces;
4. test scrolling while the backdrop animates;
5. reduce texture density before increasing blur complexity.
