part of 'flutter_tencent_bugly.dart';

/// [MethodChannelFlutterTencentBugly.runGuarded] 的异常处理配置。
typedef _ExceptionFilter = ({FlutterExceptionHandler? onException, RegExp? filterRegExp, bool reportInDebugMode});

/// An implementation of [FlutterTencentBuglyPlatform] that uses method channels.
class MethodChannelFlutterTencentBugly extends FlutterTencentBuglyPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final MethodChannel methodChannel = const MethodChannel('flutter_tencent_bugly');

  /// 全局异常捕获回调是否已安装，避免重复调用 [runGuarded] 时重复注册。
  bool _errorHandlersInstalled = false;

  /// 最近一次 [runGuarded] 的过滤配置。处理器只安装一次，但重复调用时应使用新配置。
  late _ExceptionFilter _globalExceptionFilter;

  /// 安装前的 [FlutterError.onError]，用于链式调用而非覆盖。
  FlutterExceptionHandler? _previousOnError;

  /// 安装前的 [PlatformDispatcher.onError]，用于链式调用而非覆盖。
  bool Function(Object, StackTrace)? _previousPlatformOnError;

  @override
  Future<String?> getPlatformVersion() => methodChannel.invokeMethod<String>('getPlatformVersion');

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
  Future<void> setUserId(String value) => _invokeString('setUserId', value);

  @override
  Future<void> setUserTag(int value) {
    if (value <= 0) return Future<void>.value();
    return _invoke('setUserTag', <String, dynamic>{'value': value});
  }

  @override
  Future<void> setDeviceID(String value) => _invokeString('setDeviceID', value);

  @override
  Future<void> setDeviceModel(String value) => _invokeString('setDeviceModel', value, enabled: _isAndroid || _isOHOS);

  @override
  Future<void> setChannel(String value) => _invokeString('setChannel', value, enabled: _isAndroid);

  @override
  Future<void> setVersion(String value) => _invokeString('setVersion', value, enabled: _isAndroid || _isIOS);

  @override
  Future<void> setPackageName(String value) => _invokeString('setPackageName', value, enabled: _isAndroid);

  @override
  Future<void> putUserData({required String key, required String value}) {
    if (key.isBlank || value.isBlank) return Future<void>.value();
    return _invoke('putUserData', <String, dynamic>{'key': key, 'value': value});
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
  Future<void> testJavaCrash() {
    if (!_isAndroid) return Future<void>.value();
    return _invoke('testJavaCrash');
  }

  @override
  Future<void> testCrash({required OhosCrashType type}) =>
      _invokeOhos('testCrash', <String, dynamic>{'type': type.key});

  @override
  Future<void> updatePrivacyInfoAuthorized({required bool authorized}) =>
      _invokeOhos('updatePrivacyInfoAuthorized', <String, dynamic>{'authorized': authorized});

  @override
  Future<void> setCrashMonitorEnabled({required bool isFreeze, required bool enabled}) =>
      _invokeOhos('setCrashMonitorAble', <String, dynamic>{'isFreeze': isFreeze, 'isAble': enabled});

  @override
  Future<void> setPerfMonitorsEnabled({required List<OhosPerfModule> modules, required bool enabled}) {
    if (modules.isEmpty) return Future<void>.value();
    return _invokeOhos('setPerfMonitorsAble', <String, dynamic>{
      'modules': modules.map((OhosPerfModule module) => module.key).toList(),
      'isAble': enabled,
    });
  }

  @override
  Future<void> removeUserData({required String key}) {
    if (key.isBlank) return Future<void>.value();
    return _invokeOhos('removeUserData', <String, dynamic>{'key': key});
  }

  @override
  Future<void> clearUserData() => _invokeOhos('clearUserData');

  /// 校验字符串参数与可选的平台开关，并统一按 `value` 键发送。
  Future<void> _invokeString(String method, String value, {bool enabled = true}) {
    if (!enabled || value.isBlank) return Future<void>.value();
    return _invoke(method, <String, dynamic>{'value': value});
  }

  /// 统一的通道调用入口：不支持的平台直接跳过，不再向原生侧发消息。
  Future<void> _invoke(String method, [Map<String, dynamic>? arguments]) {
    if (!_isSupportPlatform) return Future<void>.value();
    return methodChannel.invokeMethod<void>(method, arguments);
  }

  /// 仅在 HarmonyOS 上调用对应通道，其他平台直接完成。
  Future<void> _invokeOhos(String method, [Map<String, dynamic>? arguments]) {
    if (!_isOHOS) return Future<void>.value();
    return _invoke(method, arguments);
  }

  @override
  void runGuarded<T>(
    ValueGetter<T> body, {
    FlutterExceptionHandler? onException,
    String? filterPattern,
    bool reportInDebugMode = false,
  }) {
    if (_isSupportPlatform) {
      RegExp? filterRegExp;
      if (filterPattern != null) {
        try {
          filterRegExp = RegExp(filterPattern);
        } on FormatException {
          // 非法正则按“不过滤”处理；编译一次，避免每条异常重复解析。
        }
      }
      final _ExceptionFilter filter = (
        onException: onException,
        filterRegExp: filterRegExp,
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
    _globalExceptionFilter = filter;
    if (_errorHandlersInstalled) return;
    _errorHandlersInstalled = true;

    /// Capture errors reported by the Flutter framework, chaining the
    /// previously registered handler instead of replacing it.
    _previousOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleException(details, _globalExceptionFilter);
    };

    /// Capture errors that escape the [Zone] and reach the root isolate,
    /// e.g. errors thrown from native platform channel callbacks.
    _previousPlatformOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
      _handleException(FlutterErrorDetails(exception: error, stack: stackTrace), _globalExceptionFilter);
      return _previousPlatformOnError?.call(error, stackTrace) ?? true;
    };
  }

  /// 先执行自定义异常处理，再按条件过滤并上报异常。
  void _handleException(FlutterErrorDetails details, _ExceptionFilter filter) {
    /// 自定义异常处理，可用于异常打印、双上报等定制逻辑。该字段不影响上报。
    try {
      (filter.onException ?? _previousOnError ?? FlutterError.presentError).call(details);
    } catch (_) {
      // 用户的 onException 不应阻断原始异常的过滤与上报。
    }

    final Object error = details.exception;

    /// 不上报的规则判断
    if (!filter.reportInDebugMode && kDebugMode) return;
    final RegExp? filterRegExp = filter.filterRegExp;
    if (filterRegExp != null) {
      try {
        if (filterRegExp.hasMatch(error.toString())) return;
      } on FormatException {
        // 异常对象的 toString 不应让异常处理器再次抛出；按“不过滤”处理。
      }
    }

    // 通道上报是异步操作；忽略失败，避免再次进入 Zone 形成循环。
    postException(type: error.runtimeType, message: error, detail: details.stack ?? StackTrace.current).ignore();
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
