library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tencent_bugly/src/extension_string.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../src/config.dart';
import '../src/ohos_types.dart';

part 'flutter_tencent_bugly_method_channel.dart';

part 'flutter_tencent_bugly_platform_interface.dart';

class FlutterTencentBugly {
  Future<String?> getPlatformVersion() {
    return FlutterTencentBuglyPlatform.instance.getPlatformVersion();
  }

  /// {@macro plugin.flutter_tencent_bugly.init}
  static Future<bool> init({
    FlutterTencentBuglyConfig? config,
    FlutterTencentBuglyAndroidConfig? android,
    FlutterTencentBuglyIOSConfig? ios,
    FlutterTencentBuglyOHOSConfig? ohos,
  }) => FlutterTencentBuglyPlatform.instance.init(config: config, android: android, ios: ios, ohos: ohos);

  /// {@macro plugin.flutter_tencent_bugly.setUserId}
  static Future<void> setUserId(String value) => FlutterTencentBuglyPlatform.instance.setUserId(value);

  /// {@macro plugin.flutter_tencent_bugly.setUserTag}
  static Future<void> setUserTag(int value) => FlutterTencentBuglyPlatform.instance.setUserTag(value);

  /// {@macro plugin.flutter_tencent_bugly.setDeviceID}
  static Future<void> setDeviceID(String value) => FlutterTencentBuglyPlatform.instance.setDeviceID(value);

  /// {@macro plugin.flutter_tencent_bugly.setDeviceModel}
  static Future<void> setDeviceModel(String value) => FlutterTencentBuglyPlatform.instance.setDeviceModel(value);

  /// {@macro plugin.flutter_tencent_bugly.setChannel}
  static Future<void> setChannel(String value) => FlutterTencentBuglyPlatform.instance.setChannel(value);

  /// {@macro plugin.flutter_tencent_bugly.setVersion}
  static Future<void> setVersion(String value) => FlutterTencentBuglyPlatform.instance.setVersion(value);

  /// {@macro plugin.flutter_tencent_bugly.setPackageName}
  static Future<void> setPackageName(String value) => FlutterTencentBuglyPlatform.instance.setPackageName(value);

  /// {@macro plugin.flutter_tencent_bugly.putUserData}
  static Future<void> putUserData({required String key, required String value}) =>
      FlutterTencentBuglyPlatform.instance.putUserData(key: key, value: value);

  /// {@macro plugin.flutter_tencent_bugly.postException}
  static Future<void> postException({
    required dynamic message,
    required dynamic detail,
    dynamic type,
    Map<String, dynamic>? extra,
    bool storeFirst = false,
  }) => FlutterTencentBuglyPlatform.instance.postException(
    message: message,
    detail: detail,
    type: type,
    extra: extra,
    storeFirst: storeFirst,
  );

  /// {@macro plugin.flutter_tencent_bugly.testJavaCrash}
  static Future<void> testJavaCrash() => FlutterTencentBuglyPlatform.instance.testJavaCrash();

  /// {@macro plugin.flutter_tencent_bugly.testCrash}
  static Future<void> testCrash({required OhosCrashType type}) =>
      FlutterTencentBuglyPlatform.instance.testCrash(type: type);

  /// {@macro plugin.flutter_tencent_bugly.updatePrivacyInfoAuthorized}
  static Future<void> updatePrivacyInfoAuthorized({required bool authorized}) =>
      FlutterTencentBuglyPlatform.instance.updatePrivacyInfoAuthorized(authorized: authorized);

  /// {@macro plugin.flutter_tencent_bugly.setCrashMonitorEnabled}
  static Future<void> setCrashMonitorEnabled({required bool isFreeze, required bool enabled}) =>
      FlutterTencentBuglyPlatform.instance.setCrashMonitorEnabled(isFreeze: isFreeze, enabled: enabled);

  /// {@macro plugin.flutter_tencent_bugly.setPerfMonitorsEnabled}
  static Future<void> setPerfMonitorsEnabled({required List<OhosPerfModule> modules, required bool enabled}) =>
      FlutterTencentBuglyPlatform.instance.setPerfMonitorsEnabled(modules: modules, enabled: enabled);

  /// {@macro plugin.flutter_tencent_bugly.removeUserData}
  static Future<void> removeUserData({required String key}) =>
      FlutterTencentBuglyPlatform.instance.removeUserData(key: key);

  /// {@macro plugin.flutter_tencent_bugly.clearUserData}
  static Future<void> clearUserData() => FlutterTencentBuglyPlatform.instance.clearUserData();

  /// {@macro plugin.flutter_tencent_bugly.runGuarded}
  static void runGuarded<T>(
    ValueGetter<T> body, {
    FlutterExceptionHandler? onException,
    String? filterPattern,
    bool reportInDebugMode = false,
  }) => FlutterTencentBuglyPlatform.instance.runGuarded(
    body,
    onException: onException,
    filterPattern: filterPattern,
    reportInDebugMode: reportInDebugMode,
  );
}
