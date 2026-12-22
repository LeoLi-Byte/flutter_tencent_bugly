import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MethodChannelFlutterTencentBugly platform = MethodChannelFlutterTencentBugly();
  const MethodChannel channel = MethodChannel('flutter_tencent_bugly');

  /// 记录通道调用并返回 [result] 的 mock handler
  void mockChannel(List<MethodCall> calls, Object? result) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      MethodCall methodCall,
    ) async {
      calls.add(methodCall);
      return result;
    });
  }

  /// 让任何通道调用都直接失败，用于验证平台门禁与空白参数拦截
  void failOnChannelCall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      MethodCall methodCall,
    ) async {
      fail('method channel must not be invoked: ${methodCall.method}');
    });
  }

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      MethodCall methodCall,
    ) async {
      return '42';
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    MethodChannelFlutterTencentBugly.ohosPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });

  test('init asserts when the current platform config is missing', () {
    expect(
      () => platform.init(
        ohos: const FlutterTencentBuglyOHOSConfig(appId: 'appId', appKey: 'appKey'),
      ),
      throwsA(isA<AssertionError>()),
    );
  });

  test('blank string arguments are dropped without touching the channel', () async {
    // 测试环境默认 targetPlatform 为 android，此时空白参数是唯一的拦截条件。
    // isBlank 基于 trim 判定，空串与纯空白字符串都会被拦截。
    expect(defaultTargetPlatform, TargetPlatform.android);
    failOnChannelCall();

    await platform.setUserId('');
    await platform.setUserId('   ');
    await platform.setDeviceID('');
    await platform.setDeviceModel('');
    await platform.setVersion('');
    await platform.putUserData(key: '', value: 'vip');
    await platform.putUserData(key: 'level', value: '');
  });

  test('init forwards Android config keys to method channel', () async {
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await platform.init(
      android: const FlutterTencentBuglyAndroidConfig(
        appId: 'test-app-id',
        enablePersonalInfoCollect: false,
        enableAnrProcessInfoCollect: false,
        enableAllThreadStackOnCrash: false,
        enableAllThreadStackOnAnr: false,
      ),
    );

    expect(calls, hasLength(1));
    final MethodCall call = calls.single;
    expect(call.method, 'init');
    final Map<dynamic, dynamic> arguments = call.arguments as Map<dynamic, dynamic>;
    expect(arguments['appId'], 'test-app-id');
    expect(arguments['enablePersonalInfoCollect'], isFalse);
    expect(arguments['enableAnrProcessInfoCollect'], isFalse);
    expect(arguments['enableAllThreadStackOnCrash'], isFalse);
    expect(arguments['enableAllThreadStackOnAnr'], isFalse);
  });

  test('testJavaCrash invokes method channel', () async {
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await platform.testJavaCrash();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'testJavaCrash');
  });

  test('postError falls back to postException on Android', () async {
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, null);

    await platform.postError(error: StateError('boom'), extra: <String, dynamic>{'page': 'demo'});

    expect(calls.single.method, 'postException');
    final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
    expect(args['message'], contains('boom'));
    expect(args['type'], 'StateError');
    expect(args['data'], <String, dynamic>{'page': 'demo'});
  });

  test('init forwards iOS config keys to method channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    // 平台标识在构造时捕获，需在 override 之后新建实例才能识别为 iOS
    final MethodChannelFlutterTencentBugly iosPlatform = MethodChannelFlutterTencentBugly();
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await iosPlatform.init(
      ios: const FlutterTencentBuglyIOSConfig(
        appId: 'test-ios-app-id',
        enableAllPersonalInfoCollection: false,
        enableDeviceModel: true,
        enableJailbreakStatus: false,
        excludeModuleFilter: <String>['SogouInputIPhone.dylib'],
        cppNewOptEnable: true,
        crashAbortTimeout: 0,
        crashServerUrl: 'https://example.com',
        customizedBundleIdentifier: 'com.example.custom',
      ),
    );

    expect(calls, hasLength(1));
    final Map<dynamic, dynamic> arguments = calls.single.arguments as Map<dynamic, dynamic>;
    expect(arguments['appId'], 'test-ios-app-id');
    expect(arguments['enableAllPersonalInfoCollection'], isFalse);
    expect(arguments['enableDeviceModel'], isTrue);
    expect(arguments['enableJailbreakStatus'], isFalse);
    expect(arguments['excludeModuleFilter'], <String>['SogouInputIPhone.dylib']);
    expect(arguments['cppNewOptEnable'], isTrue);
    expect(arguments['crashAbortTimeout'], 0);
    expect(arguments['crashServerUrl'], 'https://example.com');
    expect(arguments['customizedBundleIdentifier'], 'com.example.custom');
  });

  test('init omits unset nullable iOS options from channel payload', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final MethodChannelFlutterTencentBugly iosPlatform = MethodChannelFlutterTencentBugly();
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await iosPlatform.init(ios: const FlutterTencentBuglyIOSConfig(appId: 'test-ios-app-id'));

    final Map<dynamic, dynamic> arguments = calls.single.arguments as Map<dynamic, dynamic>;
    expect(arguments.containsKey('enableAllPersonalInfoCollection'), isFalse);
    expect(arguments.containsKey('enableSystemVersion'), isFalse);
    expect(arguments.containsKey('excludeModuleFilter'), isFalse);
    expect(arguments.containsKey('crashAbortTimeout'), isFalse);
    expect(arguments.containsKey('crashServerUrl'), isFalse);
  });

  group('on HarmonyOS', () {
    late MethodChannelFlutterTencentBugly ohosPlatform;

    setUp(() {
      // 鸿蒙用 dart:io 平台字符串识别，通过专用 override 模拟；标识在构造时捕获，需先设再建实例。
      MethodChannelFlutterTencentBugly.ohosPlatformOverride = true;
      ohosPlatform = MethodChannelFlutterTencentBugly();
    });

    test('testCrash forwards native crash type', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.testCrash(type: OhosCrashType.appFreeze);

      expect(calls.single.method, 'testCrash');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['type'], 2);
    });

    test('updatePrivacyInfoAuthorized forwards authorized flag', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.updatePrivacyInfoAuthorized(authorized: true);

      expect(calls.single.method, 'updatePrivacyInfoAuthorized');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['authorized'], isTrue);
    });

    test('setCrashMonitorEnabled forwards isFreeze/isAble', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setCrashMonitorEnabled(isFreeze: true, enabled: false);

      expect(calls.single.method, 'setCrashMonitorAble');
      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(args['isFreeze'], isTrue);
      expect(args['isAble'], isFalse);
    });

    test('setPerfMonitorsEnabled forwards module keys and isAble', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setPerfMonitorsEnabled(
        modules: <OhosPerfModule>[OhosPerfModule.jank, OhosPerfModule.memoryMetric],
        enabled: true,
      );

      expect(calls.single.method, 'setPerfMonitorsAble');
      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(args['modules'], <String>['looper_stack', 'memory_quantile']);
      expect(args['isAble'], isTrue);
    });

    test('setPerfMonitorsEnabled skips empty module list', () async {
      failOnChannelCall();
      await ohosPlatform.setPerfMonitorsEnabled(modules: <OhosPerfModule>[], enabled: true);
    });

    test('setCrashListener registers toggle and dispatches native events', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      final List<OhosCrashEvent> events = <OhosCrashEvent>[];
      ohosPlatform.setCrashListener(events.add);

      // 注册时会向原生打开事件回传开关
      expect(calls.single.method, 'setCrashListener');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['enabled'], isTrue);

      // 模拟原生反向通道回调
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'flutter_tencent_bugly',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('onOhosCrashEvent', <String, dynamic>{
            'kind': 'crash',
            'crashType': 'JsCrash',
            'crashName': 'TypeError',
            'crashMsg': 'boom',
            'crashStack': 'at foo',
          }),
        ),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);

      expect(events, hasLength(1));
      expect(events.single.crashType, 'JsCrash');
      expect(events.single.crashName, 'TypeError');

      // 取消注册后应关闭回传开关
      ohosPlatform.setCrashListener(null);
      expect((calls.last.arguments as Map<dynamic, dynamic>)['enabled'], isFalse);
    });

    test('init asserts when OHOS deviceId is missing or blank', () {
      expect(
        () => ohosPlatform.init(
          ohos: const FlutterTencentBuglyOHOSConfig(appId: 'ohos-app-id', appKey: 'ohos-app-key'),
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => ohosPlatform.init(
          config: const FlutterTencentBuglyConfig(deviceId: '   '),
          ohos: const FlutterTencentBuglyOHOSConfig(appId: 'ohos-app-id', appKey: 'ohos-app-key'),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('init merges all supported common and ohos config keys', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, true);

      await ohosPlatform.init(
        config: const FlutterTencentBuglyConfig(
          isDebugMode: false,
          channel: 'ohos-channel',
          version: '9.9.9',
          deviceId: 'device-id',
        ),
        ohos: const FlutterTencentBuglyOHOSConfig(
          appId: 'ohos-app-id',
          appKey: 'ohos-app-key',
          initDelay: 250,
          enableJsCrashProtect: true,
          buildNum: '42',
          userId: 'user-1',
          deviceModel: 'Pixel 8',
          privacyInfoAuthorized: true,
          enablePerfModules: <OhosPerfModule>[OhosPerfModule.jank, OhosPerfModule.resourceLeak],
          appVersionMode: OhosAppVersionMode.gray,
          sdkLogMode: true,
        ),
      );

      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(args['appId'], 'ohos-app-id');
      expect(args['appKey'], 'ohos-app-key');
      expect(args['deviceId'], 'device-id');
      expect(args['isDebugMode'], isFalse);
      expect(args['channel'], 'ohos-channel');
      expect(args['version'], '9.9.9');
      expect(args['initDelay'], 250);
      expect(args['enableJsCrashProtect'], isTrue);
      expect(args['buildNum'], '42');
      expect(args['userId'], 'user-1');
      expect(args['deviceModel'], 'Pixel 8');
      expect(args['privacyInfoAuthorized'], isTrue);
      expect(args['enablePerfModules'], <String>['looper_stack', 'resource_leak']);
      expect(args['appVersionMode'], 'Gray');
      expect(args['sdkLogMode'], isTrue);
    });

    test('shared metadata APIs forward on OHOS', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setUserId('user-001');
      await ohosPlatform.setUserTag(9527);
      await ohosPlatform.setDeviceID('device-001');
      await ohosPlatform.setDeviceModel('Mate 70');
      await ohosPlatform.putUserData(key: 'level', value: 'vip');

      expect(calls.map((MethodCall call) => call.method), <String>[
        'setUserId',
        'setUserTag',
        'setDeviceID',
        'setDeviceModel',
        'putUserData',
      ]);
      expect((calls[0].arguments as Map<dynamic, dynamic>)['value'], 'user-001');
      expect((calls[1].arguments as Map<dynamic, dynamic>)['value'], 9527);
      expect((calls[2].arguments as Map<dynamic, dynamic>)['value'], 'device-001');
      expect((calls[3].arguments as Map<dynamic, dynamic>)['value'], 'Mate 70');
      expect((calls[4].arguments as Map<dynamic, dynamic>)['key'], 'level');
      expect((calls[4].arguments as Map<dynamic, dynamic>)['value'], 'vip');
    });

    test('remove/clear user data forward channel calls', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.removeUserData(key: 'level');
      await ohosPlatform.clearUserData();

      expect(calls, hasLength(2));
      expect(calls[0].method, 'removeUserData');
      expect((calls[0].arguments as Map<dynamic, dynamic>)['key'], 'level');
      expect(calls[1].method, 'clearUserData');
    });

    test('removeUserData drops blank key', () async {
      failOnChannelCall();
      await ohosPlatform.removeUserData(key: '   ');
    });

    test('setCustomFilePaths filters blank paths', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setCustomFilePaths(paths: <String>['/tmp/a.log', '', '   ', '/tmp/b.log']);

      expect(calls.single.method, 'setCustomFilePaths');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['paths'], <String>['/tmp/a.log', '/tmp/b.log']);
    });

    test('setCustomFilePaths skips when every path is blank', () async {
      failOnChannelCall();
      await ohosPlatform.setCustomFilePaths(paths: <String>['', '  ']);
    });

    test('enter/exit scene forward names and drop blanks', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.enterScene(sceneName: 'checkout');
      await ohosPlatform.exitScene(sceneName: 'checkout');

      expect(calls[0].method, 'enterScene');
      expect((calls[0].arguments as Map<dynamic, dynamic>)['sceneName'], 'checkout');
      expect(calls[1].method, 'exitScene');
      expect((calls[1].arguments as Map<dynamic, dynamic>)['sceneName'], 'checkout');

      calls.clear();
      await ohosPlatform.enterScene(sceneName: ' ');
      await ohosPlatform.exitScene(sceneName: '');
      expect(calls, isEmpty);
    });

    test('fault log deletion and stop-all-perf-monitors forward calls', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setDeleteFaultLogFileAfterUpload(shouldDelete: false);
      await ohosPlatform.stopAllPerfMonitors();

      expect(calls[0].method, 'setDeleteFaultLogFileAfterUpload');
      expect((calls[0].arguments as Map<dynamic, dynamic>)['shouldDelete'], isFalse);
      expect(calls[1].method, 'stopAllPerfMonitors');
    });

    test('setFreezeListener toggles native gate and dispatches onOhosFreeze', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      int freezeCount = 0;
      ohosPlatform.setFreezeListener(() => freezeCount++);

      expect(calls.single.method, 'setFreezeListener');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['enabled'], isTrue);

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'flutter_tencent_bugly',
        const StandardMethodCodec().encodeMethodCall(const MethodCall('onOhosFreeze')),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      expect(freezeCount, 1);

      ohosPlatform.setFreezeListener(null);
      expect((calls.last.arguments as Map<dynamic, dynamic>)['enabled'], isFalse);
    });

    test('setCaseLabels forwards labels, supports clearing and drops blank-only input', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.setCaseLabels(labels: <String>['22096', ' 22103 ']);
      expect(calls.single.method, 'setCaseLabels');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['labels'], <String>['22096', ' 22103 ']);

      // 空列表是合法的“清空标签”语义
      await ohosPlatform.setCaseLabels(labels: <String>[]);
      expect(calls.last.method, 'setCaseLabels');
      expect((calls.last.arguments as Map<dynamic, dynamic>)['labels'], isEmpty);

      calls.clear();
      await ohosPlatform.setCaseLabels(labels: <String>['', '  ']);
      expect(calls, isEmpty);
    });

    test('setLogAdapter toggles native gate and dispatches SDK log events', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      final List<String> logs = <String>[];
      ohosPlatform.setLogAdapter((String level, String tag, String message) {
        logs.add('$level|$tag|$message');
      });

      expect(calls.single.method, 'setLogAdapter');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['enabled'], isTrue);

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'flutter_tencent_bugly',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('onOhosLog', <String, dynamic>{'level': 'warn', 'tag': 'Bugly', 'message': 'disk full'}),
        ),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      expect(logs, <String>['warn|Bugly|disk full']);

      ohosPlatform.setLogAdapter(null);
      expect((calls.last.arguments as Map<dynamic, dynamic>)['enabled'], isFalse);
    });

    test('postLastExitReason forwards ability name and returns native result', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, true);

      expect(await ohosPlatform.postLastExitReason(abilityName: 'EntryAbility'), isTrue);
      expect(calls.single.method, 'postLastExitReason');
      expect((calls.single.arguments as Map<dynamic, dynamic>)['abilityName'], 'EntryAbility');

      expect(await ohosPlatform.postLastExitReason(abilityName: '  '), isTrue);
      expect(calls.last.method, 'postLastExitReason');
      expect((calls.last.arguments as Map<dynamic, dynamic>).containsKey('abilityName'), isFalse);

      mockChannel(calls, false);
      expect(await ohosPlatform.postLastExitReason(), isFalse);
    });

    test('postException forwards name, message, stack, extra and storeFirst', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.postException(
        message: 'm',
        detail: 'd',
        type: 'CustomError',
        extra: <String, dynamic>{'page': 'demo'},
        storeFirst: true,
      );
      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(calls.single.method, 'postException');
      expect(args['message'], 'm');
      expect(args['detail'], 'd');
      expect(args['type'], 'CustomError');
      expect(args['data'], <String, dynamic>{'page': 'demo'});
      expect(args['storeFirst'], isTrue);
    });

    test('postError forwards reconstructed error fields and extra', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.postError(
        error: StateError('boom'),
        stackTrace: StackTrace.current,
        extra: <String, dynamic>{'page': 'postError'},
      );

      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(calls.single.method, 'postError');
      expect(args['type'], 'StateError');
      expect(args['message'], contains('boom'));
      expect(args['detail'], isNotEmpty);
      expect(args['data'], <String, dynamic>{'page': 'postError'});

      await ohosPlatform.postError(error: ArgumentError('no stack'));
      expect(calls.last.method, 'postError');
      expect((calls.last.arguments as Map<dynamic, dynamic>)['detail'], isNotEmpty);
      expect((calls.last.arguments as Map<dynamic, dynamic>).containsKey('data'), isFalse);
    });

    test('postCrashRelatedError forwards all required fields', () async {
      final List<MethodCall> calls = <MethodCall>[];
      mockChannel(calls, null);

      await ohosPlatform.postCrashRelatedError(message: 'related message', detail: 'at demo', type: 'RelatedError');

      final Map<dynamic, dynamic> args = calls.single.arguments as Map<dynamic, dynamic>;
      expect(calls.single.method, 'postCrashRelatedError');
      expect(args['message'], 'related message');
      expect(args['detail'], 'at demo');
      expect(args['type'], 'RelatedError');
    });
  });

  group('on an unsupported platform', () {
    late MethodChannelFlutterTencentBugly unsupportedPlatform;

    setUp(() {
      // 标准 Flutter 的 TargetPlatform 没有 ohos 枚举，用 macOS 模拟三端均不支持的环境。
      // 平台标识是字段初始化器，必须在 override 之后重新构造实例才能生效。
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      unsupportedPlatform = MethodChannelFlutterTencentBugly();
    });

    test('metadata setters are no-ops without touching the channel', () async {
      failOnChannelCall();

      await unsupportedPlatform.setUserId('user_001');
      await unsupportedPlatform.setUserTag(9527);
      await unsupportedPlatform.setDeviceID('device-id');
      await unsupportedPlatform.setDeviceModel('Pixel 8');
      await unsupportedPlatform.setChannel('play_store');
      await unsupportedPlatform.setVersion('1.0.0');
      await unsupportedPlatform.setPackageName('com.example.demo');
      await unsupportedPlatform.putUserData(key: 'level', value: 'vip');
    });

    test('postException and postError are no-ops without touching the channel', () async {
      failOnChannelCall();

      await unsupportedPlatform.postException(message: 'message', detail: 'detail');
      await unsupportedPlatform.postError(error: StateError('message'));
    });

    test('testJavaCrash is a no-op without touching the channel', () async {
      failOnChannelCall();

      await unsupportedPlatform.testJavaCrash();
    });

    test('HarmonyOS methods are no-ops without touching the channel', () async {
      failOnChannelCall();

      await unsupportedPlatform.testCrash(type: OhosCrashType.js);
      await unsupportedPlatform.updatePrivacyInfoAuthorized(authorized: true);
      await unsupportedPlatform.setCrashMonitorEnabled(isFreeze: false, enabled: true);
      await unsupportedPlatform.setPerfMonitorsEnabled(modules: <OhosPerfModule>[OhosPerfModule.jank], enabled: true);
      unsupportedPlatform
        ..setCrashListener((OhosCrashEvent event) {})
        ..setFreezeListener(() {});
      await unsupportedPlatform.removeUserData(key: 'level');
      await unsupportedPlatform.clearUserData();
      await unsupportedPlatform.setCustomFilePaths(paths: <String>['/tmp/a.log']);
      await unsupportedPlatform.enterScene(sceneName: 'checkout');
      await unsupportedPlatform.exitScene(sceneName: 'checkout');
      await unsupportedPlatform.setDeleteFaultLogFileAfterUpload(shouldDelete: false);
      await unsupportedPlatform.stopAllPerfMonitors();
      await unsupportedPlatform.setCaseLabels(labels: <String>['22096']);
      await unsupportedPlatform.postCrashRelatedError(message: 'm', detail: 'd', type: 'T');
      unsupportedPlatform.setLogAdapter((String level, String tag, String message) {});
      expect(await unsupportedPlatform.postLastExitReason(abilityName: 'EntryAbility'), isFalse);
    });

    test('runGuarded still runs the body', () {
      bool executed = false;
      unsupportedPlatform.runGuarded(() {
        executed = true;
      });
      expect(executed, isTrue);
    });
  });
}
