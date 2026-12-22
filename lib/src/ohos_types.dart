/// HarmonyOS 相关的枚举与数据类型，key 与 Bugly 专业版鸿蒙 SDK 的原生常量保持一致。
library;

/// App 构建类型，映射原生 `AppVersionMode` 的字符串值。
///
/// 用于按构建类型下发不同的管理台配置。
enum OhosAppVersionMode {
  unknown('Unknown'),
  debug('Debug'),
  gray('Gray'),
  release('Release');

  const OhosAppVersionMode(this.key);

  /// 传给原生侧的标识
  final String key;
}

/// 性能监控模块，key 为原生 `ModuleName` 静态常量的字符串值。
///
/// 仅在初始化时通过 `enablePerfModules` 开启还不够，管理台还需配置对应模块的采样率，
/// 模块才会真正采集上报。
enum OhosPerfModule {
  /// 卡顿个例（原生 ModuleName.JANK = "looper_stack"）
  jank('looper_stack'),

  /// 滑动丢帧（原生 ModuleName.SCROLL_JANK = "scroll_jank"）
  scrollJank('scroll_jank'),

  /// 卡顿指标 FPS / 挂起率（原生 ModuleName.JANK_METRIC = "looper_metric"）
  jankMetric('looper_metric'),

  /// 内存峰值指标 PSS / VSS / JS 堆（原生 ModuleName.MEMORY_METRIC = "memory_quantile"）
  memoryMetric('memory_quantile'),

  /// 资源泄漏（原生 ModuleName.RESOURCE_LEAK = "resource_leak"）
  resourceLeak('resource_leak'),

  /// AddressSanitizer（原生 ModuleName.ASAN = "asan"）
  asan('asan'),

  /// 开启全部性能模块（原生 ModuleName.AllModules）。
  /// 该值与其他模块互斥，原生侧遇到后直接取 AllModules 数组。
  allModules('AllModules');

  const OhosPerfModule(this.key);

  /// 传给原生侧的标识
  final String key;
}

/// `testCrash` 模拟的异常类型，key 对应原生 `Bugly.JS_CRASH / CPP_CRASH / APP_FREEZE`。
enum OhosCrashType {
  /// 模拟 Js 异常
  js(0),

  /// 模拟 Native（C++）异常
  cpp(1),

  /// 模拟 AppFreeze，调用后需适当滑动屏幕，系统才会判定为 Freeze
  appFreeze(2);

  const OhosCrashType(this.key);

  /// 传给原生侧的标识
  final int key;
}

/// 原生崩溃回调事件，对应 `ICrashListener` 的两个回调方法。
///
/// [kind] 为 `crash`（`onCrash`，仅 JsCrash / CppCrash）或
/// `hiAppEvent`（`onHiAppEventReceive`，支持 Crash 和 Freeze）。
class OhosCrashEvent {
  const OhosCrashEvent({
    required this.kind,
    required this.crashType,
    required this.crashName,
    required this.crashMsg,
    required this.crashStack,
  });

  /// 回调来源：`crash` 或 `hiAppEvent`
  final String kind;

  /// 异常类型，当前仅支持 JsCrash、CppCrash
  final String crashType;

  /// 异常名称
  final String crashName;

  /// 异常信息（CppCrash 不支持时为空串）
  final String crashMsg;

  /// 异常堆栈（CppCrash 不支持时为空串）
  final String crashStack;

  @override
  String toString() => 'OhosCrashEvent(kind: $kind, type: $crashType, name: $crashName)';
}
