/// @Describe: 配置项
///
/// @Author: LiWeNHuI
/// @Date: 2026/9/22

library;

import 'package:flutter/foundation.dart';

import 'extension_string.dart';
import 'ohos_types.dart';

abstract class FlutterTencentBuglyBaseConfig {
  const FlutterTencentBuglyBaseConfig({required this.appId});

  /// 注册产品时申请的 AppID
  final String appId;

  /// 参数
  Map<String, dynamic> toJson() => <String, dynamic>{'appId': appId};
}

/// Android 配置项
class FlutterTencentBuglyAndroidConfig extends FlutterTencentBuglyBaseConfig {
  const FlutterTencentBuglyAndroidConfig({
    required super.appId,
    this.packageName,
    this.deviceModel,
    this.reportDelay = 0,
    this.enableCatchAnrTrace = false,
    this.enableRecordAnrMainStack = true,
    this.enablePersonalInfoCollect = true,
    this.enableAnrProcessInfoCollect = true,
    this.enableAllThreadStackOnCrash = true,
    this.enableAllThreadStackOnAnr = true,
  });

  /// 包名
  final String? packageName;

  /// 设备型号
  final String? deviceModel;

  /// 初始化延迟间隔，单位为秒
  final int reportDelay;

  /// 设置 ANR 时是否获取系统trace文件，默认关闭
  final bool enableCatchAnrTrace;

  /// 设置是否获取ANR过程中的主线程堆栈，默认开启
  final bool enableRecordAnrMainStack;

  /// 是否采集手机型号、系统版本等个人信息，默认开启。
  /// 关闭后相关字段将以 unknow 填充
  final bool enablePersonalInfoCollect;

  /// ANR 判断时是否获取当前 App 的进程状态信息，默认开启。
  /// 关闭后 ANR 判断会受到一定影响
  final bool enableAnrProcessInfoCollect;

  /// 发生 Crash 时是否获取全部线程堆栈，默认开启。
  /// 抓取全部堆栈的系统接口可能引起 crash，建议只对少量用户关闭/灰度
  final bool enableAllThreadStackOnCrash;

  /// 发生 ANR 时是否获取全部线程堆栈，默认开启。
  /// 抓取全部堆栈的系统接口可能引起 crash，建议只对少量用户关闭/灰度
  final bool enableAllThreadStackOnAnr;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ...super.toJson(),
    'packageName': ?packageName.value,
    'deviceModel': ?deviceModel.value,
    'reportDelay': reportDelay,
    'enableCatchAnrTrace': enableCatchAnrTrace,
    'enableRecordAnrMainStack': enableRecordAnrMainStack,
    'enablePersonalInfoCollect': enablePersonalInfoCollect,
    'enableAnrProcessInfoCollect': enableAnrProcessInfoCollect,
    'enableAllThreadStackOnCrash': enableAllThreadStackOnCrash,
    'enableAllThreadStackOnAnr': enableAllThreadStackOnAnr,
  };
}

/// iOS 配置项
class FlutterTencentBuglyIOSConfig extends FlutterTencentBuglyBaseConfig {
  const FlutterTencentBuglyIOSConfig({
    required super.appId,
    this.blockMonitorEnable = true,
    this.blockMonitorTimeout = 3,
    this.symbolicateInProcessEnable = true,
    this.unexpectedTerminatingDetectionEnable = true,
    this.viewControllerTrackingEnable = true,
    this.enableAllPersonalInfoCollection,
    this.enableSystemVersion,
    this.enableSystemVersionCode,
    this.enableDeviceModel,
    this.enableFreeMemory,
    this.enableDiskSpace,
    this.enableNetworkType,
    this.enableCpuInfo,
    this.enableProcessMemory,
    this.enableJailbreakStatus,
    this.enableCountryCode,
    this.excludeModuleFilter,
    this.cppNewOptEnable,
    this.crashAbortTimeout,
    this.crashServerUrl,
    this.customizedBundleIdentifier,
  });

  /// 卡顿监控开关，默认开启
  final bool blockMonitorEnable;

  /// 卡顿监控判断间隔，单位为秒
  final int blockMonitorTimeout;

  /// 进程内还原开关，默认开启
  final bool symbolicateInProcessEnable;

  /// 非正常退出事件记录开关，默认开启
  final bool unexpectedTerminatingDetectionEnable;

  /// 页面信息记录开关，默认开启
  final bool viewControllerTrackingEnable;

  /// 个人信息采集总开关，映射 `-[BuglyConfig setEnableAllPersonalInfoCollection:]`。
  ///
  /// 为 null 时不调用原生接口，保留 SDK 默认值（全部采集）；
  /// 原生侧先应用总开关，再应用下方各单项开关，因此单项的非空值会覆盖总开关。
  /// 所有采集开关仅在 SDK 初始化前调用生效。
  final bool? enableAllPersonalInfoCollection;

  /// 是否采集操作系统版本，默认采集。null 表示保留 SDK 默认值
  final bool? enableSystemVersion;

  /// 是否采集操作系统内部版本号（Build），默认采集。null 表示保留 SDK 默认值
  final bool? enableSystemVersionCode;

  /// 是否采集设备型号，默认采集。null 表示保留 SDK 默认值
  final bool? enableDeviceModel;

  /// 是否采集剩余内存/总内存，默认采集。null 表示保留 SDK 默认值
  final bool? enableFreeMemory;

  /// 是否采集剩余磁盘空间，默认采集。null 表示保留 SDK 默认值
  final bool? enableDiskSpace;

  /// 是否采集网络/WiFi 状态，默认采集。null 表示保留 SDK 默认值
  final bool? enableNetworkType;

  /// 是否采集 CPU 属性，默认采集。null 表示保留 SDK 默认值
  final bool? enableCpuInfo;

  /// 是否采集运行时进程内存状态（占用内存、虚拟内存），默认采集。null 表示保留 SDK 默认值
  final bool? enableProcessMemory;

  /// 是否采集越狱状态，默认采集。null 表示保留 SDK 默认值
  final bool? enableJailbreakStatus;

  /// 是否采集地区编码，默认采集。null 表示保留 SDK 默认值
  final bool? enableCountryCode;

  /// 崩溃数据过滤器：崩溃堆栈的模块名包含其中任一关键字时不上报。
  /// 为 null 时不过滤
  final List<String>? excludeModuleFilter;

  /// C++ 异常新捕获方式开关，SDK 默认开启。null 表示保留 SDK 默认值
  final bool? cppNewOptEnable;

  /// 崩溃退出超时时间，单位秒，SDK 默认 5 秒；设为 0 表示不自动 abort 进程。
  /// 为 null 时保留 SDK 默认值
  final int? crashAbortTimeout;

  /// 自定义联网、崩溃上报域名。为 null 时使用 SDK 默认域名
  final String? crashServerUrl;

  /// 自定义 Bundle Identifier，用于后台按异常类型聚合展示。为 null 时使用 Info.plist 中的值
  final String? customizedBundleIdentifier;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ...super.toJson(),
    'blockMonitorEnable': blockMonitorEnable,
    'blockMonitorTimeout': blockMonitorTimeout,
    'symbolicateInProcessEnable': symbolicateInProcessEnable,
    'unexpectedTerminatingDetectionEnable': unexpectedTerminatingDetectionEnable,
    'viewControllerTrackingEnable': viewControllerTrackingEnable,
    'enableAllPersonalInfoCollection': ?enableAllPersonalInfoCollection,
    'enableSystemVersion': ?enableSystemVersion,
    'enableSystemVersionCode': ?enableSystemVersionCode,
    'enableDeviceModel': ?enableDeviceModel,
    'enableFreeMemory': ?enableFreeMemory,
    'enableDiskSpace': ?enableDiskSpace,
    'enableNetworkType': ?enableNetworkType,
    'enableCpuInfo': ?enableCpuInfo,
    'enableProcessMemory': ?enableProcessMemory,
    'enableJailbreakStatus': ?enableJailbreakStatus,
    'enableCountryCode': ?enableCountryCode,
    'excludeModuleFilter': ?excludeModuleFilter,
    'cppNewOptEnable': ?cppNewOptEnable,
    'crashAbortTimeout': ?crashAbortTimeout,
    'crashServerUrl': ?crashServerUrl.value,
    'customizedBundleIdentifier': ?customizedBundleIdentifier.value,
  };
}

/// HarmonyOS 配置项
///
/// 鸿蒙端接入的是 Bugly 专业版 SDK，除 [appId] 外还必须提供 [appKey]，
/// 且公共配置中的 `deviceId` 为必填项。
class FlutterTencentBuglyOHOSConfig extends FlutterTencentBuglyBaseConfig {
  const FlutterTencentBuglyOHOSConfig({
    required super.appId,
    required this.appKey,
    this.initDelay = 0,
    this.enableJsCrashProtect = false,
    this.buildNum,
    this.userId,
    this.deviceModel,
    this.privacyInfoAuthorized,
    this.enablePerfModules,
    this.appVersionMode,
    this.sdkLogMode,
  });

  /// Bugly 专业版产品的 AppKey，鸿蒙端必填
  final String appKey;

  /// 初始化时设置的用户 ID；为 null 时不设置（SDK 默认空串）。
  /// 初始化之后如需更新，使用 `FlutterTencentBugly.setUserId`。
  final String? userId;

  /// 初始化时设置的设备型号；为 null 时不设置（SDK 默认取系统机型）。
  /// 初始化之后如需更新，使用 `FlutterTencentBugly.setDeviceModel`。
  final String? deviceModel;

  /// 延迟初始化时间，单位为毫秒
  final int initDelay;

  /// 未捕获的 Js 异常是否不退出进程，默认关闭
  final bool enableJsCrashProtect;

  /// 构建号
  final String? buildNum;

  /// 用户是否已授权隐私协议，映射原生 `BuglyBuilder.enablePrivacyInfoAuthorized`。
  ///
  /// 原生 SDK 默认 `false`（未授权时不采集隐私信息）；为 null 时不设置该字段，保留 SDK 默认值。
  /// 初始化之后授权状态发生变化时，可改用运行时接口
  /// `FlutterTencentBugly.updatePrivacyInfoAuthorized` 更新。
  final bool? privacyInfoAuthorized;

  /// 开启的性能监控模块，映射原生 `BuglyBuilder.enablePerfModules`；
  /// 为 null 时不开启任何性能模块（SDK 默认值）。
  ///
  /// 仅在初始化时开启模块还不够，还需在 Bugly 管理台为对应模块配置采样率，模块才会真正采集上报。
  final List<OhosPerfModule>? enablePerfModules;

  /// App 构建类型，映射原生 `BuglyBuilder.appVersionMode`，支持按构建类型下发不同配置。
  /// 为 null 时保留 SDK 默认值（Unknown）
  final OhosAppVersionMode? appVersionMode;

  /// Bugly SDK 自身日志开关，映射原生 `BuglyBuilder.sdkLogMode`。
  /// 适用于线上关闭 debugMode 但仍希望打印 Bugly SDK 日志的场景；为 null 时保留 SDK 默认值（关闭）
  final bool? sdkLogMode;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ...super.toJson(),
    'appKey': appKey,
    'initDelay': initDelay,
    'enableJsCrashProtect': enableJsCrashProtect,
    'buildNum': ?buildNum.value,
    'userId': ?userId.value,
    'deviceModel': ?deviceModel.value,
    'privacyInfoAuthorized': ?privacyInfoAuthorized,
    'enablePerfModules': ?enablePerfModules?.map((OhosPerfModule module) => module.key).toList(),
    'appVersionMode': ?appVersionMode?.key,
    'sdkLogMode': ?sdkLogMode,
  };
}

/// 公共配置项
class FlutterTencentBuglyConfig {
  const FlutterTencentBuglyConfig({
    this.isDebugMode = kDebugMode,
    this.isDevelopmentDevice = false,
    this.channel,
    this.version,
    this.deviceId,
  });

  /// SDK Debug信息开关, 默认关闭
  final bool isDebugMode;

  /// 是否开发设备, 默认关闭
  final bool isDevelopmentDevice;

  /// 渠道
  final String? channel;

  /// 版本号
  final String? version;

  /// 设备唯一标识
  final String? deviceId;

  /// 参数
  Map<String, dynamic> toJson() => <String, dynamic>{
    'isDebugMode': isDebugMode,
    'isDevelopmentDevice': isDevelopmentDevice,
    'channel': ?channel.value,
    'version': ?version.value,
    'deviceId': ?deviceId.value,
  };
}
