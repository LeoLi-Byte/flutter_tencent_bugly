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

  /// {@macro plugin.flutter_tencent_bugly.postError}
  static Future<void> postError({required Object error, StackTrace? stackTrace, Map<String, dynamic>? extra}) =>
      FlutterTencentBuglyPlatform.instance.postError(error: error, stackTrace: stackTrace, extra: extra);

  /// {@macro plugin.flutter_tencent_bugly.postCrashRelatedError}
  static Future<void> postCrashRelatedError({required dynamic message, required dynamic detail, dynamic type}) =>
      FlutterTencentBuglyPlatform.instance.postCrashRelatedError(message: message, detail: detail, type: type);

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

  /// {@macro plugin.flutter_tencent_bugly.setCrashListener}
  static void setCrashListener(void Function(OhosCrashEvent event)? listener) =>
      FlutterTencentBuglyPlatform.instance.setCrashListener(listener);

  /// {@macro plugin.flutter_tencent_bugly.setFreezeListener}
  static void setFreezeListener(void Function()? listener) =>
      FlutterTencentBuglyPlatform.instance.setFreezeListener(listener);

  /// {@macro plugin.flutter_tencent_bugly.removeUserData}
  static Future<void> removeUserData({required String key}) =>
      FlutterTencentBuglyPlatform.instance.removeUserData(key: key);

  /// {@macro plugin.flutter_tencent_bugly.clearUserData}
  static Future<void> clearUserData() => FlutterTencentBuglyPlatform.instance.clearUserData();

  /// {@macro plugin.flutter_tencent_bugly.setCustomFilePaths}
  static Future<void> setCustomFilePaths({required List<String> paths}) =>
      FlutterTencentBuglyPlatform.instance.setCustomFilePaths(paths: paths);

  /// {@macro plugin.flutter_tencent_bugly.enterScene}
  static Future<void> enterScene({required String sceneName}) =>
      FlutterTencentBuglyPlatform.instance.enterScene(sceneName: sceneName);

  /// {@macro plugin.flutter_tencent_bugly.exitScene}
  static Future<void> exitScene({required String sceneName}) =>
      FlutterTencentBuglyPlatform.instance.exitScene(sceneName: sceneName);

  /// {@macro plugin.flutter_tencent_bugly.setDeleteFaultLogFileAfterUpload}
  static Future<void> setDeleteFaultLogFileAfterUpload({required bool shouldDelete}) =>
      FlutterTencentBuglyPlatform.instance.setDeleteFaultLogFileAfterUpload(shouldDelete: shouldDelete);

  /// {@macro plugin.flutter_tencent_bugly.stopAllPerfMonitors}
  static Future<void> stopAllPerfMonitors() => FlutterTencentBuglyPlatform.instance.stopAllPerfMonitors();

  /// {@macro plugin.flutter_tencent_bugly.setCaseLabels}
  static Future<void> setCaseLabels({required List<String> labels}) =>
      FlutterTencentBuglyPlatform.instance.setCaseLabels(labels: labels);

  /// {@macro plugin.flutter_tencent_bugly.setLogAdapter}
  static void setLogAdapter(void Function(String level, String tag, String message)? adapter) =>
      FlutterTencentBuglyPlatform.instance.setLogAdapter(adapter);

  /// {@macro plugin.flutter_tencent_bugly.postLastExitReason}
  static Future<bool> postLastExitReason({String? abilityName}) =>
      FlutterTencentBuglyPlatform.instance.postLastExitReason(abilityName: abilityName);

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
