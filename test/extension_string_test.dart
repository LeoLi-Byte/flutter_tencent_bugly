import 'package:flutter_tencent_bugly/src/extension_string.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringExtension.isBlank', () {
    test('null、空串与纯空白字符串均视为空白', () {
      const List<String?> blankValues = <String?>[null, '', '   ', '\t', '\n', ' \t\n '];
      for (final String? value in blankValues) {
        expect(value.isBlank, isTrue, reason: '"$value" should be blank');
      }
    });

    test('含非空白字符的字符串不视为空白', () {
      expect('a'.isBlank, isFalse);
      expect(' a '.isBlank, isFalse);
      expect('0'.isBlank, isFalse);
      expect('中文'.isBlank, isFalse);
    });
  });

  group('StringExtension.value', () {
    test('空白时返回 null', () {
      expect((null).value, isNull);
      expect(''.value, isNull);
      expect('   '.value, isNull);
    });

    test('非空白时返回原值（不做 trim）', () {
      expect('a'.value, 'a');
      expect(' a '.value, ' a ');
    });
  });
}
