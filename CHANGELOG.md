## Unreleased

### OHOS

* Added the standard OpenHarmony (`ohos`) plugin scaffold and example host. Only
  `getPlatformVersion` is currently handled; Bugly initialization and the remaining API methods
  have not been ported yet.

### iOS

* New `FlutterTencentBuglyIOSConfig` personal-info collection switches (all nullable, applied
  before `Bugly.start`; `null` keeps the SDK default of collecting everything). A master switch
  `enableAllPersonalInfoCollection` is applied first and overridden by the individual non-null
  switches: `enableSystemVersion`, `enableSystemVersionCode`, `enableDeviceModel`,
  `enableFreeMemory`, `enableDiskSpace`, `enableNetworkType`, `enableCpuInfo`,
  `enableProcessMemory`, `enableJailbreakStatus`, `enableCountryCode`.
* New nullable `FlutterTencentBuglyIOSConfig` behavior options: `excludeModuleFilter`
  (`List<String>`), `consoleLogEnable`, `cppNewOptEnable`, `crashAbortTimeout` (seconds, `0`
  disables auto-abort), `crashServerUrl`, `customizedBundleIdentifier`.

### Android

* New `FlutterTencentBuglyAndroidConfig` options, all applied before `initCrashReport`:
  * `enablePersonalInfoCollect` — toggles collection of device model, OS version and other
    personal info (`CrashReport.setPersonalInfoCollectEnable`); disabled fields are filled with
    "unknow". Requires Bugly 4.1.9.7+.
  * `enableAnrProcessInfoCollect` — toggles app process-state collection used for ANR detection
    (`CrashReport.setAnrProcessInfoCollectEnable`). Requires Bugly 4.1.9.7+.
  * `enableAllThreadStackOnCrash` / `enableAllThreadStackOnAnr` — control all-thread stack
    capture on crash and ANR (`CrashReport.setAllThreadStackEnable`).
  * `logCacheSize` — sets the BuglyLog in-memory cache size in bytes (0–30K, null keeps the
    SDK default of 10K) via `BuglyLog.setCache`.
* New `FlutterTencentBugly.testJavaCrash()` — triggers a native Java crash
  (`CrashReport.testJavaCrash`) to verify the crash-reporting pipeline. Android only; no-op on
  other platforms. Debug use only, the app terminates immediately.

### Changed

* Internal simplification with no public API changes: the Dart method-channel implementation now
  routes every call through a shared `_invoke` entry point that centralizes the
  unsupported-platform guard; the iOS `initialize` uses small `ifBool` / `ifNonBlankString` /
  `ifNumber` dictionary helpers instead of repetitive `if let` blocks. Dead code removed
  (`isNotBlank`, `optionalBool`, `isBlankOrNil`).

### Fixed

* `init` now returns `false` on unsupported platforms before asserting that an Android/iOS config
  was supplied. Previously, running on OHOS (or any other unsupported platform) in debug mode
  threw a missing-config assertion and prevented callers from continuing startup.
* The example app now always calls `runApp` even when Bugly initialization throws, and handles
  `package_info_plus` failures on platforms without a native implementation.
* `StringExtension.isBlank` misclassified whitespace-only strings (e.g. `'   '`, tabs, newlines)
  as non-blank due to a word-boundary regex, letting blank arguments bypass the channel layer's
  blank-dropping. It now uses `trim().isEmpty`, which also removes the per-call `RegExp` and
  intermediate-string allocations.

## 1.0.1

* Documentation and packaging updates only; no functional changes.

## 1.0.0

Initial release of `flutter_tencent_bugly`, a lightweight Flutter plugin wrapping Tencent Bugly
for exception capture and operational data analysis.

### Features

* `init` with a common config plus per-platform configs — Android / iOS are initialized
  independently, only when the corresponding config is passed.
* User and device metadata: `setUserId`, `setUserTag`, `setDeviceID`, `setVersion`,
  plus Android-only `setDeviceModel`, `setChannel` and `setPackageName`.
* `putUserData` for custom key-value data attached to crash reports.
* `postException` for reporting caught exceptions with type and extra data.
* `log` for custom logs uploaded with crash reports, with five `LogLevel`s mapped to Bugly's
  native log-level constants on both platforms.
* `runGuarded` for Dart-side global exception capture: wraps the app in `runZonedGuarded` and
  reports Flutter framework exceptions (`FlutterError.onError`) and uncaught async exceptions
  (`PlatformDispatcher.onError`). Supports a custom `onException` hook, a `filterPattern`
  exclusion regex, and `reportInDebugMode` gating. Previously registered error handlers are
  chained instead of replaced.

### Android

* Bugly `crashreport` 4.1.9.3 from Maven, minSdk 24.
* Configurable ANR monitoring (`enableCatchAnrTrace`, `enableRecordAnrMainStack`), init delay
  (`reportDelay`) and log upload (`isLogUpload`).

### iOS

* Vendored `Bugly.xcframework`, supporting both CocoaPods and Swift Package Manager.
* Configurable block monitoring (`blockMonitorEnable`, `blockMonitorTimeout`), in-process
  symbolication, abnormal-termination detection, view controller tracking and report log level
  (`reportLogLevel`).

### Miscellaneous

* Example app demonstrating the full API surface.
* Unit tests for the Dart method channel and the Android native side.