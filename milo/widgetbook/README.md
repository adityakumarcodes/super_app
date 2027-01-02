# Milo Widgetbook

This is the standalone Widgetbook application for Milo. Its catalog and
Widgetbook-specific sample data live in `lib/`; production screens and shared
components are imported from the sibling Milo app through the local `milo`
dependency.

## Run

From the repository root:

```bash
cd milo/widgetbook
flutter pub get
flutter run -d chrome
```

Run the catalog checks from the same directory:

```bash
flutter analyze
flutter test
```

## Catalog organization

- `lib/categories/` contains foundations, shared widget stories, feature
  components, and full-screen mobile previews.
- `lib/sample_data.dart` contains reusable sample values and non-network
  repository doubles.
- `lib/main.dart` is the dedicated Widgetbook entry point; the Milo app entry
  point remains `../lib/main.dart`.

Add or update a screen story in `lib/categories/screens_folder.dart` and use
sample state rather than live services or device data. Wrap screen previews in
`MobileScreenCanvas` so the preview has a Material app, theme, and
`MaterialLocalizations`.
