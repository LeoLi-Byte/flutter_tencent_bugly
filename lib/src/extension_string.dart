/// @Describe: String 扩展类
///
/// @Author: LiWeNHuI
/// @Date: 2026/9/22

library;

extension StringExtension on String? {
  /// 是否为空白字符串：null、空串或仅含空白字符均视为空白
  bool get isBlank => this?.trim().isEmpty ?? true;

  /// 空处理信息：空白时返回 null，否则返回原值
  String? get value => isBlank ? null : this;
}
