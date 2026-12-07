# Flutter 3.50 in real conditions

Flutter 3.50, tested from Lomé (Togo), on real hardware and real networks.

A three-episode series (TikTok, LinkedIn and blog) that puts the headline features of
Flutter 3.50 in front of production code, entry-level phones and West African mobile networks.

| # | Episode | Folder | Status |
|---|---|---|---|
| 1 | I migrated a real production app to Flutter 3.50 | [`ep1-migration/`](ep1-migration/) | In progress |
| 2 | I deleted my platform channel with JNIgen | [`ep2-jnigen-carrier/`](ep2-jnigen-carrier/) | Coming soon |
| 3 | Flutter Web in Wasm on a 50,000 FCFA phone | [`ep3-wasm-bench/`](ep3-wasm-bench/) | Coming soon |

## Episode 1 at a glance

Real app: a driving-school app in production (105 Dart files), from Flutter 3.41.6 to 3.50.1.

- `flutter analyze` said **"No issues found!"** on 3.50.1, because the project ignored `deprecated_member_use`.
- With that rule back on: **66 deprecations** (65 `material.dart` imports, 1 `GlobalMaterialLocalizations`).
- `dart fix --apply --code=migrate_design_widgets` fixed **65 files in 13 seconds**.
- Left to do by hand: one ambiguous import, and a third-party package (`phosphor_flutter`) that
  **no longer compiles since Flutter 3.44** because `IconData` is now a `final` class.
- Android: the release build failed three times. Gradle 9.5, AGP 9.3.1, Kotlin 2.4.20 and Java 17
  are required, `kotlinOptions` is rejected, and an outdated plugin (`file_picker`) had to be upgraded.
- Result: 0 warnings, 17/17 tests, and the release build runs on a Motorola edge 5G UW (2021),
  Android 13, patched icons included.

Full details: [`ep1-migration/CHECKLIST.md`](ep1-migration/CHECKLIST.md) and
[`ep1-migration/migration-log.md`](ep1-migration/migration-log.md).

## Videos and articles

- Episode 1, article: [Migrating a production Flutter app to 3.50](https://blog.ofaroukk.com/flutter-3-50-migration-production-app/)

Video links will be added as episodes are published.

## License

MIT, see [LICENSE](LICENSE).
