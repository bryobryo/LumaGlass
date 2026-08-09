# Contributing

LumaGlass is intentionally small. Contributions are most useful when they preserve that property.

## Priorities

1. predictable performance on Android;
2. readable rendering code;
3. deterministic animation where practical;
4. restrained optical effects;
5. small public API surface.

## Before opening a pull request

For Flutter changes:

```bash
flutter pub get
flutter analyze
flutter test
```

If you modify the example, run it on at least one physical Android device when possible.

For rendering changes, describe the expected visual difference and any performance impact. Screenshots or short recordings are welcome.

## New effects

A new atmosphere effect should not require heavy full-screen blur or per-frame random object creation. Prefer seeded layouts, transforms and a small number of paint operations.

## Public API changes

Avoid exposing every painter constant as a top-level setting. The package should provide useful high-level controls and keep implementation details internal until a real use case justifies them.
