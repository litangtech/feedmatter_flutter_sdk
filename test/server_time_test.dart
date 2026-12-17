import 'dart:convert';

import 'package:feedmatter_flutter_sdk/feedmatter_flutter_sdk.dart';
import 'package:feedmatter_flutter_sdk/src/utils/server_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 北京时间 2026-12-06 18:08 = UTC 10:08
  final expectedUtc = DateTime.utc(2026, 12, 6, 10, 8);

  group('parseServerTime', () {
    test('不带时区时按北京时间解析', () {
      final t = parseServerTime('2026-12-06T18:08:00');
      expect(t.isUtc, isFalse);
      expect(t.toUtc(), expectedUtc);
    });

    test('秒为 0 时省略秒', () {
      expect(parseServerTime('2026-12-06T18:08').toUtc(), expectedUtc);
    });

    test('小数位数不固定', () {
      expect(
        parseServerTime('2026-12-06T18:08:00.123456789').toUtc(),
        DateTime.utc(2026, 12, 6, 10, 8, 0, 123, 456),
      );
      expect(
        parseServerTime('2026-12-06T18:08:00.5').toUtc(),
        DateTime.utc(2026, 12, 6, 10, 8, 0, 500),
      );
    });

    test('空格分隔', () {
      expect(parseServerTime('2026-12-06 18:08:00').toUtc(), expectedUtc);
    });

    test('跨日', () {
      expect(
        parseServerTime('2026-12-07T02:08:00').toUtc(),
        DateTime.utc(2026, 12, 6, 18, 8),
      );
    });

    test('带时区时按自带时区解析', () {
      expect(parseServerTime('2026-12-06T18:08:00+08:00').toUtc(), expectedUtc);
      expect(parseServerTime('2026-12-06T18:08:00+0800').toUtc(), expectedUtc);
      expect(parseServerTime('2026-12-06T10:08:00Z').toUtc(), expectedUtc);
      expect(parseServerTime('2026-12-06T05:08:00-05:00').toUtc(), expectedUtc);
    });

    test('只有日期时取北京时间 0 点', () {
      expect(
        parseServerTime('2026-12-06').toUtc(),
        DateTime.utc(2026, 12, 5, 16),
      );
    });

    test('格式错误抛 FormatException', () {
      expect(() => parseServerTime('abc'), throwsFormatException);
    });

    test('toJson 后再解析时间不变', () {
      final t = parseServerTime('2026-12-06T18:08:00');
      expect(parseServerTime(serverTimeToJson(t)), t);
    });
  });

  test('模型按北京时间解析 createdAt', () {
    final comment = Comment.fromJson({
      'id': 'c1',
      'content': 'hi',
      'author': {'id': 'u1', 'username': 'n'},
      'createdAt': '2026-12-06T18:08',
    });
    expect(comment.createdAt.toUtc(), expectedUtc);
    final decoded = jsonDecode(jsonEncode(comment.toJson())) as Map<String, dynamic>;
    expect(Comment.fromJson(decoded).createdAt, comment.createdAt);
  });
}
