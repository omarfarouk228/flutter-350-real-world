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

Everything was green, so: `flutter build apk --release`. It took four attempts.

### 5.1 The Android toolchain moves to version 9 (trap #3)

```console
$ flutter build apk --release
Error: Your project's Gradle version (8.13.0) is lower than Flutter's minimum supported version of 9.3.1.
BUILD FAILED in 4m 23s
```

The thresholds come from `DependencyVersionChecker.kt` in Flutter 3.50.1 (build fails below "minimum",
warns below "recommended"):

| | Project | Minimum | Recommended |
|---|---|---|---|
| Gradle | 8.13 | 9.3.1 | 9.5.0 |
| Android Gradle Plugin | 8.9.1 | 9.1.1 | 9.3.1 |
| Kotlin Gradle Plugin | 2.1.0 | 2.4.10 | 2.4.20 |
| Java | 11 | 17 | 17 |
| minSdk | 23 | 23 | 24 |

```diff
# android/gradle/wrapper/gradle-wrapper.properties
-distributionUrl=https\://services.gradle.org/distributions/gradle-8.13-all.zip
+distributionUrl=https\://services.gradle.org/distributions/gradle-9.5.0-all.zip

# android/settings.gradle.kts
-    id("com.android.application") version "8.9.1" apply false
-    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
+    id("com.android.application") version "9.3.1" apply false
+    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
```

The Flutter migrator also added this to `android/gradle.properties` on its own, to keep the old behaviour:

```properties
android.builtInKotlin=false
android.newDsl=false
```

Second attempt, with Kotlin 2.4 the old `kotlinOptions` block is rejected:

```console
'fun BaseAppModuleExtension.kotlinOptions(...)' is deprecated. Please migrate to the compilerOptions DSL.
BUILD FAILED in 3m 27s
```

Fix, following the Flutter 3.50 app template (`android/app/build.gradle.kts`):

```diff
-    ndkVersion = "27.0.12077973"
+    ndkVersion = flutter.ndkVersion

     compileOptions {
-        sourceCompatibility = JavaVersion.VERSION_11
-        targetCompatibility = JavaVersion.VERSION_11
+        sourceCompatibility = JavaVersion.VERSION_17
+        targetCompatibility = JavaVersion.VERSION_17
     }
-
-    kotlinOptions {
-        jvmTarget = JavaVersion.VERSION_11.toString()
-    }
 ...
-        minSdk = maxOf(flutter.minSdkVersion, 23)
+        minSdk = maxOf(flutter.minSdkVersion, 24)
 ...
+kotlin {
+    compilerOptions {
+        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
+    }
+}
```

### 5.2 An outdated plugin (trap #4)

```console
Execution failed for task ':file_picker:compileReleaseKotlin'.
> Inconsistent JVM-target compatibility detected for tasks
  'compileReleaseJavaWithJavac' (11) and 'compileReleaseKotlin' (1.8).
BUILD FAILED in 6m 11s
```

`file_picker` 10.2.1 is too old for Gradle 9. Version 10.3.10 fixes it, within the existing `^10.0.0` constraint.

**Lesson learned:** my first reflex was a global `flutter pub upgrade`. It changed 76 dependencies,
including `html` 0.15.6 → 0.15.7, which removed an internal function that `flutter_html` 3.0.0 imports:

```console
flutter_html-3.0.0/lib/src/tree/styled_element.dart:31:17: Error: Method not found: 'matches'.
```

Reverted `pubspec.lock`, then upgraded only the plugin that broke:

```console
$ flutter pub upgrade file_picker
> file_picker 10.3.10 (was 10.2.1)
Changed 1 dependency!
$ flutter build apk --release
✓ Built build/app/outputs/flutter-apk/app-release.apk (63.6MB)
real 159.82
```

The build log still warns that a future Flutter version will require
[Built-in Kotlin](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers),
for the app and for two plugins (`file_picker`, `flutter_tts`). To plan, not to do in the same branch.

### 5.3 On a real phone

Device: Motorola edge 5G UW (2021), Android 13, connected over Wi-Fi ADB.

The production app was already installed on it, signed with the release key. This build was
signed with the debug key (no `key.properties` in the rehearsal copy), and Android refuses to
update an app with a different signature. Instead of uninstalling the production app (and losing
its data), the test build got its own identity, in the rehearsal copy only:

```diff
# android/app/build.gradle.kts
-        applicationId = "com.example.drivingschool"
+        applicationId = "com.example.drivingschool.mig350"
# android/app/src/main/AndroidManifest.xml
-        android:label="Driving School"
+        android:label="Driving School 3.50"
```

`google-services.json` only declares the production package, so it was moved aside for this build
(the Gradle script applies the Firebase plugin only when the file exists; push notifications are off).

```console
$ flutter build apk --release
✓ Built build/app/outputs/flutter-apk/app-release.apk (63.6MB)   # 58 s, warm cache
$ adb install -r build/app/outputs/flutter-apk/app-release.apk
Success
```

Result: the app starts without a crash or error in logcat. Onboarding, sign-in and, after signing
in, the home screen render correctly (images, fonts, dark theme, navigation). The patched
`phosphor_flutter` icons display as before, in Regular and Fill styles.

Not covered here: iOS (Swift Package Manager).

## Summary

| | |
|---|---|
| Files fixed automatically by `dart fix` | 65 |
| `dart fix` duration | 13 s |
| Lines changed by hand in the app code | 1 (`lib/app.dart`, one import removed) |
| Third-party packages patched | 1 (`phosphor_flutter`) |
| Plugins upgraded | 1 (`file_picker` 10.2.1 → 10.3.10) |
| Android build files updated | 4 (`gradle-wrapper.properties`, `settings.gradle.kts`, `app/build.gradle.kts`, `gradle.properties`) |
| Remaining warnings | 0 |
| Tests | 17/17 passing |
| Release APK | builds (63.6 MB, 2 min 40 s) |
| Real device | runs (Motorola edge 5G UW 2021, Android 13), patched icons displayed |
| App files changed in total (excluding the vendored package) | 73 |
