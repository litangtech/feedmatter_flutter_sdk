/// 服务端时间解析。
///
/// 服务端用 Java `LocalDateTime` 记录时间，返回的字符串不带时区，
/// 例如 `2026-12-06T18:08:00`、`2026-12-06T18:08`（秒为 0 时省略）、
/// `2026-12-06T18:08:00.123456`，实际是北京时间。
/// `DateTime.parse` 会把这种字符串当成手机本地时间，只有 UTC+8 的手机碰巧正确。
library;

/// 服务端写入时间所用的时区偏移（北京时间，无夏令时）。
const Duration serverUtcOffset = Duration(hours: 8);

/// 时间部分之后带 `Z` 或 `±hh[:mm]` 时区后缀。
final RegExp _zoneSuffix = RegExp(
  r'[T ]\d{2}(?::?\d{2}(?::?\d{2}(?:[.,]\d+)?)?)?\s*(?:[zZ]|[+-]\d{2}(?::?\d{2})?)$',
);

final RegExp _hasTime = RegExp(r'[T ]\d{2}');

/// 解析服务端返回的时间，返回手机本地时区的 [DateTime]。
///
/// - 不带时区：按北京时间解析。
/// - 带时区（`Z`、`+08:00` 等）：按字符串自带的时区解析，兼容服务端以后改为输出带时区的格式。
///
/// 格式不合法时抛出 [FormatException]，与 `DateTime.parse` 一致。
DateTime parseServerTime(String value) {
  final text = value.trim();
  if (_zoneSuffix.hasMatch(text)) {
    return DateTime.parse(text).toLocal();
  }
  // 补上 Z 让 Dart 按 UTC 读取各字段，避免本地夏令时切换时刻的歧义，再减去北京时间的偏移
  final utcText = _hasTime.hasMatch(text) ? '${text}Z' : '${text}T00:00Z';
  return DateTime.parse(utcText).subtract(serverUtcOffset).toLocal();
}

/// 序列化为带 `Z` 的 UTC 时间，再经 [parseServerTime] 解析时不会被当成北京时间。
String serverTimeToJson(DateTime value) => value.toUtc().toIso8601String();
