# phosphor_flutter 2.1.0 patch for Flutter 3.44+

Since Flutter 3.44, `IconData` is a `final` class. `phosphor_flutter` 2.1.0 (latest on pub.dev)
extends it, so any app using it fails to compile:

```
Error: The class 'IconData' can't be extended outside of its library because it's a final class.
```

This script makes a patched local copy of the package:

- `PhosphorIconData`, `PhosphorFlatIconData`, `PhosphorDuotoneIconData` become type aliases of `IconData`
- every generated icon becomes a plain `IconData` with the same font, package and `matchTextDirection`
- duotone secondary layers are looked up from a table by the `PhosphorIcon` widget

Your app code does not change.

## Usage

```bash
flutter pub get   # puts phosphor_flutter 2.1.0 in the pub cache
python3 patch_phosphor.py ~/.pub-cache/hosted/pub.dev/phosphor_flutter-2.1.0 third_party/phosphor_flutter
```

`pubspec.yaml`:

```yaml
dependency_overrides:
  phosphor_flutter:
    path: third_party/phosphor_flutter
```

`analysis_options.yaml`: add `third_party/**` to `analyzer.exclude`.

Remove the override as soon as an official release supports Flutter 3.44+.
