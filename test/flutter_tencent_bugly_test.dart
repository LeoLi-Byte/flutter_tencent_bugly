import 'package:flutter_tencent_bugly/flutter_tencent_bugly.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterTencentBuglyPlatform extends FlutterTencentBuglyPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> getPlatformVersion() => Future<String>.value('42');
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
}
