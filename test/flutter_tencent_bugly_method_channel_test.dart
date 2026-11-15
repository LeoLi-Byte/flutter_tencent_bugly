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

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      MethodCall methodCall,
    ) async {
      return '42';
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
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
        logCacheSize: 12 * 1024,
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
    expect(arguments['logCacheSize'], 12 * 1024);
  });

  test('init omits logCacheSize from channel payload when null', () async {
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await platform.init(android: const FlutterTencentBuglyAndroidConfig(appId: 'test-app-id'));

    final Map<dynamic, dynamic> arguments = calls.single.arguments as Map<dynamic, dynamic>;
    expect(arguments.containsKey('logCacheSize'), isFalse);
  });

  test('testJavaCrash invokes method channel', () async {
    final List<MethodCall> calls = <MethodCall>[];
    mockChannel(calls, true);

    await platform.testJavaCrash();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'testJavaCrash');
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
        consoleLogEnable: false,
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
    expect(arguments['consoleLogEnable'], isFalse);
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
}
