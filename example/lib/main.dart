import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 替换为在 Bugly 平台申请的 AppID
const String _androidAppId = '8507a6053d';
const String _iosAppId = '56585da812';

/// 替换为在 Bugly 专业版平台（https://bugly.tds.qq.com）申请的鸿蒙 AppID 与 AppKey
const String _ohosAppId = 'e69c6c8a24';
const String _ohosAppKey = '6327fae2-9c51-4b83-96d9-dffaa5ef665c';

void main() {
  /// 使用 [FlutterTencentBugly.runGuarded] 包裹整个应用，自动捕获并上报
  /// Flutter 框架异常（FlutterError.onError）与未处理的异步异常（Zone）。
  FlutterTencentBugly.runGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      try {
        /// 鸿蒙端：SDK 自身日志适配器必须在 init 之前安装；这里仅打印到控制台。
        if (Platform.operatingSystem == 'ohos') {
          FlutterTencentBugly.setLogAdapter((String level, String tag, String message) {
            debugPrint('[BuglySDK][$level] $tag: $message');
          });
        }

        /// 初始化 Bugly，传入哪个平台的配置就初始化哪个平台。
        /// HarmonyOS 接入 Bugly 专业版，deviceId 为必填项。
        final bool success = await FlutterTencentBugly.init(
          config: const FlutterTencentBuglyConfig(
            channel: 'demo',
            version: '1.0.0',
            deviceId: 'demo-device-id',
            isDebugMode: true,
            isDevelopmentDevice: true,
          ),
          android: const FlutterTencentBuglyAndroidConfig(appId: _androidAppId, reportDelay: 10),
          ios: const FlutterTencentBuglyIOSConfig(appId: _iosAppId),
          ohos: const FlutterTencentBuglyOHOSConfig(
            appId: _ohosAppId,
            appKey: _ohosAppKey,

            /// 用户同意隐私协议后置为 true，SDK 才会采集隐私信息
            privacyInfoAuthorized: true,

            /// 开启性能监控模块；还需在 Bugly 管理台配置对应采样率才会真正采集上报
            enablePerfModules: <OhosPerfModule>[OhosPerfModule.jank, OhosPerfModule.memoryMetric],
          ),
        );
        debugPrint('Bugly 初始化${success ? '成功' : '失败'}');
      } catch (error) {
        debugPrint('Bugly 初始化异常：$error');
      }

      runApp(const BuglyExampleApp());
    },
    onException: (FlutterErrorDetails details) {
      /// 自定义异常处理（不影响上报），可用于日志打印、双上报等定制逻辑
      FlutterError.presentError(details);
    },

    /// 命中该正则的异常不上报
    filterPattern: 'IgnoreMe',

    /// Demo 中开启调试模式上报，生产环境建议保持默认 false
    reportInDebugMode: true,
  );
}

class BuglyExampleApp extends StatelessWidget {
  const BuglyExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bugly Example',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const BuglyHomePage(),
    );
  }
}

class BuglyHomePage extends StatefulWidget {
  const BuglyHomePage({super.key});

  @override
  State<BuglyHomePage> createState() => _BuglyHomePageState();
}

class _BuglyHomePageState extends State<BuglyHomePage> {
  String _platformVersion = '获取中…';
  String _appVersion = '获取中…';
  final List<String> _logs = <String>[];

  /// 当前平台支持的功能才展示；HarmonyOS 优先判断，避免被识别为 Android。
  bool get _showOhos => Platform.operatingSystem == 'ohos';

  bool get _showAndroid => !_showOhos && Platform.isAndroid;

  bool get _showIOS => !_showOhos && Platform.isIOS;

  /// 是否展示设备型号：Android 与 HarmonyOS 支持。
  bool get _showDeviceModel => _showAndroid || _showOhos;

  /// 是否展示版本号设置：仅 Android 与 iOS 支持。
  bool get _showVersion => _showAndroid || _showIOS;

  /// 是否已注册鸿蒙原生异常回调
  bool _ohosCrashListening = false;

  /// 是否已注册鸿蒙 Freeze 回调
  bool _ohosFreezeListening = false;

  /// 演示用自定义场景名称
  static const String _ohosSceneName = 'demo_scene';

  @override
  void initState() {
    super.initState();
    _initPlatformState();
  }

  Future<void> _initPlatformState() async {
    String version;
    try {
      version = await FlutterTencentBugly().getPlatformVersion() ?? 'Unknown';
    } catch (_) {
      version = '获取失败';
    }
    if (!mounted) return;
    setState(() => _platformVersion = version);

    final PackageInfo info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _appVersion = info.version);
  }

  void _addLog(String message) {
    if (!mounted) return;
    final String time = DateTime.now().toString().substring(11, 19);
    setState(() => _logs.insert(0, '[$time] $message'));
  }

  /// 执行一个插件调用并记录结果
  Future<void> _run(String label, Future<void> Function() action) async {
    try {
      await action();
      _addLog('✅ $label');
    } catch (e) {
      _addLog('❌ $label：$e');
    }
  }

  /// 手动捕获并上报一个业务异常
  Future<void> _postCaughtException() async {
    try {
      throw const FormatException('模拟的业务异常');
    } catch (e, stack) {
      await FlutterTencentBugly.postException(
        message: e,
        detail: stack,
        type: e.runtimeType,
        extra: <String, dynamic>{'page': 'demo', 'action': 'postCaughtException'},
      );
    }
  }

  /// 使用 `postError` 上报已捕获异常，保留原始 error 对象与 Dart 堆栈
  Future<void> _postError() async {
    try {
      throw const FormatException('模拟的 postError 异常');
    } catch (error, stackTrace) {
      await FlutterTencentBugly.postError(
        error: error,
        stackTrace: stackTrace,
        extra: <String, dynamic>{'page': 'demo', 'action': 'postError'},
      );
    }
  }

  /// 创建一个真实附件文件并设置为 Crash / Freeze 自定义附件
  Future<void> _setCustomFilePaths() async {
    final File file = File('${Directory.systemTemp.path}/bugly_demo_attachment.log');
    await file.writeAsString('Bugly demo custom attachment\n', flush: true);
    await FlutterTencentBugly.setCustomFilePaths(paths: <String>[file.path]);
  }

  /// 注册或取消鸿蒙原生异常回调，事件经反向通道送达后写入操作日志
  void _toggleOhosCrashListener() {
    _ohosCrashListening = !_ohosCrashListening;
    FlutterTencentBugly.setCrashListener(
      _ohosCrashListening
          ? (OhosCrashEvent event) => _addLog('🔔 鸿蒙异常回调：${event.kind} / ${event.crashType} / ${event.crashName}')
          : null,
    );
    _addLog(_ohosCrashListening ? '已注册鸿蒙异常回调' : '已取消鸿蒙异常回调');
    setState(() {});
  }

  /// 注册或取消鸿蒙 Freeze 回调
  void _toggleOhosFreezeListener() {
    _ohosFreezeListening = !_ohosFreezeListening;
    FlutterTencentBugly.setFreezeListener(_ohosFreezeListening ? () => _addLog('🔔 收到鸿蒙 AppFreeze 回调') : null);
    _addLog(_ohosFreezeListening ? '已注册鸿蒙 Freeze 回调' : '已取消鸿蒙 Freeze 回调');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bugly Example')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.phone_android),
                    title: const Text('平台版本'),
                    subtitle: Text(_platformVersion),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('应用版本'),
                    subtitle: Text(_appVersion),
                  ),
                ),
                const SizedBox(height: 16),
                _Section(
                  title: '用户信息',
                  children: <Widget>[
                    _ActionButton(
                      label: '设置用户ID',
                      onPressed: () => _run('设置用户ID', () => FlutterTencentBugly.setUserId('demo_user_001')),
                    ),
                    _ActionButton(
                      label: '设置用户标签',
                      onPressed: () => _run('设置用户标签', () => FlutterTencentBugly.setUserTag(9527)),
                    ),
                    _ActionButton(
                      label: '设置自定义数据',
                      onPressed: () =>
                          _run('设置自定义数据', () => FlutterTencentBugly.putUserData(key: 'level', value: 'vip')),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Section(
                  title: '设备信息',
                  children: <Widget>[
                    _ActionButton(
                      label: '设置设备ID',
                      onPressed: () => _run('设置设备ID', () => FlutterTencentBugly.setDeviceID('demo-device-id')),
                    ),
                    if (_showDeviceModel)
                      _ActionButton(
                        label: '设置设备型号',
                        onPressed: () => _run('设置设备型号', () => FlutterTencentBugly.setDeviceModel('Pixel 8')),
                      ),
                    if (_showVersion)
                      _ActionButton(
                        label: '设置版本号',
                        onPressed: () => _run('设置版本号', () => FlutterTencentBugly.setVersion(_appVersion)),
                      ),
                    if (_showAndroid)
                      _ActionButton(
                        label: '设置渠道',
                        onPressed: () => _run('设置渠道', () => FlutterTencentBugly.setChannel('play_store')),
                      ),
                    if (_showAndroid)
                      _ActionButton(
                        label: '设置包名',
                        onPressed: () => _run('设置包名', () => FlutterTencentBugly.setPackageName('com.example.demo')),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _Section(
                  title: '异常上报',
                  children: <Widget>[
                    _ActionButton(label: '上报已捕获异常', onPressed: () => _run('上报已捕获异常', _postCaughtException)),
                    _ActionButton(label: '上报 Error 对象异常', onPressed: () => _run('postError 上报异常', _postError)),
                    _ActionButton(
                      label: '上报自定义异常',
                      onPressed: () => _run(
                        '上报自定义异常',
                        () => FlutterTencentBugly.postException(
                          message: '自定义异常信息',
                          detail: '自定义异常堆栈/详情',
                          type: 'CustomError',
                          extra: <String, dynamic>{'key': 'value'},
                        ),
                      ),
                    ),
                    _ActionButton(
                      label: '抛出同步异常',
                      onPressed: () {
                        _addLog('💥 抛出同步异常（由 FlutterError.onError 捕获上报）');
                        throw StateError('这是一个同步异常，用于测试框架异常捕获');
                      },
                    ),
                    _ActionButton(
                      label: '抛出异步异常',
                      onPressed: () {
                        _addLog('💥 抛出异步异常（由 runZonedGuarded 捕获上报）');
                        unawaited(
                          Future<void>.delayed(
                            const Duration(milliseconds: 300),
                            () => throw StateError('这是一个未处理的异步异常'),
                          ),
                        );
                      },
                    ),
                    _ActionButton(
                      label: '抛出被过滤异常',
                      onPressed: () {
                        _addLog('🚫 抛出 IgnoreMe 异常（命中 filterPattern，不上报）');
                        throw StateError('IgnoreMe: 该异常会被 filterPattern 过滤');
                      },
                    ),
                    if (_showAndroid)
                      _ActionButton(
                        label: '触发 Java 崩溃',
                        onPressed: () {
                          _addLog('💥 触发原生 Java 崩溃，App 将立即退出，重启后可在 Bugly 后台查看');
                          unawaited(FlutterTencentBugly.testJavaCrash());
                        },
                      ),
                  ],
                ),
                if (_showOhos) ...<Widget>[
                  const SizedBox(height: 16),
                  _Section(
                    title: 'HarmonyOS 专属能力',
                    children: <Widget>[
                      _ActionButton(
                        label: '模拟 Js 异常',
                        onPressed: () {
                          _addLog('💥 模拟 Js 异常，App 可能退出，重启后可在 Bugly 后台查看');
                          FlutterTencentBugly.testCrash(type: OhosCrashType.js);
                        },
                      ),
                      _ActionButton(
                        label: '模拟 Cpp 异常',
                        onPressed: () {
                          _addLog('💥 模拟 Native(Cpp) 异常，App 可能退出，重启后可在 Bugly 后台查看');
                          FlutterTencentBugly.testCrash(type: OhosCrashType.cpp);
                        },
                      ),
                      _ActionButton(
                        label: '模拟 AppFreeze',
                        onPressed: () {
                          _addLog('💥 模拟 AppFreeze，触发后请适当滑动屏幕以触发 Freeze 判定');
                          FlutterTencentBugly.testCrash(type: OhosCrashType.appFreeze);
                        },
                      ),
                      _ActionButton(
                        label: '隐私授权 (true)',
                        onPressed: () => _run(
                          '更新隐私授权状态为已授权',
                          () => FlutterTencentBugly.updatePrivacyInfoAuthorized(authorized: true),
                        ),
                      ),
                      _ActionButton(
                        label: '打开 Crash 监控',
                        onPressed: () => _run(
                          '打开 Crash 监控',
                          () => FlutterTencentBugly.setCrashMonitorEnabled(isFreeze: false, enabled: true),
                        ),
                      ),
                      _ActionButton(
                        label: '关闭 Freeze 监控',
                        onPressed: () => _run(
                          '关闭 Freeze 监控',
                          () => FlutterTencentBugly.setCrashMonitorEnabled(isFreeze: true, enabled: false),
                        ),
                      ),
                      _ActionButton(
                        label: '开启性能模块',
                        onPressed: () => _run(
                          '开启卡顿/内存性能模块',
                          () => FlutterTencentBugly.setPerfMonitorsEnabled(
                            modules: <OhosPerfModule>[OhosPerfModule.jank, OhosPerfModule.memoryMetric],
                            enabled: true,
                          ),
                        ),
                      ),
                      _ActionButton(
                        label: _ohosCrashListening ? '取消异常回调' : '注册异常回调',
                        onPressed: _toggleOhosCrashListener,
                      ),
                      _ActionButton(
                        label: _ohosFreezeListening ? '取消 Freeze 回调' : '注册 Freeze 回调',
                        onPressed: _toggleOhosFreezeListener,
                      ),
                      _ActionButton(
                        label: '进入自定义场景',
                        onPressed: () => _run(
                          '进入自定义场景 $_ohosSceneName',
                          () => FlutterTencentBugly.enterScene(sceneName: _ohosSceneName),
                        ),
                      ),
                      _ActionButton(
                        label: '退出自定义场景',
                        onPressed: () => _run(
                          '退出自定义场景 $_ohosSceneName',
                          () => FlutterTencentBugly.exitScene(sceneName: _ohosSceneName),
                        ),
                      ),
                      _ActionButton(
                        label: '移除 level 自定义数据',
                        onPressed: () => _run('移除 level 自定义数据', () => FlutterTencentBugly.removeUserData(key: 'level')),
                      ),
                      _ActionButton(
                        label: '清空自定义数据',
                        onPressed: () => _run('清空自定义数据', FlutterTencentBugly.clearUserData),
                      ),
                      _ActionButton(label: '设置自定义附件路径', onPressed: () => _run('设置自定义附件路径', _setCustomFilePaths)),
                      _ActionButton(
                        label: '设置个例标签 (9527)',
                        onPressed: () =>
                            _run('设置个例标签（需先在管理台申请）', () => FlutterTencentBugly.setCaseLabels(labels: <String>['9527'])),
                      ),
                      _ActionButton(
                        label: '停止全部性能模块',
                        onPressed: () => _run('停止全部性能模块', FlutterTencentBugly.stopAllPerfMonitors),
                      ),
                      _ActionButton(
                        label: '保留 FaultLog 文件',
                        onPressed: () => _run(
                          '设置上报后不删除 FaultLog',
                          () => FlutterTencentBugly.setDeleteFaultLogFileAfterUpload(shouldDelete: false),
                        ),
                      ),
                      _ActionButton(
                        label: '上报异常并先落盘',
                        onPressed: () => _run(
                          '上报异常（storeFirst，下次启动上报）',
                          () => FlutterTencentBugly.postException(
                            message: 'storeFirst demo',
                            detail: 'at demo/storeFirst',
                            type: 'StoreFirstDemo',
                            storeFirst: true,
                          ),
                        ),
                      ),
                      _ActionButton(
                        label: '上报 Crash 关联错误',
                        onPressed: () => _run(
                          '上报 Crash 关联错误',
                          () => FlutterTencentBugly.postCrashRelatedError(
                            message: 'crash related demo',
                            detail: 'at demo/postCrashRelatedError',
                            type: 'CrashRelatedDemo',
                          ),
                        ),
                      ),
                      _ActionButton(
                        label: '上报进程退出原因',
                        onPressed: () => _run('上报进程退出原因', () async {
                          final bool invoked = await FlutterTencentBugly.postLastExitReason();
                          if (!invoked) {
                            throw StateError('原生缺少 abilityName 或 launchParam，未调用上报接口');
                          }
                        }),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Container(
            height: 160,
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: _logs.isEmpty
                ? const Center(child: Text('操作日志'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _logs.length,
                    itemBuilder: (BuildContext context, int index) =>
                        Text(_logs[index], style: Theme.of(context).textTheme.bodySmall),
                  ),
          ),
        ],
      ),
    );
  }
}

/// 分组标题 + 按钮区域
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }
}

/// 统一风格的操作按钮
class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(onPressed: onPressed, child: Text(label));
  }
}
