# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

`flutter_tencent_bugly` is a lightweight Flutter plugin wrapping Tencent Bugly for exception capture and operational data analysis. It supports Android, iOS and HarmonyOS/OpenHarmony. The current public surface is intentionally limited to:

- initialization with per-platform config;
- user/device metadata and tags;
- custom key-value user data (`putUserData`, `removeUserData`, `clearUserData`);
- custom Dart exception reporting through `postException`;
- Android Java crash and HarmonyOS crash-type test entries;
- HarmonyOS privacy authorization, crash/freeze monitoring and performance-module switches;
- `runGuarded` for Dart-side global exception capture;
- `getPlatformVersion`, which is retained as a small template/diagnostic API.

### Platform requirements

- **Android**: package `org.leoli.plugin.flutter_tencent_bugly`, Kotlin DSL, minSdk 24, compileSdk 36, Java 17, AGP 8.11.1, Kotlin 2.2.20. Bugly comes from Maven: `com.tencent.bugly:crashreport:4.1.9.7` (the compliance switches `CrashReport.setPersonalInfoCollectEnable` / `setAnrProcessInfoCollectEnable` only exist on 4.1.9.7+; 4.1.9.3 only has the older `setCollectPrivacyInfo(Context, Boolean)`). `android/proguard-rules.pro` keeps `com.tencent.bugly.**` as a consumer ProGuard file.
- **iOS**: Swift, minimum iOS 15.0, distributed both as a CocoaPods podspec (`ios/flutter_tencent_bugly.podspec`) and a SwiftPM package (`ios/flutter_tencent_bugly/Package.swift`) — keep both in sync when adding source files or resources. Bugly is a vendored static `Bugly.xcframework` (SwiftPM `binaryTarget` / podspec `vendored_frameworks`, linking `SystemConfiguration`, `Security`, `c++`, `z`).
  - **`-ObjC` is mandatory** in both podspec `OTHER_LDFLAGS` and Package.swift `unsafeFlags`; never remove either. Without `-ObjC`, the linker can drop category-only Bugly object files and cause `unrecognized selector` failures at runtime. Host apps that already link other Tencent SDKs may mask this, but the plugin must declare it itself.
- **HarmonyOS**: ArkTS plugin using the Bugly Professional SDK `bugly: ^0.7.2`. Bugly 0.7.1 raised the HarmonyOS compile API to 22, so host projects need `compileSdkVersion` 22+. `appId`, `appKey` and a non-blank common `config.deviceId` are required. Initialization uses `BuglyBuilder.PLATFORM_PRO` and an ApplicationContext.

Requires Dart SDK ^3.11.0 / Flutter >=3.41.0.

### API scope: do not reintroduce removed features casually

Many SDK APIs were deliberately removed from the Flutter surface after API reviews. Do **not** add them back merely because a native header or a newer SDK exposes them:

- metadata getters `getCurrentTag`, `getDeviceId`, `getSdkVersion`, `getAllUserValues` (`getPlatformVersion` is the exception and stays);
- custom/SDK logging APIs, including `log`, `BuglyLog`, `logCacheSize`, `isLogUpload`, `setLogAdapter` and `sdkLogMode`;
- `reportError`, `postError` and `postCrashRelatedError` — use `postException`;
- HarmonyOS crash/freeze listeners, `OhosCrashEvent`, `postLastExitReason` and native `setLaunchParam`;
- `setCustomFilePaths`, `enterScene` / `exitScene`, `setDeleteFaultLogFileAfterUpload`, `setCaseLabels`, `stopAllPerfMonitors` and `OhosPerfModule.asan`.

`setUserTag` is the single cross-platform label API. On HarmonyOS it maps an integer tag to `Bugly.setCaseLabel([tag.toString()])`; do not add a parallel multi-label API unless explicitly requested.

## Common Commands

```bash
flutter pub get                  # install dependencies
flutter analyze                  # static analysis (strict lints, see below)
dart format <files>              # page width 120, enforced in analysis_options.yaml
flutter test                     # run all Dart unit tests
flutter test test/flutter_tencent_bugly_method_channel_test.dart   # single test file
flutter test test/flutter_tencent_bugly_method_channel_test.dart \
  --plain-name 'init forwards Android config keys'                # single test by name

# Android native unit tests (Kotlin, JUnit5 + Mockito):
(cd example/android && ./gradlew :flutter_tencent_bugly:testDebugUnitTest)

# Integration test (needs a running device/simulator):
(cd example && flutter test integration_test/plugin_integration_test.dart)

# Run the example app:
(cd example && flutter run)

# HarmonyOS HAP build. Regenerate example/.flutter-plugins-dependencies first
# using the OHOS Flutter SDK; hvigorw is provided by DevEco Studio:
(cd example && flutter pub get)
(cd example/ohos && hvigorw assembleHap --no-daemon)
```

If the HarmonyOS build fails in `flutter-hvigor-plugin` with `Cannot read properties of undefined (reading 'filter')`, inspect `example/.flutter-plugins-dependencies`. A missing `plugins.ohos` array means `flutter pub get` was not run for the example with the OHOS Flutter SDK; regenerate it before changing hvigor versions or project config.

A fast iOS API check without a full pod install / xcodebuild is available by typechecking a probe against the simulator slice of the vendored framework:

```bash
xcrun --sdk iphonesimulator swiftc -typecheck \
  -target arm64-apple-ios15.0-simulator \
  -F ios/flutter_tencent_bugly/Frameworks/Bugly.xcframework/ios-arm64_i386_x86_64-simulator \
  probe.swift
```

`pod lib lint ios/flutter_tencent_bugly.podspec` is the published-package check, but in some Xcode/Flutter combinations it fails before plugin compilation because the generated Flutter target retains an older iOS deployment target. The example iOS workspace build is the reliable source-compilation check in that situation.

## Architecture

Standard Flutter plugin layered architecture; every new plugin capability must touch each relevant layer:

1. **Public Dart API** — `lib/interface/flutter_tencent_bugly.dart`: `FlutterTencentBugly` exposes mostly **static** methods delegating to the platform interface. `getPlatformVersion` is currently an instance method for historical/template reasons. The file uses `part` / `part of` for the three files in `lib/interface/`; preserve this pattern (no direct imports between the parts).
2. **Platform interface** — `lib/interface/flutter_tencent_bugly_platform_interface.dart`: abstract `FlutterTencentBuglyPlatform` extending `PlatformInterface` with token verification. New methods must be added here (throwing `UnimplementedError`) before implementation. Doc comments live here as `{@template}` blocks referenced from the public API via `{@macro}`.
3. **Method channel implementation** — `lib/interface/flutter_tencent_bugly_method_channel.dart`: `MethodChannelFlutterTencentBugly`, channel name `flutter_tencent_bugly`. Setter calls drop blank strings, and non-positive tags are ignored; native sides re-validate rather than trusting the channel. Setter/report/test calls funnel through private `_invoke(method, [arguments])`, which centralizes the supported-platform guard; `init`, `getPlatformVersion` and `runGuarded` have separate paths.
4. **Android** — `android/src/main/kotlin/org/leoli/plugin/flutter_tencent_bugly/FlutterTencentBuglyPlugin.kt`: `FlutterPlugin` + `MethodCallHandler` with a `when` on `call.method`.
5. **iOS** — `ios/flutter_tencent_bugly/Sources/flutter_tencent_bugly/FlutterTencentBuglyPlugin.swift`: `FlutterPlugin` with a `switch` on `call.method`. `initialize` applies config through private dictionary helpers (`ifBool` / `ifNonBlankString` / `ifNumber`) so a missing key means “do not touch the SDK default”.
6. **HarmonyOS** — `ohos/src/main/ets/components/plugin/FlutterTencentBuglyPlugin.ets`: `FlutterPlugin`, `MethodCallHandler` and `AbilityAware`. It awaits `Bugly.init`, catches initialization failures, and calls `Bugly.setInitUIAbility` both after init and when the Ability binds later. There is currently no native-to-Dart reverse MethodChannel handler; do not retain dead event-dispatch plumbing.

### Current platform gates

- `setDeviceModel`: Android and HarmonyOS.
- `setChannel`, `setPackageName`, `testJavaCrash`: Android only.
- `setVersion`: Android and iOS; HarmonyOS version is init-only.
- `testCrash`, `updatePrivacyInfoAuthorized`, `setCrashMonitorEnabled`, `setPerfMonitorsEnabled`, `removeUserData`, `clearUserData`: HarmonyOS only.
- `postException`: shared; `storeFirst` is HarmonyOS-only behavior.
- `setUserId`, `setUserTag`, `setDeviceID`, `putUserData`: shared with platform-specific native implementations.
- `runGuarded`: pure Dart on all supported platforms.

Channel method names **and argument keys** must match exactly across the Dart invocation, Kotlin `when`, Swift `switch` and ArkTS `switch`; the public Dart method name can differ. Existing mismatches to preserve are `setCrashMonitorEnabled` → `setCrashMonitorAble` with `isAble`, `setPerfMonitorsEnabled` → `setPerfMonitorsAble` with module keys plus `isAble`, and `postException` sending `extra` under the channel key `data` after converting `message`/`detail` to strings. Do not assume an Android-only method needs an iOS/HarmonyOS native branch when the Dart layer already gates it.

### Supporting Dart code (`lib/src/`)

- `config.dart` — common `FlutterTencentBuglyConfig` plus `FlutterTencentBuglyAndroidConfig`, `FlutterTencentBuglyIOSConfig` and `FlutterTencentBuglyOHOSConfig`. Only the current platform's config is serialized and merged with the common config into one `init` payload. Dart asserts that the current platform's required config is present (including non-blank OHOS `config.deviceId`), while native code validates again for release builds. Match the Dart nullable-entry style (`'key': ?value.value`).
  - **Nullable-option convention**: optional SDK switches and values must remain nullable when `null` means “omit the key and preserve the SDK default”. This applies to all iOS privacy/behavior options and to HarmonyOS optional privacy/perf/version fields. Do not invent non-null defaults merely to fill a constructor. On iOS the privacy master switch is applied first and individual non-null switches after it so individuals override the master; preserve that order in Swift.
- `ohos_types.dart` — `OhosAppVersionMode`, `OhosPerfModule` and `OhosCrashType`; their `key` values must match the Bugly HarmonyOS SDK constants or serialized enum names.
- `extension_string.dart` — trim-based blank detection used throughout: `isBlank` is true for null/empty/whitespace-only strings, and `value` returns null when blank, otherwise the original string.

`lib/flutter_tencent_bugly.dart` exports the public interface, `config.dart` and `ohos_types.dart`.

### `runGuarded` is pure Dart

`runGuarded` never crosses the method channel itself: it wraps the app in `runZonedGuarded` and installs `FlutterError.onError` + `PlatformDispatcher.onError` **once per `MethodChannelFlutterTencentBugly` instance** (guarded by `_errorHandlersInstalled`); later calls update the shared filter configuration. For each error, the optional `onException` hook runs first, then `filterPattern` / `reportInDebugMode` gating, then `postException`. If `onException` is null, `_handleException` invokes the previous `FlutterError.onError`, falling back to `FlutterError.presentError`; a supplied `onException` does **not** also invoke that previous Flutter handler. The `PlatformDispatcher.onError` wrapper separately chains the previous platform dispatcher handler after handling. On unsupported platforms, `runGuarded` only executes `body`. Crash category constants differ per platform (Android `8` = Flutter exception, iOS `5`); do not unify them without checking Bugly’s category semantics.

## Native SDK verification

The public Bugly docs lag the shipped SDKs in places; bundled artifacts are the source of truth for **signatures** before wrapping a documented API. Do not treat headers, bytecode or declaration files as a menu of additional public APIs: new surface area should be documented by official Bugly docs and consistent with the deliberately limited scope above.

- **iOS**: read the headers inside `ios/flutter_tencent_bugly/Frameworks/Bugly.xcframework/*/Bugly.framework/Headers/`, especially `Bugly.h` and `BuglyConfig.h`. Verify selectors with the `swiftc -typecheck` probe. SourceKit diagnostics such as “No such module 'Bugly'” outside an xcodebuild context are indexing artifacts, not necessarily build errors.
- **Android**: inspect the Maven AAR’s `classes.jar` with `javap` (for example `javap -classpath classes.jar com.tencent.bugly.crashreport.CrashReport`). The privacy/ANR compliance switches require crashreport 4.1.9.7+.
- **HarmonyOS**: inspect `ohos/oh_modules/bugly/src/main/ets/b/Bugly.d.ets` and `BuglyBuilder.d.ets` for the installed 0.7.x API. The official guide is at <https://bugly.tds.qq.com/docs/sdk/harmony/>. Do not add undocumented getters, diagnostics or extra modules solely because the declaration file contains them.

## Testing notes

- Tests simulating another platform must construct a **new** `MethodChannelFlutterTencentBugly` after changing `debugDefaultTargetPlatformOverride`; platform identity is captured in `final` fields at construction. Reset the override in `tearDown`.
- HarmonyOS detection uses `dart:io` `Platform.operatingSystem == 'ohos'` plus the visible-for-testing `MethodChannelFlutterTencentBugly.ohosPlatformOverride`; `debugDefaultTargetPlatformOverride` cannot simulate HarmonyOS.
- Dart tests primarily assert channel payloads, argument validation and platform gates; `runGuarded` has only a basic unsupported-platform body test. Checked-in Android JUnit and iOS `RunnerTests` are mostly template smoke tests, and the example integration test only checks `getPlatformVersion`. Compile/HAP builds likewise do not verify reporting. There is no automated substitute for exercising the example app on a real device and confirming crash delivery in the Bugly console.

## Lint and Style

`analysis_options.yaml` is derived from the flutter/flutter repo’s ruleset and is stricter than the default: `strict-casts`, `strict-inference`, `always_specify_types`, `always_declare_return_types`, `prefer_single_quotes`, `require_trailing_commas`, `directives_ordering`, `unawaited_futures`, and formatter page width 120. Run `flutter analyze` and format only Dart files with `dart format`; do not pass `.ets`, `.swift` or Kotlin files to `dart format`.

## Documentation

`README.md` (English) and `README-ZH.md` (Chinese) are maintained in parallel — any change to one must be mirrored in the other. Remove references to deleted APIs from both READMEs. `CHANGELOG.md` retains historical entries; do not rewrite released history just because an API was later removed.

## Release Process

`.github/workflows/release.yml` triggers on pushing a version tag matching `[0-9]+.[0-9]+.[0-9]+*`. It extracts the section of `CHANGELOG.md` headed `## <version>` into the GitHub Release notes. Unreleased work accumulates under `## Unreleased`, grouped by platform and/or `### Changed` / `### Fixed`. When releasing, rename that heading to `## x.y.z`, bump the version in `pubspec.yaml`, `ios/flutter_tencent_bugly.podspec` and `ohos/oh-package.json5`, then push the tag.
