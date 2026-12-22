import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterTencentBuglyPlatform extends FlutterTencentBuglyPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> getPlatformVersion() => Future<String>.value('42');

  @override
  Future<void> postError({required Object error, StackTrace? stackTrace, Map<String, dynamic>? extra}) =>
      Future<void>.value();

  @override
  Future<void> postCrashRelatedError({required dynamic message, required dynamic detail, dynamic type}) =>
      Future<void>.value();

  @override
  Future<bool> postLastExitReason({String? abilityName}) => Future<bool>.value(true);
}

void main() {
  final FlutterTencentBuglyPlatform initialPlatform = FlutterTencentBuglyPlatform.instance;

  tearDownAll(() {
    FlutterTencentBuglyPlatform.instance = initialPlatform;
  });

  test('$MethodChannelFlutterTencentBugly is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterTencentBugly>());
  });

  test('getPlatformVersion', () async {
    final FlutterTencentBugly flutterTencentBuglyPlugin = FlutterTencentBugly();
    FlutterTencentBuglyPlatform.instance = MockFlutterTencentBuglyPlatform();

    expect(await flutterTencentBuglyPlugin.getPlatformVersion(), '42');
  });

  test('error APIs and postLastExitReason are exposed on the facade', () async {
    FlutterTencentBuglyPlatform.instance = MockFlutterTencentBuglyPlatform();

    await FlutterTencentBugly.postError(error: StateError('boom'), stackTrace: StackTrace.current);
    await FlutterTencentBugly.postCrashRelatedError(message: 'm', detail: 'd', type: 'T');
    expect(await FlutterTencentBugly.postLastExitReason(abilityName: 'EntryAbility'), isTrue);
  });
}
