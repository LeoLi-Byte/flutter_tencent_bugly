
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import { FlutterAbility, FlutterEngine } from '@ohos/flutter_ohos';
import FlutterTencentBuglyPlugin from 'flutter_tencent_bugly';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';

export default class EntryAbility extends FlutterAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // postLastExitReason 依赖该启动参数，且无法从已绑定的 UIAbility 反查。
    FlutterTencentBuglyPlugin.setLaunchParam(launchParam);
    super.onCreate(want, launchParam);
  }

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)
  }
}
