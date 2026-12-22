part of 'flutter_tencent_bugly.dart';

/// [MethodChannelFlutterTencentBugly.runGuarded] 的异常处理配置。
typedef _ExceptionFilter = ({FlutterExceptionHandler? onException, String? filterPattern, bool reportInDebugMode});

/// An implementation of [FlutterTencentBuglyPlatform] that uses method channels.
class MethodChannelFlutterTencentBugly extends FlutterTencentBuglyPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final MethodChannel methodChannel = const MethodChannel('flutter_tencent_bugly');

  /// 全局异常捕获回调是否已安装，避免重复调用 [runGuarded] 时重复注册。
  bool _errorHandlersInstalled = false;

  /// 安装前的 [FlutterError.onError]，用于链式调用而非覆盖。
  FlutterExceptionHandler? _previousOnError;

  /// 安装前的 [PlatformDispatcher.onError]，用于链式调用而非覆盖。
  bool Function(Object, StackTrace)? _previousPlatformOnError;

  @override
  Future<String?> getPlatformVersion() async {
    final String? version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<bool> init({
    FlutterTencentBuglyConfig? config,
    FlutterTencentBuglyAndroidConfig? android,
    FlutterTencentBuglyIOSConfig? ios,
    FlutterTencentBuglyOHOSConfig? ohos,
  }) async {
    assert(
      (_isAndroid && android != null) ||
          (_isIOS && ios != null) ||
          (_isOHOS && ohos != null && config?.deviceId.value != null),
      'Missing required config: pass `android` when running on Android, `ios` when running on iOS, '
      'and `ohos` together with a non-blank common `config.deviceId` when running on HarmonyOS.',
    );

    /// If the operating system is not Android, iOS or HarmonyOS, return false.
    if (!_isSupportPlatform) return false;

    /// 仅合并当前平台的配置，避免另一平台的 appId 等参数覆盖本平台
    final Map<String, dynamic> map = <String, dynamic>{
      ...?config?.toJson(),
      if (_isAndroid) ...?android?.toJson(),
      if (_isIOS) ...?ios?.toJson(),
      if (_isOHOS) ...?ohos?.toJson(),
    };
    final bool? result = await methodChannel.invokeMethod('init', map);
    return result ?? false;
  }

  @override
  Future<void> setUserId(String value) async {
    if (value.isBlank) return;
    await _invoke('setUserId', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setUserTag(int value) => _invoke('setUserTag', <String, dynamic>{'value': value});

  @override
  Future<void> setDeviceID(String value) async {
    if (value.isBlank) return;
    await _invoke('setDeviceID', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setDeviceModel(String value) async {
    if ((!_isAndroid && !_isOHOS) || value.isBlank) return;
    await _invoke('setDeviceModel', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setChannel(String value) async {
    if (!_isAndroid || value.isBlank) return;
    await _invoke('setChannel', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setVersion(String value) async {
    /// HarmonyOS 仅支持初始化时配置版本号，iOS / Android 支持初始化后更新
    if ((!_isAndroid && !_isIOS) || value.isBlank) return;
    await _invoke('setVersion', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setPackageName(String value) async {
    if (!_isAndroid || value.isBlank) return;
    await _invoke('setPackageName', <String, dynamic>{'value': value});
  }

  @override
  Future<void> putUserData({required String key, required String value}) async {
    if (key.isBlank || value.isBlank) return;
    await _invoke('putUserData', <String, dynamic>{'key': key, 'value': value});
  }

  @override
  Future<void> postException({
    required dynamic message,
    required dynamic detail,
    dynamic type,
    Map<String, dynamic>? extra,
    bool storeFirst = false,
  }) => _invoke('postException', <String, dynamic>{
    'message': message.toString(),
    'detail': detail.toString(),
    'type': ?type?.toString().value,
    'data': ?extra,
    'storeFirst': storeFirst,
  });

  @override
  Future<void> postError({required Object error, StackTrace? stackTrace, Map<String, dynamic>? extra}) async {
    // Android / iOS 没有对应的 Error 对象入口，复用跨平台自定义异常通道。
    if (!_isOHOS) {
      await postException(
        message: error,
        detail: stackTrace ?? StackTrace.current,
        type: error.runtimeType,
        extra: extra,
      );
      return;
    }

    await _invoke('postError', <String, dynamic>{
      'type': error.runtimeType.toString(),
      'message': error.toString(),
      'detail': (stackTrace ?? StackTrace.current).toString(),
      'data': ?extra,
    });
  }

  @override
  Future<void> postCrashRelatedError({required dynamic message, required dynamic detail, dynamic type}) async {
    if (!_isOHOS) return;
    await _invoke('postCrashRelatedError', <String, dynamic>{
      'message': message.toString(),
      'detail': detail.toString(),
      'type': ?type?.toString().value,
    });
  }

  @override
  Future<void> testJavaCrash() async {
    if (!_isAndroid) return;
    await _invoke('testJavaCrash');
  }

  /// 鸿蒙端异常回调，由原生侧通过反向通道触发；为 null 表示未注册。
  void Function(OhosCrashEvent event)? _ohosCrashListener;

  /// 鸿蒙端 AppFreeze 回调，由原生侧通过反向通道触发；为 null 表示未注册。
  void Function()? _ohosFreezeListener;

  /// Bugly SDK 自身日志导出回调；为 null 表示停止向 Dart 转发。
  void Function(String level, String tag, String message)? _ohosLogAdapter;

  /// 反向通道处理器是否已安装，避免重复 setMethodCallHandler。
  bool _ohosHandlerInstalled = false;

  @override
  Future<void> testCrash({required OhosCrashType type}) async {
    if (!_isOHOS) return;
    await _invoke('testCrash', <String, dynamic>{'type': type.key});
  }

  @override
  Future<void> updatePrivacyInfoAuthorized({required bool authorized}) async {
    if (!_isOHOS) return;
    await _invoke('updatePrivacyInfoAuthorized', <String, dynamic>{'authorized': authorized});
  }

  @override
  Future<void> setCrashMonitorEnabled({required bool isFreeze, required bool enabled}) async {
    if (!_isOHOS) return;
    await _invoke('setCrashMonitorAble', <String, dynamic>{'isFreeze': isFreeze, 'isAble': enabled});
  }

  @override
  Future<void> setPerfMonitorsEnabled({required List<OhosPerfModule> modules, required bool enabled}) async {
    if (!_isOHOS || modules.isEmpty) return;
    await _invoke('setPerfMonitorsAble', <String, dynamic>{
      'modules': modules.map((OhosPerfModule module) => module.key).toList(),
      'isAble': enabled,
    });
  }

  @override
  void setCrashListener(void Function(OhosCrashEvent event)? listener) {
    if (!_isOHOS) return;
    _ohosCrashListener = listener;
    _ensureOhosChannelHandler();

    // 原生侧始终持有 ICrashListener 实例，通过该开关控制是否真正回传事件。
    unawaited(_invoke('setCrashListener', <String, dynamic>{'enabled': listener != null}));
  }

  @override
  void setFreezeListener(void Function()? listener) {
    if (!_isOHOS) return;
    _ohosFreezeListener = listener;
    _ensureOhosChannelHandler();

    // 原生侧始终持有 IFreezeListener 实例，通过该开关控制是否真正回传事件。
    unawaited(_invoke('setFreezeListener', <String, dynamic>{'enabled': listener != null}));
  }

  @override
  Future<void> removeUserData({required String key}) async {
    if (!_isOHOS || key.isBlank) return;
    await _invoke('removeUserData', <String, dynamic>{'key': key});
  }

  @override
  Future<void> clearUserData() async {
    if (!_isOHOS) return;
    await _invoke('clearUserData');
  }

  @override
  Future<void> setCustomFilePaths({required List<String> paths}) async {
    if (!_isOHOS) return;
    final List<String> validPaths = paths.where((String path) => !path.isBlank).toList();
    if (validPaths.isEmpty) return;
    await _invoke('setCustomFilePaths', <String, dynamic>{'paths': validPaths});
  }

  @override
  Future<void> enterScene({required String sceneName}) async {
    if (!_isOHOS || sceneName.isBlank) return;
    await _invoke('enterScene', <String, dynamic>{'sceneName': sceneName});
  }

  @override
  Future<void> exitScene({required String sceneName}) async {
    if (!_isOHOS || sceneName.isBlank) return;
    await _invoke('exitScene', <String, dynamic>{'sceneName': sceneName});
  }

  @override
  Future<void> setDeleteFaultLogFileAfterUpload({required bool shouldDelete}) async {
    if (!_isOHOS) return;
    await _invoke('setDeleteFaultLogFileAfterUpload', <String, dynamic>{'shouldDelete': shouldDelete});
  }

  @override
  Future<void> stopAllPerfMonitors() async {
    if (!_isOHOS) return;
    await _invoke('stopAllPerfMonitors');
  }

  @override
  Future<void> setCaseLabels({required List<String> labels}) async {
    if (!_isOHOS) return;
    final List<String> validLabels = labels.where((String label) => !label.isBlank).toList();
    // 全为空白且入参非空视为误传，忽略；传入空列表则用于清空已有标签。
    if (validLabels.isEmpty && labels.isNotEmpty) return;
    await _invoke('setCaseLabels', <String, dynamic>{'labels': validLabels});
  }

  @override
  void setLogAdapter(void Function(String level, String tag, String message)? adapter) {
    if (!_isOHOS) return;
    _ohosLogAdapter = adapter;
    _ensureOhosChannelHandler();

    // 原生侧只安装一次适配器，之后由 enabled 开关决定是否真正回传。
    unawaited(_invoke('setLogAdapter', <String, dynamic>{'enabled': adapter != null}));
  }

  @override
  Future<bool> postLastExitReason({String? abilityName}) async {
    if (!_isOHOS) return false;
    final bool? result = await methodChannel.invokeMethod<bool>('postLastExitReason', <String, dynamic>{
      'abilityName': ?abilityName.value,
    });
    return result ?? false;
  }

  /// 注册原生 -> Dart 反向通道处理器，Crash / Freeze / SDK 日志共用同一个 channel。
  void _ensureOhosChannelHandler() {
    if (_ohosHandlerInstalled) return;
    _ohosHandlerInstalled = true;
    methodChannel.setMethodCallHandler(_handleNativeCall);
  }

  /// 处理原生 -> Dart 的反向通道调用，分发异常、Freeze 与 SDK 日志事件。
  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onOhosCrashEvent') {
      final Map<dynamic, dynamic> args = call.arguments as Map<dynamic, dynamic>;
      _ohosCrashListener?.call(
        OhosCrashEvent(
          kind: args['kind'] as String,
          crashType: args['crashType'] as String,
          crashName: args['crashName'] as String,
          crashMsg: (args['crashMsg'] as String?) ?? '',
          crashStack: (args['crashStack'] as String?) ?? '',
        ),
      );
    } else if (call.method == 'onOhosFreeze') {
      _ohosFreezeListener?.call();
    } else if (call.method == 'onOhosLog') {
      final Map<dynamic, dynamic> args = call.arguments as Map<dynamic, dynamic>;
      _ohosLogAdapter?.call(
        args['level'] as String,
        (args['tag'] as String?) ?? '',
        (args['message'] as String?) ?? '',
      );
    }
    return null;
  }

  /// 统一的通道调用入口：不支持的平台直接跳过，不再向原生侧发消息。
  Future<void> _invoke(String method, [Map<String, dynamic>? arguments]) async {
    if (!_isSupportPlatform) return;
    await methodChannel.invokeMethod<void>(method, arguments);
  }

  @override
  void runGuarded<T>(
    ValueGetter<T> body, {
    FlutterExceptionHandler? onException,
    String? filterPattern,
    bool reportInDebugMode = false,
  }) {
    if (_isSupportPlatform) {
      final _ExceptionFilter filter = (
        onException: onException,
        filterPattern: filterPattern,
        reportInDebugMode: reportInDebugMode,
      );
      _installErrorHandlers(filter);
      runZonedGuarded<T>(
        body,
        (Object error, StackTrace stackTrace) =>
            _handleException(FlutterErrorDetails(exception: error, stack: stackTrace), filter),
      );
    } else {
      body.call();
    }
  }

  /// 安装全局异常捕获回调，捕获框架异常与逃逸出 [Zone] 的未处理异常。
  void _installErrorHandlers(_ExceptionFilter filter) {
    if (_errorHandlersInstalled) return;
    _errorHandlersInstalled = true;

    /// Capture errors reported by the Flutter framework, chaining the
    /// previously registered handler instead of replacing it.
    _previousOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) => _handleException(details, filter);

    /// Capture errors that escape the [Zone] and reach the root isolate,
    /// e.g. errors thrown from native platform channel callbacks.
    _previousPlatformOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
      _handleException(FlutterErrorDetails(exception: error, stack: stackTrace), filter);
      return _previousPlatformOnError?.call(error, stackTrace) ?? true;
    };
  }

  /// 先执行自定义异常处理，再按条件过滤并上报异常。
  void _handleException(FlutterErrorDetails details, _ExceptionFilter filter) {
    /// 自定义异常处理，可用于异常打印、双上报等定制逻辑。该字段不影响上报。
    (filter.onException ?? _previousOnError ?? FlutterError.presentError).call(details);

    final Object error = details.exception;

    /// 不上报的规则判断
    final String? pattern = filter.filterPattern;
    if ((!filter.reportInDebugMode && kDebugMode) || (pattern != null && RegExp(pattern).hasMatch(error.toString()))) {
      return;
    }
    postException(type: error.runtimeType, message: error, detail: details.stack ?? StackTrace.current);
  }

  /// 判断是否是支持的平台
  bool get _isSupportPlatform => _isAndroid || _isIOS || _isOHOS;

  /// Whether the operating system is a version of [Android](https://www.android.com/).
  final bool _isAndroid = defaultTargetPlatform == TargetPlatform.android;

  /// Whether the operating system is a version of [iOS](https://www.apple.com/ios/).
  final bool _isIOS = defaultTargetPlatform == TargetPlatform.iOS;

  /// 仅供测试：覆盖 HarmonyOS 平台判定。
  /// 鸿蒙用 dart:io 平台字符串识别，[debugDefaultTargetPlatformOverride] 无法模拟。
  @visibleForTesting
  static bool? ohosPlatformOverride;

  /// Whether the operating system is HarmonyOS / OpenHarmony.
  ///
  /// 标准 Flutter 的 [TargetPlatform] 暂无 ohos 枚举，这里与 flutter_ohos 生态
  /// 的通用做法保持一致，通过 dart:io 的平台字符串判断（flutter_ohos 下返回 `ohos`）。
  final bool _isOHOS = ohosPlatformOverride ?? Platform.operatingSystem == 'ohos';
}
