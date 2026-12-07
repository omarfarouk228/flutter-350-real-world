# Flutter 3.50 migration checklist

Tested on a production app migrated from Flutter 3.41.6 to 3.50.1.
Items marked **(hit)** actually happened during that migration.

## Before you start

- [ ] Create a `migration-3.50` branch, CI green before starting
- [ ] List affected imports: `grep -rlE "package:flutter/(material|cupertino).dart" lib test`
- [ ] **(hit)** Check `analysis_options.yaml` for `deprecated_member_use: ignore`.
      If it is there, remove it for the migration: otherwise `flutter analyze` reports
      "No issues found!" and you will not see a single deprecation.
- [ ] Check dependencies: `flutter pub outdated`

## Upgrade

- [ ] Upgrade to 3.50.1 (not 3.50.0 for a production app): `flutter upgrade`
- [ ] **(hit)** Add the new package: `flutter pub add material_ui`
      (`dart fix` proposes nothing until `material_ui` is a dependency)
- [ ] Preview: `dart fix --dry-run --code=migrate_design_widgets`
- [ ] **(hit)** Migrate imports: `dart fix --apply --code=migrate_design_widgets`
- [ ] Review `git diff --stat`

## Fix what `dart fix` does not

- [ ] **(hit)** `GlobalMaterialLocalizations` becomes ambiguous if you still import
      `package:flutter_localizations/flutter_localizations.dart`: `material_ui` already exports it,
      so remove that import
- [ ] **(hit)** Run `flutter test` or a build, not just `flutter analyze`: packages that extend
      `IconData` (now a `final` class since Flutter 3.44) only fail at compile time.
      Example: `phosphor_flutter` 2.1.0, see [`phosphor-patch/`](phosphor-patch/)
- [ ] `DropdownButtonFormField`: replace `onChanged: null` with `enabled: false`
- [ ] Replace `ignoringSemantics` on `IgnorePointer` / `AbsorbPointer` (removed)

## Platforms

- [ ] Android: test every deep link and intent in a release build
- [ ] Android: stop passing `--dart-flags` through Intent extras
- [ ] Android: check Java 17 and plugin compatibility with Built-in Kotlin
- [ ] iOS: re-enable Swift Package Manager (CocoaPods trunk goes read-only in December 2026)
- [ ] Web: search for `dart:html`, `dart:js`, `package:js` imports and test with `--no-deprecated-js-interop`
- [ ] Desktop multi-window: `RegularWindow` becomes `Window`, `sizedToContent` becomes `shrinkWrap`

## Finish

- [ ] Run tests, then release builds on real Android and iOS devices
- [ ] Put `deprecated_member_use` back to its previous level if you need to
