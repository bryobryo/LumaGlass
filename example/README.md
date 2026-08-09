# Playground example

This folder intentionally keeps only the portable Flutter source and pubspec so the repository stays small.

If platform folders are not present yet, run once:

```bash
cd example
flutter create --platforms=android .
flutter pub get
flutter run
```

The example is designed for a dark Android screen where the moving background remains visible behind the glass surfaces.
