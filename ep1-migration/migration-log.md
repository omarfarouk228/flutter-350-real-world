# Migration log: Flutter 3.41.6 → 3.50.1

Real production app: a driving-school app (theory lessons, mock exams, lesson booking).
Clean architecture, Cubit, Dio, go_router. 105 Dart files in `lib/`.
Machine: MacBook, macOS 14. Date: December 7, 2026.

## 0. Starting point (Flutter 3.41.6)

```console
$ grep -rlE "package:flutter/(material|cupertino).dart" lib | wc -l
      64
$ flutter analyze
No issues found! (ran in 8.3s)
```

64 of 105 files import `material.dart` (65 with the test folder). No `cupertino.dart`.

## 1. Upgrade to 3.50.1

```console
$ flutter --version
Flutter 3.50.1 • channel stable
Tools • Dart 3.14.0
$ flutter pub get        # 3.3 s, 12 dependencies changed
$ flutter analyze
No issues found! (ran in 4.6s)
$ dart fix --dry-run
Nothing to fix!
```

**Trap #1.** Nothing to fix? `material.dart` is deprecated since 3.47.
The project's `analysis_options.yaml` contained:

```yaml
analyzer:
  errors:
    deprecated_member_use: ignore
```

Common in production apps to silence noise from older upgrades. It also hides this migration.

## 2. Unmask the deprecations

After removing that rule and adding the new package:

```console
$ flutter pub add material_ui
+ material_ui 1.12.0
$ flutter analyze
66 issues found.
```

- 65 × `'package:flutter/material.dart' is deprecated` (64 in `lib/`, 1 in `test/`)
- 1 × `'GlobalMaterialLocalizations' is deprecated`

## 3. dart fix

```console
$ time dart fix --apply --code=migrate_design_widgets
65 fixes made in 65 files.
real 13.05
$ git diff --stat
 65 files changed, 65 insertions(+), 65 deletions(-)
```

## 4. What dart fix did not do

### 4.1 Ambiguous import

```console
error • The name 'GlobalMaterialLocalizations' is defined in the libraries
'package:flutter_localizations/...' and 'package:material_ui/...' • lib/app.dart:114:35 • ambiguous_import
```

Fix: `material_ui` already exports `GlobalMaterialLocalizations`. The
`flutter_localizations` import is no longer needed: delete one line.

### 4.2 A third-party package that no longer compiles

`flutter analyze`: **No issues found!** But `flutter test`:

```console
phosphor_flutter-2.1.0/lib/src/phosphor_icon_data.dart:5:32: Error:
The class 'IconData' can't be extended outside of its library because it's a final class.
```

**Trap #2.** `IconData` is a `final` class since Flutter 3.44. `phosphor_flutter` 2.1.0
(last release May 2024) extends it. Several fix PRs are open upstream, none merged.
The app uses it in 38 files (166 icons).

Fix chosen: a local, reviewed patch of the package (icons become plain `IconData`,
public API unchanged), wired with `dependency_overrides`. Zero change in the app's 38 files.
See [`phosphor-patch/`](phosphor-patch/).

```console
$ flutter analyze
No issues found!
$ flutter test
00:05 +17: All tests passed!
```

## 5. Android release build

_Pending._

## Summary

| | |
|---|---|
| Files fixed automatically by `dart fix` | 65 |
| `dart fix` duration | 13 s |
| Files fixed by hand | 1 (`lib/app.dart`, one line removed) |
| Third-party packages broken | 1 (`phosphor_flutter`) |
| Remaining warnings | 0 |
| Tests | 17/17 passing |
