import {
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import AbilityAware from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityAware';
import {
  AbilityPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityPluginBinding';
import { AppVersionMode, Bugly, BuglyBuilder, ModuleName } from 'bugly';
import UIAbility from '@ohos.app.ability.UIAbility';
import deviceInfo from '@ohos.deviceInfo';
import hilog from '@ohos.hilog';

const CHANNEL_NAME = 'flutter_tencent_bugly';
const TAG = 'FlutterTencentBugly';
const HILOG_DOMAIN = 0x0000;

/// 未显式指定异常类型时的兜底名称，与 Android / iOS 端保持一致
const DEFAULT_EXCEPTION_NAME = 'FlutterException';

/// 性能模块全开哨兵，Dart 侧 [OhosPerfModule.allModules] 序列化后的 key
const ALL_MODULES_SENTINEL = 'AllModules';

export default class FlutterTencentBuglyPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;

  /// 引擎级 ApplicationContext，Bugly.init 要求传入 ApplicationContext
  private appContext: Context | null = null;

  /// 通过 AbilityAware 拿到的当前 UIAbility，初始化后用于 setInitUIAbility，避免页面信息漏报
  private uiAbility: UIAbility | null = null;

  /// Bugly.init 是否已经完成；用于处理 UIAbility 晚于初始化绑定的生命周期顺序
  private initialized = false;

  getUniqueClassName(): string {
    return 'FlutterTencentBuglyPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.appContext = binding.getApplicationContext();
    this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.channel !== null) {
      this.channel.setMethodCallHandler(null);
      this.channel = null;
    }
    this.appContext = null;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.uiAbility = binding.getAbility();
    // 某些宿主的 AbilityAware 回调晚于 Dart init 到达，此时补一次关联，避免页面轨迹缺失。
    if (this.initialized) {
      Bugly.setInitUIAbility(this.uiAbility);
    }
  }

  onDetachedFromAbility(): void {
    this.uiAbility = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'getPlatformVersion':
        // osFullName 自 API 6 起全版本可用（如 OpenHarmony-5.0.0.1）；deviceInfo.version 已在新版 SDK 移除
        result.success(`HarmonyOS ${deviceInfo.osFullName}`);
        break;
      case 'init':
        this.init(call, result);
        break;
      case 'setUserId':
        this.setUserId(call, result);
        break;
      case 'setUserTag':
        this.setUserTag(call, result);
        break;
      case 'setDeviceID':
        this.setDeviceID(call, result);
        break;
      case 'setDeviceModel':
        this.setDeviceModel(call, result);
        break;
      case 'putUserData':
        this.putUserData(call, result);
        break;
      case 'postException':
        this.postException(call, result);
        break;
      case 'testCrash':
        this.testCrash(call, result);
        break;
      case 'updatePrivacyInfoAuthorized':
        this.updatePrivacyInfoAuthorized(call, result);
        break;
      case 'setCrashMonitorAble':
        this.setCrashMonitorAble(call, result);
        break;
      case 'setPerfMonitorsAble':
        this.setPerfMonitorsAble(call, result);
        break;
      case 'removeUserData':
        this.removeUserData(call, result);
        break;
      case 'clearUserData':
        Bugly.clearUserData();
        result.success(true);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  /// 初始化 Bugly
  ///
  /// 鸿蒙端接入的是 Bugly 专业版 SDK：除 appId 外还必须提供 appKey，
  /// deviceId 同样为必填项（Dart 侧已通过 assert 约束，这里再次兜底校验）。
  /// 与 iOS 端一致：channel payload 中缺失的 key 不会触碰对应 SDK 字段，保留 SDK 默认值。
  private async init(call: MethodCall, result: MethodResult): Promise<void> {
    const appId = this.nonBlankString(call, 'appId');
    const appKey = this.nonBlankString(call, 'appKey');
    const deviceId = this.nonBlankString(call, 'deviceId');
    // Dart assert 只在调试模式生效，release 也必须拒绝缺少必填参数的初始化。
    if (appId === undefined || appKey === undefined || deviceId === undefined || this.appContext === null) {
      hilog.error(HILOG_DOMAIN, TAG, 'Bugly init skipped: appId, appKey and non-blank deviceId are required');
      result.success(false);
      return;
    }

    const builder = new BuglyBuilder();
    builder.appId = appId;
    builder.appKey = appKey;
    builder.platform = BuglyBuilder.PLATFORM_PRO;
    builder.deviceId = deviceId;

    this.ifNonBlankString(call, 'channel', (value: string): void => {
      builder.appChannel = value;
    });
    this.ifNonBlankString(call, 'version', (value: string): void => {
      builder.appVersion = value;
    });
    this.ifNonBlankString(call, 'buildNum', (value: string): void => {
      builder.buildNum = value;
    });
    this.ifNonBlankString(call, 'userId', (value: string): void => {
      builder.userId = value;
    });
    this.ifNonBlankString(call, 'deviceModel', (value: string): void => {
      builder.deviceModel = value;
    });
    this.ifBoolean(call, 'isDebugMode', (value: boolean): void => {
      builder.debugMode = value;
    });
    this.ifNumber(call, 'initDelay', (value: number): void => {
      builder.initDelay = value;
    });
    this.ifBoolean(call, 'enableJsCrashProtect', (value: boolean): void => {
      builder.enableJsCrashProtect = value;
    });

    // 隐私授权：授权后 SDK 才采集隐私信息；0.6.0 起该字段在初始化前设置即生效
    this.ifBoolean(call, 'privacyInfoAuthorized', (value: boolean): void => {
      builder.enablePrivacyInfoAuthorized = value;
    });
    this.ifNonBlankString(call, 'appVersionMode', (value: string): void => {
      const mode = this.resolveAppVersionMode(value);
      if (mode !== undefined) {
        builder.appVersionMode = mode;
      }
    });

    // 性能监控模块；AllModules 为全开哨兵值，需映射为原生数组而非字面量字符串
    const perfModules = call.argument('enablePerfModules') as Array<string> | undefined;
    if (perfModules !== undefined && perfModules.length > 0) {
      builder.enablePerfModules = this.resolvePerfModules(perfModules);
    }

    try {
      await Bugly.init(this.appContext, builder);
      // 初始化后关联当前 UIAbility，避免初始化时页面回调尚未注册导致页面信息漏报
      this.initialized = true;
      if (this.uiAbility !== null) {
        Bugly.setInitUIAbility(this.uiAbility);
      }
      result.success(true);
    } catch (e) {
      this.initialized = false;
      hilog.error(HILOG_DOMAIN, TAG, 'Bugly init failed: %{public}s', `${e}`);
      result.success(false);
    }
  }

  /// 设置用户 ID
  private setUserId(call: MethodCall, result: MethodResult): void {
    this.ifNonBlankString(call, 'value', (value: string): void => {
      Bugly.updateUserId(value);
    });
    result.success(true);
  }

  /// 设置用户标签
  ///
  /// 鸿蒙 SDK 没有整型标签接口，这里映射为 Bugly.setCaseLabel，
  /// 标签 ID 以字符串形式传入（需提前在 Bugly 管理台申请）。
  /// 注意该接口为覆盖语义：重复调用会替换上一次的全部标签。
  private async setUserTag(call: MethodCall, result: MethodResult): Promise<void> {
    const tag = call.argument('value') as number;
    if (typeof tag === 'number') {
      try {
        await Bugly.setCaseLabel([tag.toString()]);
      } catch (e) {
        hilog.error(HILOG_DOMAIN, TAG, 'setUserTag/setCaseLabel failed: %{public}s', `${e}`);
        result.error('bugly_error', `setUserTag failed: ${e}`, null);
        return;
      }
    }
    result.success(true);
  }

  /// 设置设备 ID
  private setDeviceID(call: MethodCall, result: MethodResult): void {
    this.ifNonBlankString(call, 'value', (value: string): void => {
      Bugly.updateDeviceId(value);
    });
    result.success(true);
  }

  /// 设置设备型号
  private setDeviceModel(call: MethodCall, result: MethodResult): void {
    this.ifNonBlankString(call, 'value', (value: string): void => {
      Bugly.updateDeviceModel(value);
    });
    result.success(true);
  }

  /// 设置自定义的 Key-Value 数据，发生 Crash 时随之上报
  private putUserData(call: MethodCall, result: MethodResult): void {
    const key = this.nonBlankString(call, 'key');
    const value = this.nonBlankString(call, 'value');
    if (key !== undefined && value !== undefined) {
      Bugly.putUserData(key, value);
    }
    result.success(true);
  }

  /// 上报自定义异常
  ///
  /// 与 Android / iOS 行为保持一致：detail 缺失或空白时静默跳过上报，但仍返回成功。
  /// extra（channel key 为 data）会序列化为字符串，通过 extraData 携带，
  /// 后台以 userExtraByteData 附件展示。
  private postException(call: MethodCall, result: MethodResult): void {
    const stack = this.nonBlankString(call, 'detail');
    if (stack === undefined) {
      result.success(true);
      return;
    }

    const name = this.nonBlankString(call, 'type') ?? DEFAULT_EXCEPTION_NAME;
    const message = this.nonBlankString(call, 'message') ?? '';

    const storeFirst = call.argument('storeFirst') as boolean;
    const shouldStoreFirst = typeof storeFirst === 'boolean' && storeFirst;

    // 始终传入引擎 ApplicationContext：即使 Bugly 尚未初始化，SDK 也能记录 context；
    // storeFirst 控制是否先落盘、下次启动上报。
    const extraData = call.hasArgument('data') ? JSON.stringify(call.argument('data')) : undefined;
    Bugly.postCustomError(name, message, stack, shouldStoreFirst, this.appContext ?? undefined, extraData);
    result.success(true);
  }

  /// 主动触发一次模拟异常，用于验证鸿蒙端 Bugly 上报链路
  ///
  /// type 对应原生 Bugly.JS_CRASH(0) / CPP_CRASH(1) / APP_FREEZE(2)，
  /// 调用后 App 可能崩溃退出，仅限调试阶段使用。
  private testCrash(call: MethodCall, result: MethodResult): void {
    const type = call.argument('type') as number;
    if (typeof type === 'number' &&
      (type === Bugly.JS_CRASH || type === Bugly.CPP_CRASH || type === Bugly.APP_FREEZE)) {
      Bugly.testCrash(type);
    }
    result.success(true);
  }

  /// 更新隐私授权状态，适用于初始化之后用户才同意隐私协议的场景
  private updatePrivacyInfoAuthorized(call: MethodCall, result: MethodResult): void {
    this.ifBoolean(call, 'authorized', (value: boolean): void => {
      Bugly.updatePrivacyInfoAuthorized(value);
    });
    result.success(true);
  }

  /// 质量异常监听动态开关：isFreeze 为 true 控制 Freeze 监控，否则控制 Crash 监控
  private setCrashMonitorAble(call: MethodCall, result: MethodResult): void {
    const isFreeze = call.argument('isFreeze') as boolean;
    const isAble = call.argument('isAble') as boolean;
    if (typeof isFreeze === 'boolean' && typeof isAble === 'boolean') {
      Bugly.setCrashMonitorAble(isFreeze, isAble);
    }
    result.success(true);
  }

  /// 性能模块动态开关，支持一次控制单个或多个模块
  private setPerfMonitorsAble(call: MethodCall, result: MethodResult): void {
    const modules = call.argument('modules') as Array<string> | undefined;
    const isAble = call.argument('isAble') as boolean;
    if (modules !== undefined && modules.length > 0 && typeof isAble === 'boolean') {
      Bugly.setPerfMonitorsAble(this.resolvePerfModules(modules), isAble);
    }
    result.success(true);
  }

  /// 移除指定 key 的自定义数据
  private removeUserData(call: MethodCall, result: MethodResult): void {
    this.ifNonBlankString(call, 'key', (value: string): void => {
      Bugly.removeUserData(value);
    });
    result.success(true);
  }

  /// 将 Dart 传入的构建类型 key 映射为原生 AppVersionMode 枚举，未知值返回 undefined
  private resolveAppVersionMode(value: string): AppVersionMode | undefined {
    switch (value) {
      case 'Unknown':
        return AppVersionMode.UNKNOWN;
      case 'Debug':
        return AppVersionMode.DEBUG;
      case 'Gray':
        return AppVersionMode.GRAY;
      case 'Release':
        return AppVersionMode.RELEASE;
      default:
        return undefined;
    }
  }

  /// 将 Dart 传入的模块 key 列表转为原生模块名列表，AllModules 哨兵映射为原生 AllModules 数组
  private resolvePerfModules(modules: Array<string>): Array<string> {
    if (modules.includes(ALL_MODULES_SENTINEL)) {
      return ModuleName.AllModules;
    }
    const resolved: string[] = [];
    for (const module of modules) {
      if (module !== ALL_MODULES_SENTINEL) {
        resolved.push(module);
      }
    }
    return resolved;
  }

  /// 读取字符串参数，参数缺失或为空白时返回 undefined
  private nonBlankString(call: MethodCall, key: string): string | undefined {
    if (!call.hasArgument(key)) {
      return undefined;
    }
    const value = call.argument(key) as string;
    return value.trim().length === 0 ? undefined : value;
  }

  /// key 存在且为非空白字符串时执行 apply，对齐 iOS 端 ifNonBlankString 助手
  private ifNonBlankString(call: MethodCall, key: string, apply: (value: string) => void): void {
    const value = this.nonBlankString(call, key);
    if (value !== undefined) {
      apply(value);
    }
  }

  /// key 存在且为 boolean 时执行 apply，缺失或类型不符时跳过（保留 SDK 默认值）
  private ifBoolean(call: MethodCall, key: string, apply: (value: boolean) => void): void {
    if (call.hasArgument(key)) {
      const value = call.argument(key) as boolean;
      if (typeof value === 'boolean') {
        apply(value);
      }
    }
  }

  /// key 存在且为 number 时执行 apply，缺失或类型不符时跳过（保留 SDK 默认值）
  private ifNumber(call: MethodCall, key: string, apply: (value: number) => void): void {
    if (call.hasArgument(key)) {
      const value = call.argument(key) as number;
      if (typeof value === 'number') {
        apply(value);
      }
    }
  }
}
