# Android Canvas reference renderer

This folder contains a small native Android `Canvas` implementation of the same visual language used by the Flutter package.

It is intentionally a **reference renderer**, not a full Android UI library:

- `drawBackdrop(...)` reproduces the ambient light field and optional atmosphere textures for exported bitmaps or generated images.
- `drawGlassChrome(...)` draws the translucent fill and narrow optical rims of a glass surface.
- It does **not** implement true live backdrop blur. For bitmap export, blur/composite the background first, then draw the glass chrome over it.

The code depends only on the Android graphics APIs and can be copied into an Android project or used as a starting point for a Compose port.
