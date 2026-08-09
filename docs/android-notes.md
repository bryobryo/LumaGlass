# Android notes

## Flutter live rendering

The primary implementation is Flutter because `BackdropFilter`, gradients, clipping and transforms provide a compact way to express the visual model while keeping the project portable.

The code is tuned for an Android-style full-screen application where the background remains visible behind cards and controls.

## Native Canvas renderer

The `android-renderer/` folder is a static reference renderer built on `android.graphics.Canvas`.

It is useful when the app needs to reproduce the same visual language in a generated bitmap, export image or thumbnail without rendering a Flutter widget tree.

### Limitation: no true backdrop blur

`Canvas` alone does not automatically give a static rectangle knowledge of the content behind it in the way Flutter's live `BackdropFilter` does.

For exports, the practical pipeline is:

1. render the background/content bitmap;
2. blur the intended region if required;
3. composite that region back into the output;
4. call `drawGlassChrome(...)` to add fill and optical rims.

## Compose port

The current repository does not claim to be a Jetpack Compose library.

A future Compose port can reuse the same model:

- blur/background capture strategy appropriate to the supported Android version;
- clarity-to-fill mapping;
- outer shadow outside the clip;
- three thin rim rings;
- three transformed radial-gradient ambient lights;
- deterministic shared animation phase.

The `android-renderer` code is intentionally readable so it can act as a bridge when implementing those pieces natively.
