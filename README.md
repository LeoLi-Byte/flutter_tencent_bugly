# flutter_tencent_bugly

[![pub package](https://img.shields.io/pub/v/flutter_tencent_bugly)](https://pub.dev/packages/flutter_tencent_bugly)
[![GitHub license](https://img.shields.io/github/license/LeoLi-Byte/flutter_tencent_bugly)](https://github.com/LeoLi-Byte/flutter_tencent_bugly/blob/main/LICENSE)

Language: [中文](README-ZH.md) | English

> A lightweight Flutter plugin wrapping [Tencent Bugly](https://bugly.qq.com/v2/index), providing
> Dart exception capture, native crash / ANR / block monitoring, user and device metadata, and
> operational data analysis. It supports Android, iOS and HarmonyOS/OpenHarmony through a focused
> static Dart API.

It covers both native and Dart-side errors. Native monitoring is initialized per platform, while
`runGuarded` captures Flutter framework exceptions and uncaught asynchronous exceptions from the
Dart side and reports them through `postException`.

## Getting started

### Requirements

- Dart `^3.11.0`, Flutter `>=3.41.0`.
- Android `minSdk 24` or newer.
- iOS 15.0 or newer.
- HarmonyOS/OpenHarmony requires the OHOS Flutter SDK and uses the Bugly Professional HarmonyOS
  SDK (`bugly` `^0.7.2`). Since Bugly 0.7.1, the HarmonyOS compile API has been raised to 22, so
  host projects must compile with API 22 or newer (`compileSdkVersion` 22+).

### Step 1: Create products and get credentials

1. For Android and iOS, create products in the [Bugly console](https://bugly.qq.com/v2/index) and
   record each platform's **App ID**. The Android and iOS open-source Bugly SDKs require only an
   App ID; they do not require an AppKey.
2. For HarmonyOS, create a product in the
   [Bugly Professional console](https://bugly.tds.qq.com) and obtain its **App ID** and **AppKey**.
   HarmonyOS initialization also requires a non-blank `config.deviceId`.

> Bugly Professional (`bugly_pro_flutter` / the HarmonyOS SDK) is a different offering from the
> Android/iOS open-source `crashreport` SDK. Use the credentials from the matching console.

### Step 2: Add the dependency

```yaml
dependencies:
  flutter_tencent_bugly: ^1.0.0
```

```dart
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
```

### Step 3: Initialize and guard the app

Call `init` after the privacy authorization required by your app and platform. Only the config for
the current platform is merged into the native initialization request; the other platform configs
are ignored.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';

void main() {
  FlutterTencentBugly.runGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await FlutterTencentBugly.init(
      config: const FlutterTencentBuglyConfig(
        channel: 'production',
        deviceId: 'business-device-id', // Required for HarmonyOS.
      ),
      android: const FlutterTencentBuglyAndroidConfig(
        appId: 'YOUR_ANDROID_APP_ID',
      ),
      ios: const FlutterTencentBuglyIOSConfig(
        appId: 'YOUR_IOS_APP_ID',
      ),
      ohos: const FlutterTencentBuglyOHOSConfig(
        appId: 'YOUR_OHOS_APP_ID',
        appKey: 'YOUR_OHOS_APP_KEY',
      ),
    );

    runApp(const MyApp()); // Replace MyApp with your application widget.
  });
}
```

In debug mode on a supported platform, the Dart layer asserts that the current platform's config
is present. Native initialization also validates required IDs and returns `false` when they are
missing or invalid, or when HarmonyOS initialization fails.

### Step 4: Verify the integration

Call `FlutterTencentBugly.postException` with a test exception, or trigger a native test crash on a
debug build, then check the Bugly console after the report is uploaded.

`runGuarded` does **not** automatically report Dart exceptions in debug mode by default. Set
`reportInDebugMode: true` while testing automatic capture, or verify on a release/profile build.
Direct calls to `postException` are not gated by that debug setting. See
[example/lib/main.dart](example/lib/main.dart) for a complete example.

## Usage

### User and device metadata

```dart
await FlutterTencentBugly.setUserId('user_001');
await FlutterTencentBugly.setUserTag(9527);
await FlutterTencentBugly.setDeviceID('device-id');

// Android and HarmonyOS only; no-op on iOS.
await FlutterTencentBugly.setDeviceModel('Pixel 8');

// Android and iOS only at runtime. HarmonyOS version is set through init config.
await FlutterTencentBugly.setVersion('1.0.0');

// Android-only runtime setters. On iOS/HarmonyOS, set channel in the common init config.
await FlutterTencentBugly.setChannel('play_store');
await FlutterTencentBugly.setPackageName('com.example.demo');
```

On HarmonyOS, `setUserTag` maps the integer to a string case label through
`Bugly.setCaseLabel([tag.toString()])`. The label must be approved in advance in the Bugly console,
and calling it replaces the current case-label set.

### Custom key-value data

`putUserData` is available on Android, iOS and HarmonyOS:

```dart
await FlutterTencentBugly.putUserData(key: 'level', value: 'vip');
```

HarmonyOS additionally supports removing or clearing data:

```dart
await FlutterTencentBugly.removeUserData(key: 'level');
await FlutterTencentBugly.clearUserData();
```

On Android/iOS, at most 50 key-value pairs are retained. Keys are truncated to 50 bytes and values to
200 bytes. Blank keys and values are ignored by the Dart layer.

### Report exceptions manually

```dart
try {
  throw const FormatException('simulated business exception');
} catch (e, stack) {
  await FlutterTencentBugly.postException(
    message: e,
    detail: stack,
    type: e.runtimeType,
    extra: <String, dynamic>{
      'page': 'demo',
      'action': 'postCaughtException',
    },
    // HarmonyOS only: save locally first and report on the next launch.
    storeFirst: false,
  );
}
```

`storeFirst` is ignored outside HarmonyOS. Use it for crash scenarios where the process may be
killed before an immediate upload finishes.

### HarmonyOS monitoring controls

```dart
await FlutterTencentBugly.updatePrivacyInfoAuthorized(authorized: true);

// isFreeze: true controls Freeze monitoring; false controls JS/C++ crash monitoring.
await FlutterTencentBugly.setCrashMonitorEnabled(
  isFreeze: false,
  enabled: true,
);

await FlutterTencentBugly.setPerfMonitorsEnabled(
  modules: <OhosPerfModule>[
    OhosPerfModule.jank,
    OhosPerfModule.memoryMetric,
  ],
  enabled: true,
);
```

Performance modules also require sampling rates configured in the Bugly console before they
collect and upload data.

`testCrash` supports `OhosCrashType.js`, `.cpp` and `.appFreeze`. An AppFreeze test may require
swiping the screen for the system to classify the freeze. These test-crash APIs terminate or
destabilize the app and should only be used in development.

## Parameters

### Methods

| Name                          | Signature                                                                                                                                                                 | Platform / description                                                                                                       |
|-------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| `getPlatformVersion`          | `() → Future<String?>`                                                                                                                                                    | All supported platforms. Diagnostic/template API; called on a `FlutterTencentBugly` instance.                                |
| `init`                        | `({FlutterTencentBuglyConfig? config, FlutterTencentBuglyAndroidConfig? android, FlutterTencentBuglyIOSConfig? ios, FlutterTencentBuglyOHOSConfig? ohos}) → Future<bool>` | Initializes the current platform using its corresponding config.                                                             |
| `setUserId`                   | `(String value) → Future<void>`                                                                                                                                           | Android, iOS, HarmonyOS.                                                                                                     |
| `setUserTag`                  | `(int value) → Future<void>`                                                                                                                                              | Android, iOS, HarmonyOS. Values `<= 0` are ignored; see the HarmonyOS case-label behavior above.                             |
| `setDeviceID`                 | `(String value) → Future<void>`                                                                                                                                           | Android, iOS, HarmonyOS.                                                                                                     |
| `setDeviceModel`              | `(String value) → Future<void>`                                                                                                                                           | Android and HarmonyOS only.                                                                                                  |
| `setChannel`                  | `(String value) → Future<void>`                                                                                                                                           | Android runtime setter only. Use common `channel` during initialization on iOS/HarmonyOS.                                    |
| `setVersion`                  | `(String value) → Future<void>`                                                                                                                                           | Android and iOS only. HarmonyOS uses common `version` at initialization.                                                     |
| `setPackageName`              | `(String value) → Future<void>`                                                                                                                                           | Android only.                                                                                                                |
| `putUserData`                 | `({required String key, required String value}) → Future<void>`                                                                                                           | Android, iOS and HarmonyOS.                                                                                                  |
| `removeUserData`              | `({required String key}) → Future<void>`                                                                                                                                  | HarmonyOS only. Blank keys are ignored.                                                                                      |
| `clearUserData`               | `() → Future<void>`                                                                                                                                                       | HarmonyOS only.                                                                                                              |
| `postException`               | `({required dynamic message, required dynamic detail, dynamic type, Map<String, dynamic>? extra, bool storeFirst = false}) → Future<void>`                                | Reports a caught/custom exception on all supported platforms. `storeFirst` is HarmonyOS-only.                                |
| `testJavaCrash`               | `() → Future<void>`                                                                                                                                                       | Android only; immediately terminates the app. Debug use only.                                                                |
| `testCrash`                   | `({required OhosCrashType type}) → Future<void>`                                                                                                                          | HarmonyOS only; simulates a JS, C++ or AppFreeze event.                                                                      |
| `updatePrivacyInfoAuthorized` | `({required bool authorized}) → Future<void>`                                                                                                                             | HarmonyOS only; updates privacy authorization after initialization.                                                          |
| `setCrashMonitorEnabled`      | `({required bool isFreeze, required bool enabled}) → Future<void>`                                                                                                        | HarmonyOS only; enables/disables Crash or Freeze monitoring.                                                                 |
| `setPerfMonitorsEnabled`      | `({required List<OhosPerfModule> modules, required bool enabled}) → Future<void>`                                                                                         | HarmonyOS only; empty module lists are ignored.                                                                              |
| `runGuarded`                  | `<T>(ValueGetter<T> body, {FlutterExceptionHandler? onException, String? filterPattern, bool reportInDebugMode = false}) → void`                                          | Runs `body` in `runZonedGuarded` and installs Flutter/Platform error handlers. On unsupported platforms it only runs `body`. |

Methods marked platform-specific are no-ops on other supported platforms and do not invoke the
method channel.

### `FlutterTencentBuglyConfig` (common)

| Name                  | Type      | Default      | Description                                                                              |
|-----------------------|-----------|--------------|------------------------------------------------------------------------------------------|
| `isDebugMode`         | `bool`    | `kDebugMode` | Enables SDK debug logging where supported.                                               |
| `isDevelopmentDevice` | `bool`    | `false`      | Marks a development device. Android and iOS only.                                        |
| `channel`             | `String?` | `null`       | Channel name. Blank values are omitted.                                                  |
| `version`             | `String?` | `null`       | App version. Blank values are omitted; this is the HarmonyOS version configuration path. |
| `deviceId`            | `String?` | `null`       | Business device identifier. Recommended on Android/iOS and **required on HarmonyOS**.    |

### `FlutterTencentBuglyAndroidConfig`

| Name                          | Type      | Default  | Description                                                                                                                         |
|-------------------------------|-----------|----------|-------------------------------------------------------------------------------------------------------------------------------------|
| `appId`                       | `String`  | required | App ID from the Bugly console.                                                                                                      |
| `packageName`                 | `String?` | `null`   | Package name.                                                                                                                       |
| `deviceModel`                 | `String?` | `null`   | Device model.                                                                                                                       |
| `reportDelay`                 | `int?`    | `null`   | Startup network-sync delay in milliseconds; `null` keeps the SDK default (10 seconds after launch).                                 |
| `enableCatchAnrTrace`         | `bool`    | `false`  | Whether to capture the system trace file on ANR.                                                                                    |
| `enableRecordAnrMainStack`    | `bool`    | `true`   | Whether to record the main-thread stack during ANR.                                                                                 |
| `enablePersonalInfoCollect`   | `bool`    | `true`   | Whether to collect personal information such as device model and OS version; disabled fields use `unknow`. Requires Bugly 4.1.9.7+. |
| `enableAnrProcessInfoCollect` | `bool`    | `true`   | Whether to collect app process state during ANR detection; disabling affects ANR accuracy. Requires Bugly 4.1.9.7+.                 |
| `enableAllThreadStackOnCrash` | `bool`    | `true`   | Whether to capture all thread stacks on crash.                                                                                      |
| `enableAllThreadStackOnAnr`   | `bool`    | `true`   | Whether to capture all thread stacks on ANR.                                                                                        |

### `FlutterTencentBuglyIOSConfig`

| Name                                   | Type     | Default  | Description                                  |
|----------------------------------------|----------|----------|----------------------------------------------|
| `appId`                                | `String` | required | App ID from the Bugly console.               |
| `blockMonitorEnable`                   | `bool`   | `true`   | Block/UI-hang monitoring switch.             |
| `blockMonitorTimeout`                  | `int`    | `3`      | Block detection threshold in seconds.        |
| `symbolicateInProcessEnable`           | `bool`   | `true`   | In-process symbolication switch.             |
| `unexpectedTerminatingDetectionEnable` | `bool`   | `true`   | Abnormal-termination event recording switch. |
| `viewControllerTrackingEnable`         | `bool`   | `true`   | View-controller tracking switch.             |

#### Personal information collection switches (privacy)

All fields below are nullable. `null` means the native API is not called and the SDK default
(collection enabled) is preserved. `enableAllPersonalInfoCollection` is the master switch: it is
applied first, followed by individual switches, so a non-null individual value overrides the
master. These settings only take effect before SDK initialization.

| Name                              | Type    | Default | Description                                                  |
|-----------------------------------|---------|---------|--------------------------------------------------------------|
| `enableAllPersonalInfoCollection` | `bool?` | `null`  | Master switch for all personal-information collection.       |
| `enableSystemVersion`             | `bool?` | `null`  | Whether to collect the OS version.                           |
| `enableSystemVersionCode`         | `bool?` | `null`  | Whether to collect the OS internal build version.            |
| `enableDeviceModel`               | `bool?` | `null`  | Whether to collect the device model.                         |
| `enableFreeMemory`                | `bool?` | `null`  | Whether to collect free/total memory.                        |
| `enableDiskSpace`                 | `bool?` | `null`  | Whether to collect free disk space.                          |
| `enableNetworkType`               | `bool?` | `null`  | Whether to collect network/Wi-Fi state.                      |
| `enableCpuInfo`                   | `bool?` | `null`  | Whether to collect CPU attributes.                           |
| `enableProcessMemory`             | `bool?` | `null`  | Whether to collect process memory (used and virtual memory). |
| `enableJailbreakStatus`           | `bool?` | `null`  | Whether to collect jailbreak status.                         |
| `enableCountryCode`               | `bool?` | `null`  | Whether to collect the region code.                          |

#### Other iOS behavior options

All fields below are nullable; `null` preserves the SDK default.

| Name                         | Type            | Default | Description                                                                  |
|------------------------------|-----------------|---------|------------------------------------------------------------------------------|
| `excludeModuleFilter`        | `List<String>?` | `null`  | Crash reports whose stack module name contains any keyword are not uploaded. |
| `cppNewOptEnable`            | `bool?`         | `null`  | New C++ exception capture switch (enabled by default in the SDK).            |
| `crashAbortTimeout`          | `int?`          | `null`  | Crash-exit timeout in seconds (SDK default 5); `0` disables auto-abort.      |
| `crashServerUrl`             | `String?`       | `null`  | Custom crash-report server URL.                                              |
| `customizedBundleIdentifier` | `String?`       | `null`  | Custom bundle identifier for console aggregation.                            |

### `FlutterTencentBuglyOHOSConfig`

| Name                    | Type                    | Default  | Description                                                                                                                 |
|-------------------------|-------------------------|----------|-----------------------------------------------------------------------------------------------------------------------------|
| `appId`                 | `String`                | required | Bugly Professional HarmonyOS App ID.                                                                                        |
| `appKey`                | `String`                | required | Bugly Professional HarmonyOS AppKey.                                                                                        |
| `initDelay`             | `int`                   | `0`      | Initialization delay in milliseconds.                                                                                       |
| `enableJsCrashProtect`  | `bool`                  | `false`  | Whether an uncaught JS exception should not terminate the process.                                                          |
| `buildNum`              | `String?`               | `null`   | Build number.                                                                                                               |
| `userId`                | `String?`               | `null`   | Initial user ID; can be updated later with `setUserId`.                                                                     |
| `deviceModel`           | `String?`               | `null`   | Initial device model; can be updated later with `setDeviceModel`.                                                           |
| `privacyInfoAuthorized` | `bool?`                 | `null`   | Sets privacy authorization before initialization. `null` leaves the SDK default unchanged; the SDK default is unauthorized. |
| `enablePerfModules`     | `List<OhosPerfModule>?` | `null`   | Performance modules to enable at initialization. `null` or an empty list enables none.                                      |
| `appVersionMode`        | `OhosAppVersionMode?`   | `null`   | App build type used for console configuration delivery; `null` preserves the SDK default (`unknown`).                       |

The common `channel`, `version`, `deviceId` and `isDebugMode` fields are also used by HarmonyOS;
`isDevelopmentDevice` is not used there.

#### HarmonyOS enums

- `OhosCrashType`: `js`, `cpp`, `appFreeze`.
- `OhosPerfModule`: `jank`, `scrollJank`, `jankMetric`, `memoryMetric`, `resourceLeak`,
  `allModules`. `allModules` enables all performance modules and takes precedence over the other
  entries.
- `OhosAppVersionMode`: `unknown`, `debug`, `gray`, `release`.

## Notes

- Blank optional string arguments are ignored; required initialization IDs are validated by the
  native SDK wrappers. Non-positive user tags are ignored.
- Dart-reported exceptions use Bugly's Flutter-exception category, whose numeric category differs
  by platform. Filter the console accordingly.
- `runGuarded` installs global error handlers once per method-channel implementation instance and
  chains the previous platform dispatcher handler. A supplied `onException` is used instead of the
  previous Flutter error handler for the Flutter error path.
- Crash delivery should be verified on a real device together with the Bugly console; passing
  static analysis or a build does not prove that reports are uploaded.

> If you like this project, please click **Star** in the upper-right corner. Your support is greatly
> appreciated! ^_^
