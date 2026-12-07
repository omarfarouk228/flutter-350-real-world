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

## Android toolchain

- [ ] **(hit)** Gradle wrapper to 9.5.0 (build fails below 9.3.1): `android/gradle/wrapper/gradle-wrapper.properties`
- [ ] **(hit)** Android Gradle Plugin to 9.3.1 and Kotlin Gradle Plugin to 2.4.20: `android/settings.gradle.kts`
- [ ] **(hit)** Java 17 in `compileOptions`, and replace `kotlinOptions { jvmTarget = ... }`
      with `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }` (rejected with Kotlin 2.4)
- [ ] `ndkVersion = flutter.ndkVersion` instead of a hard-coded NDK
- [ ] minSdk 24 recommended (23 still builds)
- [ ] **(hit)** Keep the `android.builtInKotlin=false` / `android.newDsl=false` lines the Flutter
      migrator adds to `gradle.properties`, and plan the Built-in Kotlin migration separately
- [ ] **(hit)** A plugin fails with "Inconsistent JVM-target compatibility": upgrade **that plugin only**
      (`flutter pub upgrade <plugin>`). Example: `file_picker` 10.2.1 → 10.3.10
- [ ] **(hit)** Avoid a global `flutter pub upgrade` in the same branch: it can pull a transitive
      dependency that breaks another package (here `html` 0.15.7 broke `flutter_html` 3.0.0)

## Platforms

- [ ] Android: test every deep link and intent in a release build
- [ ] Android: stop passing `--dart-flags` through Intent extras
- [ ] iOS: re-enable Swift Package Manager (CocoaPods trunk goes read-only in December 2026)
- [ ] Web: search for `dart:html`, `dart:js`, `package:js` imports and test with `--no-deprecated-js-interop`
- [ ] Desktop multi-window: `RegularWindow` becomes `Window`, `sizedToContent` becomes `shrinkWrap`

## Finish

- [ ] Run tests, then release builds on real Android and iOS devices
- [ ] **(hit)** Testing a debug-signed build on a phone that has your production app? Android refuses
      the update (different signature). Give the test build its own `applicationId` and label
      instead of uninstalling the production app
- [ ] Put `deprecated_member_use` back to its previous level if you need to
