## 1.1.1

### Changed

* Simplified repeated method-channel setter handling in Dart, Android, iOS and HarmonyOS, and
  removed redundant asynchronous forwarding without changing the public API or channel protocol.
* Cached `runGuarded` exclusion regular expressions and simplified asynchronous exception
  reporting to reduce work on the exception-reporting path.
* Centralized HarmonyOS UIAbility association after initialization and Ability binding.
* Improved example log insertion performance while preserving newest-first display.
* Clarified iOS privacy manifest resource documentation; Bugly's own Required Reason API
  declarations continue to be provided by the bundled SDK.

## 1.1.0

### Features

* Added HarmonyOS / OpenHarmony support, including privacy authorization, crash/freeze and
  performance monitoring, crash tests and user-data management. HarmonyOS requires
  `compileSdkVersion` 22 or later.
* Android: upgraded Bugly to `4.1.9.7` and added privacy-collection options, all-thread stack
  options and `testJavaCrash`.
* iOS: added personal-information collection, module filtering, custom crash server and other
  behavior options.
* Added `storeFirst` to `postException` and HarmonyOS-only `removeUserData` / `clearUserData`.

### Changed

* `reportDelay` is now nullable and uses milliseconds; `null` preserves the SDK default.
* Improved `runGuarded`, blank-string validation and platform-specific call gating.
* Updated the example app, tests and bilingual documentation.

### Removed

* Removed custom logging APIs: `log`, `LogLevel`, `isLogUpload` and `reportLogLevel`.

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