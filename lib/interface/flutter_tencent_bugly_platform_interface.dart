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

  /// {@template plugin.flutter_tencent_bugly.postError}
  /// 上报一个已捕获的 Dart 异常对象。
  ///
  /// HarmonyOS 映射原生 `Bugly.postError`；Android / iOS 退化为 [postException]。
  /// [stackTrace] 为异常堆栈；未传时使用当前调用栈。[extra] 会序列化为 JSON
  /// 并作为 HarmonyOS 的 `extraData` 附件；不需要先调用 `toString()`。
  /// {@endtemplate}
  Future<void> postError({required Object error, StackTrace? stackTrace, Map<String, dynamic>? extra}) {
    throw UnimplementedError('postError() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.postCrashRelatedError}
  /// 上报一条与 Crash 关联的自定义错误，映射 HarmonyOS 0.7.2 的
  /// `Bugly.postCrashRelatedError(name, message, stack)`。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。[type]、[message] 与 [detail] 对应原生
  /// 的 name、message、stack；三者任一为空白时原生会忽略本次上报。
  /// {@endtemplate}
  Future<void> postCrashRelatedError({required dynamic message, required dynamic detail, dynamic type}) {
    throw UnimplementedError('postCrashRelatedError() has not been implemented.');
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

  /// {@template plugin.flutter_tencent_bugly.setCrashListener}
  /// 注册异常回调，原生发生 Js / Cpp Crash 或收到 HiAppEvent 异常事件时，
  /// 会通过 [listener] 回调 [OhosCrashEvent]；传入 `null` 可取消回调。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。注意异常现场回调的送达时机不保证稳定，
  /// 回调内请勿执行复杂操作。
  /// {@endtemplate}
  void setCrashListener(void Function(OhosCrashEvent event)? listener) {
    throw UnimplementedError('setCrashListener() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setFreezeListener}
  /// 注册 AppFreeze 回调，原生触发 Freeze 时通知 Dart；传入 `null` 取消回调。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。与 [setCrashListener] 不同，该回调没有
  /// 异常类型、名称与堆栈参数；请勿在回调内执行复杂操作。
  /// {@endtemplate}
  void setFreezeListener(void Function()? listener) {
    throw UnimplementedError('setFreezeListener() has not been implemented.');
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

  /// {@template plugin.flutter_tencent_bugly.setCustomFilePaths}
  /// 设置随 Crash / Freeze 上报的业务自定义附件路径。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。附件在异常重启进程后打包上传，后台展示为
  /// `custom_log.gzip`；路径数组总长度需在 1024 字符以内，且最多 64 个键值对。
  /// 空白路径会被过滤，列表为空时不发起调用。
  /// {@endtemplate}
  Future<void> setCustomFilePaths({required List<String> paths}) {
    throw UnimplementedError('setCustomFilePaths() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.enterScene}
  /// 进入自定义场景，用于异常时的场景字段与性能指标下钻。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。需与 [exitScene] 成对使用；
  /// 多次进入会覆盖之前的场景名称。空白名称会被忽略。
  /// {@endtemplate}
  Future<void> enterScene({required String sceneName}) {
    throw UnimplementedError('enterScene() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.exitScene}
  /// 退出自定义场景，名称需与 [enterScene] 传入的一致，否则不会退出。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。空白名称会被忽略。
  /// {@endtemplate}
  Future<void> exitScene({required String sceneName}) {
    throw UnimplementedError('exitScene() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setDeleteFaultLogFileAfterUpload}
  /// 设置 Bugly 上报完系统 FaultLog 附件后是否删除原文件。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。SDK 默认上报后删除；如业务希望自行管理
  /// FaultLog 文件，可设为 `false`，但需注意系统缓存区写满后可能影响后续 FaultLog 生成。
  /// {@endtemplate}
  Future<void> setDeleteFaultLogFileAfterUpload({required bool shouldDelete}) {
    throw UnimplementedError('setDeleteFaultLogFileAfterUpload() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.stopAllPerfMonitors}
  /// 停止全部性能监控模块。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。之后可通过
  /// [setPerfMonitorsEnabled] 重新开启指定模块。
  /// {@endtemplate}
  Future<void> stopAllPerfMonitors() {
    throw UnimplementedError('stopAllPerfMonitors() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setCaseLabels}
  /// 设置个例标签，标签 ID 需先在 Bugly 管理台「设置 → 产品配置 → 标签」中申请。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。重复调用会覆盖上一次设置的全部标签；
  /// 传入空列表可清空标签。与 [setUserTag] 的整型标签映射不同，这里直接使用
  /// 专业版 `setCaseLabel` 的字符串标签 ID。
  /// {@endtemplate}
  Future<void> setCaseLabels({required List<String> labels}) {
    throw UnimplementedError('setCaseLabels() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.setLogAdapter}
  /// 将 Bugly SDK 自身日志导出到 Dart，由业务自行打印或接入日志系统。
  ///
  /// 仅支持 HarmonyOS，其他平台为空实现。[adapter] 的三个参数依次为级别
  /// （`debug` / `info` / `warn` / `error` / `fatal`）、tag 与日志内容；
  /// 传入 `null` 停止向 Dart 转发。**需在 [init] 之前调用**，初始化后设置可能不生效。
  /// {@endtemplate}
  void setLogAdapter(void Function(String level, String tag, String message)? adapter) {
    throw UnimplementedError('setLogAdapter() has not been implemented.');
  }

  /// {@template plugin.flutter_tencent_bugly.postLastExitReason}
  /// 上报一条进程退出原因，需在 [init] 完成后调用。
  ///
  /// 仅支持 HarmonyOS，其他平台返回 `false`。[abilityName] 缺省时使用当前已绑定的
  /// UIAbility 名称。由于 `AbilityConstant.LaunchParam` 只能在宿主
  /// `EntryAbility.onCreate(want, launchParam)` 中取得，宿主需先调用一次
  /// 插件类的静态方法 `FlutterTencentBuglyPlugin.setLaunchParam(launchParam)`。
  ///
  /// 返回值表示是否已调用原生接口：缺少 abilityName / launchParam 或平台不支持时
  /// 返回 `false`，不代表数据已经完成上报。
  /// {@endtemplate}
  Future<bool> postLastExitReason({String? abilityName}) {
    throw UnimplementedError('postLastExitReason() has not been implemented.');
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
