part of 'flutter_tencent_bugly.dart';

abstract class FlutterTencentBuglyPlatform extends PlatformInterface {
  /// Constructs a FlutterTencentBuglyPlatform.
  FlutterTencentBuglyPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterTencentBuglyPlatform _instance = MethodChannelFlutterTencentBugly();

  /// The default instance of [FlutterTencentBuglyPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterTencentBugly].
  static FlutterTencentBuglyPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterTencentBuglyPlatform] when
  /// they register themselves.
  static set instance(FlutterTencentBuglyPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.init}
  /// 初始化腾讯 Bugly。
  ///
  /// [config] 为各平台通用的公共配置项。
  ///
  /// [android]、[ios] 与 [ohos] 分别为 Android、iOS、HarmonyOS 平台的专属配置项，
  /// 未传入对应平台的配置时，该平台不会执行初始化。
  ///
  /// HarmonyOS 接入的是 Bugly 专业版 SDK，除 [FlutterTencentBuglyOHOSConfig.appKey]
  /// 必填外，还需通过 [config] 的 `deviceId` 传入设备唯一标识（鸿蒙端必填）。
  /// {@endtemplate}
  Future<bool> init({
    FlutterTencentBuglyConfig? config,
    FlutterTencentBuglyAndroidConfig? android,
    FlutterTencentBuglyIOSConfig? ios,
    FlutterTencentBuglyOHOSConfig? ohos,
  }) {
    throw UnimplementedError('init() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setUserId}
  /// 设置用户ID
  /// {@endtemplate}
  Future<void> setUserId(String value) {
    throw UnimplementedError('setUserId() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setUserTag}
  /// 设置标签
  ///
  /// HarmonyOS 无整型标签接口，会将标签 ID 转为字符串后映射到
  /// Bugly 专业版的 `setCaseLabel`，标签需提前在管理台申请。
  /// {@endtemplate}
  Future<void> setUserTag(int value) {
    throw UnimplementedError('setUserTag() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setDeviceID}
  /// 设置设备ID
  /// {@endtemplate}
  Future<void> setDeviceID(String value) {
    throw UnimplementedError('setDeviceID() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setDeviceModel}
  /// 设置设备型号
  ///
  /// 支持 Android 与 HarmonyOS，其他平台为空操作
  /// {@endtemplate}
  Future<void> setDeviceModel(String value) {
    throw UnimplementedError('setDeviceModel() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setChannel}
  /// 设置渠道
  ///
  /// 仅支持 Android；iOS 与 HarmonyOS 仅支持初始化时通过公共配置项设置
  /// {@endtemplate}
  Future<void> setChannel(String value) {
    throw UnimplementedError('setChannel() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setVersion}
  /// 设置版本号
  ///
  /// HarmonyOS 无初始化后的版本更新接口，仅支持初始化时通过公共配置项设置
  /// {@endtemplate}
  Future<void> setVersion(String value) {
    throw UnimplementedError('setVersion() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setPackageName}
  /// 设置包名
  ///
  /// 仅支持Android
  /// {@endtemplate}
  Future<void> setPackageName(String value) {
    throw UnimplementedError('setPackageName() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.putUserData}
  /// 设置自定义的 Key-Value 数据，发生 Crash 时随之上报
  ///
  /// 最多可以有50对自定义的key-value（超过则添加失败）
  ///
  /// key限长50字节，value限长200字节，过长截断；
  /// {@endtemplate}
  Future<void> putUserData({required String key, required String value}) {
    throw UnimplementedError('putUserData() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.postException}
  /// 上报自定义异常
  ///
  /// [storeFirst] 仅 HarmonyOS 生效：为 `true` 时先同步保存到本地文件、下次启动再上报，
  /// 适用于进程可能被系统杀死的异常现场；普通场景保持默认 `false` 即时上报。
  /// {@endtemplate}
  Future<void> postException({
    required dynamic message,
    required dynamic detail,
    dynamic type,
    Map<String, dynamic>? extra,
    bool storeFirst = false,
  }) {
    throw UnimplementedError('postException() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.testJavaCrash}
  /// 主动触发一次原生 Java 崩溃，用于验证 Bugly 崩溃上报链路是否正常。
  ///
  /// 仅支持 Android，其他平台为空实现。调用后 App 会立即崩溃退出，
  /// 请仅在开发测试阶段使用，不要在生产代码中调用。
  /// {@endtemplate}
  Future<void> testJavaCrash() {
    throw UnimplementedError('testJavaCrash() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.testCrash}
  /// 主动触发一次模拟异常，用于验证 Bugly 上报链路。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。[type] 可模拟 Js 异常、Native（C++）异常或
  /// AppFreeze；其中 AppFreeze 触发后需适当滑动屏幕，系统才会判定为 Freeze。
  /// 调用后 App 可能崩溃退出，请仅在开发测试阶段使用。
  /// {@endtemplate}
  Future<void> testCrash({required OhosCrashType type}) {
    throw UnimplementedError('testCrash() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.updatePrivacyInfoAuthorized}
  /// 更新隐私授权状态，授权后 Bugly 才会采集隐私信息。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。适用于初始化之后用户才同意隐私协议的场景；
  /// 初始化前已知授权状态时，优先使用配置项
  /// `FlutterTencentBuglyOHOSConfig.privacyInfoAuthorized`。
  /// {@endtemplate}
  Future<void> updatePrivacyInfoAuthorized({required bool authorized}) {
    throw UnimplementedError('updatePrivacyInfoAuthorized() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setCrashMonitorEnabled}
  /// 质量异常监听动态开关。
  ///
  /// [isFreeze] 为 `true` 时控制 Freeze 监控，为 `false` 时控制 Crash 监控
  /// （包含 Js Crash 和 Cpp Crash）；[enabled] 表示打开或关闭。
  /// 仅支持 HarmonyOS，其他平台为空实现。
  /// {@endtemplate}
  Future<void> setCrashMonitorEnabled({required bool isFreeze, required bool enabled}) {
    throw UnimplementedError('setCrashMonitorEnabled() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setPerfMonitorsEnabled}
  /// 性能模块动态开关，可一次控制单个或多个 [OhosPerfModule]。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。
  /// {@endtemplate}
  Future<void> setPerfMonitorsEnabled({required List<OhosPerfModule> modules, required bool enabled}) {
    throw UnimplementedError('setPerfMonitorsEnabled() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.removeUserData}
  /// 移除指定 key 的自定义数据。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。空白 key 会被忽略。
  /// {@endtemplate}
  Future<void> removeUserData({required String key}) {
    throw UnimplementedError('removeUserData() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.clearUserData}
  /// 清空全部自定义数据。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。
  /// {@endtemplate}
  Future<void> clearUserData() {
    throw UnimplementedError('clearUserData() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.runGuarded}
  /// 异常上报。该方法等同于 [runZonedGuarded]。
  ///
  /// [body] 运行的内容。
  /// [onException] 自定义异常处理，可用于异常打印、双上报等定制逻辑。该字段不影响上报。
  /// [filterPattern] 针对 message 正则过滤异常上报，命中则不上报。
  /// [reportInDebugMode] 是否在调试模式也上报。
  ///
  /// 全局异常捕获回调（[FlutterError.onError] 与 [PlatformDispatcher.onError]）
  /// 仅在首次调用时安装，重复调用不会重复注册；安装前已存在的回调会被链式保留。
  /// {@endtemplate}
  void runGuarded<T>(
    ValueGetter<T> body, {
    FlutterExceptionHandler? onException,
    String? filterPattern,
    bool reportInDebugMode = false,
  }) {
    throw UnimplementedError('runGuarded() has not been implemented.');
  }
}
