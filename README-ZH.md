# flutter_tencent_bugly

[![pub package](https://img.shields.io/pub/v/flutter_tencent_bugly)](https://pub.dev/packages/flutter_tencent_bugly)
[![GitHub license](https://img.shields.io/github/license/LeoLi-Byte/flutter_tencent_bugly)](https://github.com/LeoLi-Byte/flutter_tencent_bugly/blob/main/LICENSE)

语言：中文 | [English](README.md)

> 一个轻量级 Flutter 插件，封装 [腾讯 Bugly](https://bugly.qq.com/v2/index)，提供 Dart 异常捕获、
> 原生 Crash / ANR / 卡顿监控、用户与设备信息设置以及运营数据分析能力。插件支持 Android、iOS 与
> HarmonyOS/OpenHarmony，并通过精简的静态 Dart API 对外暴露。

插件同时覆盖原生与 Dart 两侧错误：原生监控按平台初始化；`runGuarded` 从 Dart 侧捕获 Flutter
框架异常与未处理的异步异常，并通过 `postException` 上报。

## 快速开始

### 环境要求

- Dart `^3.11.0`，Flutter `>=3.41.0`。
- Android `minSdk 24` 及以上。
- iOS 15.0 及以上。
- HarmonyOS/OpenHarmony 需要使用 OHOS Flutter SDK，并接入 Bugly 专业版鸿蒙 SDK
  （`bugly` `^0.7.2`）。自 Bugly 0.7.1 起，鸿蒙编译 API 已升级至 22，宿主工程需使用编译 API 22
  及以上（`compileSdkVersion` 22+）。

### 第一步：创建产品并获取凭证

1. 在 [Bugly 平台](https://bugly.qq.com/v2/index)分别创建 Android 与 iOS 产品，并记录各平台的
   **App ID**。Android/iOS 开源版 Bugly SDK 仅需要 App ID，不需要 AppKey。
2. 在 [Bugly 专业版平台](https://bugly.tds.qq.com)创建 HarmonyOS 产品，获取 **App ID** 与
   **AppKey**。鸿蒙初始化还要求公共配置中的 `config.deviceId` 为非空字符串。

> Bugly 专业版（`bugly_pro_flutter` / 鸿蒙 SDK）与 Android/iOS 使用的开源版 `crashreport` SDK
> 属于不同接入体系，请使用对应平台控制台签发的凭证。

### 第二步：添加依赖

```yaml
dependencies:
  flutter_tencent_bugly: ^1.0.0
```

```dart
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
```

### 第三步：初始化并守护应用

请在完成应用及对应平台要求的隐私授权后调用 `init`。初始化时只会合并当前平台的配置，其他平台
的配置会被忽略。

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';

void main() {
  FlutterTencentBugly.runGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await FlutterTencentBugly.init(
      config: const FlutterTencentBuglyConfig(
        channel: 'production',
        deviceId: 'business-device-id', // 鸿蒙端必填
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

    runApp(const MyApp()); // 将 MyApp 替换为你的应用 Widget
  });
}
```

在 debug 模式下的受支持平台上，Dart 层会断言当前平台的必填配置已经传入。原生初始化还会再次
校验必填 ID；缺失、非法或鸿蒙初始化失败时返回 `false`。

### 第四步：验证接入

可调用 `FlutterTencentBugly.postException` 上报测试异常，或在调试构建中触发原生测试崩溃，随后
等待上报并到 Bugly 控制台查看。

`runGuarded` 默认**不会**在 debug 模式自动上报 Dart 异常。验证自动捕获时可设置
`reportInDebugMode: true`，或使用 release/profile 构建验证。直接调用 `postException` 不受该调试
开关限制。完整示例见 [example/lib/main.dart](example/lib/main.dart)。

## 使用方法

### 用户与设备信息

```dart
await FlutterTencentBugly.setUserId('user_001');
await FlutterTencentBugly.setUserTag(9527);
await FlutterTencentBugly.setDeviceID('device-id');

// 仅 Android 与 HarmonyOS；iOS 为空操作。
await FlutterTencentBugly.setDeviceModel('Pixel 8');

// 仅 Android 与 iOS 支持运行时设置版本号；鸿蒙通过初始化配置设置版本。
await FlutterTencentBugly.setVersion('1.0.0');

// 仅 Android 支持运行时设置；iOS/鸿蒙请在初始化公共配置中设置渠道。
await FlutterTencentBugly.setChannel('play_store');
await FlutterTencentBugly.setPackageName('com.example.demo');
```

鸿蒙端没有整型标签接口，`setUserTag` 会通过 `Bugly.setCaseLabel([tag.toString()])` 将整数标签
转换为字符串 case label。标签需提前在 Bugly 管理台申请；重复调用会替换当前的全部标签。

### 自定义 Key-Value 数据

`putUserData` 可用于 Android、iOS 与 HarmonyOS：

```dart
await FlutterTencentBugly.putUserData(key: 'level', value: 'vip');
```

鸿蒙端还支持移除或清空自定义数据：

```dart
await FlutterTencentBugly.removeUserData(key: 'level');
await FlutterTencentBugly.clearUserData();
```

Android/iOS 最多保留 50 对自定义 key-value；key 限长 50 字节，value 限长 200 字节，过长截断。
Dart 层会忽略空白 key 和 value。

### 手动上报异常

```dart
try {
  throw const FormatException('模拟的业务异常');
} catch (e, stack) {
  await FlutterTencentBugly.postException(
    message: e,
    detail: stack,
    type: e.runtimeType,
    extra: <String, dynamic>{
      'page': 'demo',
      'action': 'postCaughtException',
    },
    // 仅鸿蒙生效：先同步落盘，下次启动再上报。
    storeFirst: false,
  );
}
```

`storeFirst` 在其他平台会被忽略，适用于进程可能在即时上报完成前被系统杀死的异常场景。

### 鸿蒙监控开关

```dart
await FlutterTencentBugly.updatePrivacyInfoAuthorized(authorized: true);

// isFreeze 为 true 控制 Freeze 监控，为 false 控制 JS/C++ Crash 监控。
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

性能模块还需要在 Bugly 管理台配置对应采样率，才会真正采集并上报。

`testCrash` 支持 `OhosCrashType.js`、`.cpp` 与 `.appFreeze`。模拟 AppFreeze 后可能需要适当滑动
屏幕，系统才会判定为 Freeze。测试崩溃接口可能导致应用退出或运行不稳定，仅限开发阶段使用。

## 参数说明

### 方法

| 名称                          | 签名                                                                                                                                                                      | 平台与说明                                                                                          |
|-------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|
| `getPlatformVersion`          | `() → Future<String?>`                                                                                                                                                    | 所有受支持平台；模板/诊断 API，通过 `FlutterTencentBugly` 实例调用。                                |
| `init`                        | `({FlutterTencentBuglyConfig? config, FlutterTencentBuglyAndroidConfig? android, FlutterTencentBuglyIOSConfig? ios, FlutterTencentBuglyOHOSConfig? ohos}) → Future<bool>` | 使用当前平台对应的配置初始化 Bugly。                                                                |
| `setUserId`                   | `(String value) → Future<void>`                                                                                                                                           | Android、iOS、HarmonyOS。                                                                           |
| `setUserTag`                  | `(int value) → Future<void>`                                                                                                                                              | Android、iOS、HarmonyOS。`<= 0` 的值会被忽略；鸿蒙行为见上文。                                      |
| `setDeviceID`                 | `(String value) → Future<void>`                                                                                                                                           | Android、iOS、HarmonyOS。                                                                           |
| `setDeviceModel`              | `(String value) → Future<void>`                                                                                                                                           | 仅 Android 与 HarmonyOS。                                                                           |
| `setChannel`                  | `(String value) → Future<void>`                                                                                                                                           | 仅 Android 运行时设置；iOS/鸿蒙使用初始化公共配置中的 `channel`。                                   |
| `setVersion`                  | `(String value) → Future<void>`                                                                                                                                           | 仅 Android 与 iOS；鸿蒙使用初始化公共配置中的 `version`。                                           |
| `setPackageName`              | `(String value) → Future<void>`                                                                                                                                           | 仅 Android。                                                                                        |
| `putUserData`                 | `({required String key, required String value}) → Future<void>`                                                                                                           | Android、iOS、HarmonyOS。                                                                           |
| `removeUserData`              | `({required String key}) → Future<void>`                                                                                                                                  | 仅 HarmonyOS；空白 key 会被忽略。                                                                   |
| `clearUserData`               | `() → Future<void>`                                                                                                                                                       | 仅 HarmonyOS。                                                                                      |
| `postException`               | `({required dynamic message, required dynamic detail, dynamic type, Map<String, dynamic>? extra, bool storeFirst = false}) → Future<void>`                                | 所有受支持平台上报已捕获/自定义异常；`storeFirst` 仅鸿蒙生效。                                      |
| `testJavaCrash`               | `() → Future<void>`                                                                                                                                                       | 仅 Android；调用后应用立即崩溃退出，仅限调试阶段。                                                  |
| `testCrash`                   | `({required OhosCrashType type}) → Future<void>`                                                                                                                          | 仅 HarmonyOS；模拟 JS、C++ 异常或 AppFreeze。                                                       |
| `updatePrivacyInfoAuthorized` | `({required bool authorized}) → Future<void>`                                                                                                                             | 仅 HarmonyOS；初始化后更新隐私授权状态。                                                            |
| `setCrashMonitorEnabled`      | `({required bool isFreeze, required bool enabled}) → Future<void>`                                                                                                        | 仅 HarmonyOS；开关 Crash 或 Freeze 监控。                                                           |
| `setPerfMonitorsEnabled`      | `({required List<OhosPerfModule> modules, required bool enabled}) → Future<void>`                                                                                         | 仅 HarmonyOS；空模块列表会被忽略。                                                                  |
| `runGuarded`                  | `<T>(ValueGetter<T> body, {FlutterExceptionHandler? onException, String? filterPattern, bool reportInDebugMode = false}) → void`                                          | 在 `runZonedGuarded` 中运行 `body`，并安装 Flutter/Platform 错误处理器；不支持的平台仅执行 `body`。 |

标记为特定平台的方法在其他受支持平台上为空操作，不会调用方法通道。

### `FlutterTencentBuglyConfig`（公共配置）

| 名称                  | 类型      | 默认值       | 说明                                                     |
|-----------------------|-----------|--------------|----------------------------------------------------------|
| `isDebugMode`         | `bool`    | `kDebugMode` | 开启 SDK Debug 日志（在支持的平台上）。                  |
| `isDevelopmentDevice` | `bool`    | `false`      | 是否标记为开发设备；仅 Android 与 iOS。                  |
| `channel`             | `String?` | `null`       | 渠道名；空白值会被省略。                                 |
| `version`             | `String?` | `null`       | 应用版本号；空白值会被省略，也是鸿蒙端配置版本号的途径。 |
| `deviceId`            | `String?` | `null`       | 业务设备标识；Android/iOS 建议设置，**鸿蒙端必填**。     |

### `FlutterTencentBuglyAndroidConfig`

| 名称                          | 类型      | 默认值  | 说明                                                                                        |
|-------------------------------|-----------|---------|---------------------------------------------------------------------------------------------|
| `appId`                       | `String`  | 必填    | Bugly 控制台申请的 App ID。                                                                 |
| `packageName`                 | `String?` | `null`  | 包名。                                                                                      |
| `deviceModel`                 | `String?` | `null`  | 设备型号。                                                                                  |
| `reportDelay`                 | `int?`    | `null`  | 启动后联网同步数据的延迟，单位毫秒；`null` 保留 SDK 默认值（启动 10 秒后同步）。            |
| `enableCatchAnrTrace`         | `bool`    | `false` | ANR 时是否获取系统 trace 文件。                                                             |
| `enableRecordAnrMainStack`    | `bool`    | `true`  | 是否获取 ANR 过程中的主线程堆栈。                                                           |
| `enablePersonalInfoCollect`   | `bool`    | `true`  | 是否采集手机型号、系统版本等个人信息；关闭后相关字段以 `unknow` 填充。需要 Bugly 4.1.9.7+。 |
| `enableAnrProcessInfoCollect` | `bool`    | `true`  | ANR 判断时是否获取当前 App 进程状态；关闭会影响 ANR 判断准确性。需要 Bugly 4.1.9.7+。       |
| `enableAllThreadStackOnCrash` | `bool`    | `true`  | Crash 时是否获取全部线程堆栈。                                                              |
| `enableAllThreadStackOnAnr`   | `bool`    | `true`  | ANR 时是否获取全部线程堆栈。                                                                |

### `FlutterTencentBuglyIOSConfig`

| 名称                                   | 类型     | 默认值 | 说明                        |
|----------------------------------------|----------|--------|-----------------------------|
| `appId`                                | `String` | 必填   | Bugly 控制台申请的 App ID。 |
| `blockMonitorEnable`                   | `bool`   | `true` | 卡顿监控开关。              |
| `blockMonitorTimeout`                  | `int`    | `3`    | 卡顿监控判断阈值，单位秒。  |
| `symbolicateInProcessEnable`           | `bool`   | `true` | 进程内符号还原开关。        |
| `unexpectedTerminatingDetectionEnable` | `bool`   | `true` | 非正常退出事件记录开关。    |
| `viewControllerTrackingEnable`         | `bool`   | `true` | 页面控制器跟踪开关。        |

#### 个人信息采集开关（合规）

以下字段均可空。`null` 表示不调用原生接口，保留 SDK 默认值（默认采集）。
`enableAllPersonalInfoCollection` 为总开关：原生侧先应用总开关，再应用各单项，因此单项的非空值
会覆盖总开关。所有开关仅在 SDK 初始化前生效。

| 名称                              | 类型    | 默认值 | 说明                                         |
|-----------------------------------|---------|--------|----------------------------------------------|
| `enableAllPersonalInfoCollection` | `bool?` | `null` | 个人信息采集总开关。                         |
| `enableSystemVersion`             | `bool?` | `null` | 是否采集操作系统版本。                       |
| `enableSystemVersionCode`         | `bool?` | `null` | 是否采集操作系统内部版本号（Build）。        |
| `enableDeviceModel`               | `bool?` | `null` | 是否采集设备型号。                           |
| `enableFreeMemory`                | `bool?` | `null` | 是否采集剩余/总内存。                        |
| `enableDiskSpace`                 | `bool?` | `null` | 是否采集剩余磁盘空间。                       |
| `enableNetworkType`               | `bool?` | `null` | 是否采集网络/Wi-Fi 状态。                    |
| `enableCpuInfo`                   | `bool?` | `null` | 是否采集 CPU 属性。                          |
| `enableProcessMemory`             | `bool?` | `null` | 是否采集进程内存状态（占用内存与虚拟内存）。 |
| `enableJailbreakStatus`           | `bool?` | `null` | 是否采集越狱状态。                           |
| `enableCountryCode`               | `bool?` | `null` | 是否采集地区编码。                           |

#### 其他 iOS 行为配置

以下字段均可空，`null` 表示保留 SDK 默认值。

| 名称                         | 类型            | 默认值 | 说明                                                                  |
|------------------------------|-----------------|--------|-----------------------------------------------------------------------|
| `excludeModuleFilter`        | `List<String>?` | `null` | 崩溃堆栈模块名包含任一关键字时不上报。                                |
| `cppNewOptEnable`            | `bool?`         | `null` | C++ 异常新捕获方式开关（SDK 默认开启）。                              |
| `crashAbortTimeout`          | `int?`          | `null` | 崩溃退出超时，单位秒，SDK 默认 5 秒；设为 `0` 表示不自动 abort 进程。 |
| `crashServerUrl`             | `String?`       | `null` | 自定义崩溃上报服务器地址。                                            |
| `customizedBundleIdentifier` | `String?`       | `null` | 用于控制台聚合展示的自定义 Bundle Identifier。                        |

### `FlutterTencentBuglyOHOSConfig`

| 名称                    | 类型                    | 默认值  | 说明                                                                              |
|-------------------------|-------------------------|---------|-----------------------------------------------------------------------------------|
| `appId`                 | `String`                | 必填    | Bugly 专业版鸿蒙产品的 App ID。                                                   |
| `appKey`                | `String`                | 必填    | Bugly 专业版鸿蒙产品的 AppKey。                                                   |
| `initDelay`             | `int`                   | `0`     | 延迟初始化时间，单位毫秒。                                                        |
| `enableJsCrashProtect`  | `bool`                  | `false` | 未捕获的 JS 异常是否不退出进程。                                                  |
| `buildNum`              | `String?`               | `null`  | 构建号。                                                                          |
| `userId`                | `String?`               | `null`  | 初始化时设置的用户 ID；之后可通过 `setUserId` 更新。                              |
| `deviceModel`           | `String?`               | `null`  | 初始化时设置的设备型号；之后可通过 `setDeviceModel` 更新。                        |
| `privacyInfoAuthorized` | `bool?`                 | `null`  | 初始化前设置隐私授权状态；`null` 保留 SDK 默认值，SDK 默认未授权。                |
| `enablePerfModules`     | `List<OhosPerfModule>?` | `null`  | 初始化时开启的性能模块；`null` 或空列表表示不开启。                               |
| `appVersionMode`        | `OhosAppVersionMode?`   | `null`  | App 构建类型，用于按构建类型下发控制台配置；`null` 保留 SDK 默认值（`unknown`）。 |

公共配置中的 `channel`、`version`、`deviceId` 与 `isDebugMode` 也会用于鸿蒙端；
`isDevelopmentDevice` 在鸿蒙端不生效。

#### 鸿蒙枚举

- `OhosCrashType`：`js`、`cpp`、`appFreeze`。
- `OhosPerfModule`：`jank`、`scrollJank`、`jankMetric`、`memoryMetric`、`resourceLeak`、
  `allModules`。其中 `allModules` 表示开启全部性能模块，并优先于其他枚举项。
- `OhosAppVersionMode`：`unknown`、`debug`、`gray`、`release`。

## 注意事项

- 空白可选字符串参数会被忽略；初始化必填 ID 由原生实现再次校验。非正数用户标签会被忽略。
- Dart 侧上报的异常在 Bugly 控制台归属 Flutter 异常类别，类别数值因平台而异，筛选时请注意区分。
- `runGuarded` 在每个方法通道实现实例上只安装一次全局错误处理器，并串联之前的 Platform
  dispatcher 处理器；如果传入 `onException`，Flutter 错误路径会使用它，而不再调用之前的
  Flutter 错误处理器。
- 请在真机上验证崩溃上报并结合 Bugly 控制台确认；静态分析或构建通过并不能证明数据已经成功上报。

> 如果您喜欢这个项目，请点击项目右上角的 **Star**，感谢您的支持！^_^
