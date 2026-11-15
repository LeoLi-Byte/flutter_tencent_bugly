import Bugly
import Flutter
import UIKit

// SwiftPM 下桥接层为独立 module；CocoaPods 下它与本文件同 module，无需 import。
#if canImport(BuglyLogBridge)
    import BuglyLogBridge
#endif

public class FlutterTencentBuglyPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_tencent_bugly", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(FlutterTencentBuglyPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)
        case "init":
            initialize(arguments, result: result)
        case "setUserId":
            setUserId(arguments, result: result)
        case "setUserTag":
            setUserTag(arguments, result: result)
        case "setDeviceID":
            setDeviceID(arguments, result: result)
        case "setVersion":
            setVersion(arguments, result: result)
        case "putUserData":
            putUserData(arguments, result: result)
        case "postException":
            postException(arguments, result: result)
        case "log":
            log(arguments, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// 初始化 Bugly
    ///
    /// 合规要求（见《开发者合规指南》）：请务必在用户授权《隐私政策》后再调用本方法；
    /// 建议通过 deviceId 参数设置业务唯一 id，使 crash 率统计更精准。
    private func initialize(_ arguments: [String: Any], result: FlutterResult) {
        guard let appId = arguments.nonBlankString("appId") else {
            result(false)
            return
        }

        let config = BuglyConfig(appId: appId, appKey: "")

        config.debugMode = arguments.bool("isDebugMode")
        config.development = arguments.bool("isDevelopmentDevice")
        arguments.ifNonBlankString("channel") { config.channel = $0 }
        arguments.ifNonBlankString("version") { config.version = $0 }
        arguments.ifNonBlankString("deviceId") { config.deviceIdentifier = $0 }
        config.blockMonitorEnable = arguments.bool("blockMonitorEnable")
        arguments.ifNumber("blockMonitorTimeout") { config.blockMonitorTimeout = $0.doubleValue }
        arguments.ifBool("symbolicateInProcessEnable") { config.symbolicateInProcessEnable = $0 }
        config.unexpectedTerminatingDetectionEnable = arguments.bool("unexpectedTerminatingDetectionEnable")
        arguments.ifBool("viewControllerTrackingEnable") { config.viewControllerTrackingEnable = $0 }
        arguments.ifNumber("reportLogLevel") { config.reportLogLevel = BuglyLogLevel(rawValue: $0.uintValue) ?? .silent }

        // 个人信息采集开关（仅在 start 前生效）：总开关先应用，各单项后应用，单项的非空值覆盖总开关。
        // 参数缺省时不调用原生接口，保留 SDK 默认值（全部采集）。
        arguments.ifBool("enableAllPersonalInfoCollection") { config.setEnableAllPersonalInfoCollection($0) }
        arguments.ifBool("enableSystemVersion") { config.setEnableSystemVersion($0) }
        arguments.ifBool("enableSystemVersionCode") { config.setEnableSystemVersionCode($0) }
        arguments.ifBool("enableDeviceModel") { config.setEnableDeviceModel($0) }
        arguments.ifBool("enableFreeMemory") { config.setEnableFreeMemory($0) }
        arguments.ifBool("enableDiskSpace") { config.setEnableDiskSpace($0) }
        arguments.ifBool("enableNetworkType") { config.setEnableNetworkType($0) }
        arguments.ifBool("enableCpuInfo") { config.setEnableCpuInfo($0) }
        arguments.ifBool("enableProcessMemory") { config.setEnableProcessMemory($0) }
        arguments.ifBool("enableJailbreakStatus") { config.setEnableJailbreakStatus($0) }
        arguments.ifBool("enableCountryCode") { config.setEnableCountryCode($0) }

        // 其他行为配置，参数缺省时保留 SDK 默认值
        if let excludeModuleFilter = arguments["excludeModuleFilter"] as? [String] {
            config.excludeModuleFilter = excludeModuleFilter
        }
        arguments.ifBool("consoleLogEnable") { config.consolelogEnable = $0 }
        arguments.ifBool("cppNewOptEnable") { config.cppNewOptEnable = $0 }
        arguments.ifNumber("crashAbortTimeout") { config.crashAbortTimeout = $0.uintValue }
        arguments.ifNonBlankString("crashServerUrl") { config.crashServerUrl = $0 }
        arguments.ifNonBlankString("customizedBundleIdentifier") { config.customizedBundleIdentifier = $0 }

        Bugly.start(with: config)
        if config.debugMode {
            NSLog("Bugly appId: %@", appId)
        }
        result(true)
    }

    /// 设置用户ID
    private func setUserId(_ arguments: [String: Any], result: FlutterResult) {
        arguments.ifNonBlankString("value") { Bugly.updateUserIdentifier($0) }
        result(true)
    }

    /// 设置用户标签
    private func setUserTag(_ arguments: [String: Any], result: FlutterResult) {
        if let value = arguments["value"] as? NSNumber { Bugly.setTag(value.uintValue) }
        result(true)
    }

    /// 设置设备ID
    private func setDeviceID(_ arguments: [String: Any], result: FlutterResult) {
        arguments.ifNonBlankString("value") { Bugly.updateDeviceIdentifier($0) }
        result(true)
    }

    /// 设置版本号
    private func setVersion(_ arguments: [String: Any], result: FlutterResult) {
        arguments.ifNonBlankString("value") { Bugly.updateAppVersion($0) }
        result(true)
    }

    /// 设置自定义的 Key-Value 数据，发生 Crash 时随之上报
    private func putUserData(_ arguments: [String: Any], result: FlutterResult) {
        if let key = arguments.nonBlankString("key"), let value = arguments.nonBlankString("value") {
            Bugly.setUserValue(value, forKey: key)
        }
        result(true)
    }

    /// 上报自定义异常
    ///
    /// 与 Android 端行为保持一致：`detail` 缺失或空白时静默跳过上报，但仍返回成功。
    private func postException(_ arguments: [String: Any], result: FlutterResult) {
        if let detail = arguments.nonBlankString("detail") {
            Bugly.reportException(
                withCategory: 5,
                name: arguments.nonBlankString("type") ?? "FlutterException",
                reason: arguments.nonBlankString("message") ?? "",
                callStack: detail.components(separatedBy: "\n"),
                extraInfo: arguments["data"] as? [String: Any] ?? [:],
                terminateApp: false
            )
        }
        result(true)
    }

    /// 输出 Bugly 日志，发生 Crash 时随之上报（上报级别由 BuglyConfig.reportLogLevel 控制）
    ///
    /// - 参数 `level`：日志级别，对应 BuglyLogLevel（0~5），缺失或越界时按 Silent 处理
    /// - 参数 `tag`：日志标签，可选
    /// - 参数 `message`：日志内容，需为已格式化的纯字符串
    private func log(_ arguments: [String: Any], result: FlutterResult) {
        let level = (arguments["level"] as? NSNumber).flatMap { BuglyLogLevel(rawValue: $0.uintValue) } ?? .silent
        let message = arguments["message"] as? String ?? ""
        BuglyLogBridge.log(with: level, tag: arguments.nonBlankString("tag"), message: message)
        result(true)
    }
}

private extension [String: Any] {
    /// 读取字符串参数，缺失或空白时返回 nil
    func nonBlankString(_ key: String) -> String? {
        guard let value = self[key] as? String, !value.isBlank else { return nil }
        return value
    }

    /// 读取布尔参数，缺失时返回 false
    func bool(_ key: String) -> Bool {
        (self[key] as? Bool) ?? false
    }

    /// key 存在且为 Bool 时执行 [apply]，缺失时跳过（保留 SDK 默认值）
    func ifBool(_ key: String, _ apply: (Bool) -> Void) {
        if let value = self[key] as? Bool { apply(value) }
    }

    /// key 存在且为非空白字符串时执行 [apply]
    func ifNonBlankString(_ key: String, _ apply: (String) -> Void) {
        if let value = nonBlankString(key) { apply(value) }
    }

    /// key 存在且为 NSNumber 时执行 [apply]
    func ifNumber(_ key: String, _ apply: (NSNumber) -> Void) {
        if let value = self[key] as? NSNumber { apply(value) }
    }
}

private extension String {
    var isBlank: Bool {
        trimmingCharacters(in: .whitespaces).isEmpty
    }
}