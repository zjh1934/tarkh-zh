/// 中文友好输出护栏。
///
/// 低比特量化（96E-Turbo / Q4Core-Q2-PV）模型容易出现整句复读，
/// 而引擎层没有 repetition penalty 接口。这里在 App 层截断循环，
/// 并防止复读内容写回 _history 形成越来越长的脏 KV 前缀。
String sanitizeChineseReply(String input) {
  if (input.isEmpty) return input;

  final lines = input.split('\n');
  final seenLines = <String>{};
  for (var i = 0; i < lines.length; i++) {
    final key = lines[i].trim();
    if (key.length < 8) continue;
    if (!seenLines.add(key)) {
      final kept = lines.take(i).join('\n').trimRight();
      return kept.isEmpty ? input : kept;
    }
  }

  final sentences = <String>[];
  var buf = StringBuffer();
  for (final ch in input.split('')) {
    buf.write(ch);
    if ('。！？!?'.contains(ch)) {
      final s = buf.toString().trim();
      if (s.length >= 8) sentences.add(s);
      buf = StringBuffer();
    }
  }
  final tail = buf.toString().trim();
  if (tail.length >= 8) sentences.add(tail);

  if (sentences.length >= 3) {
    final counts = <String, int>{};
    for (final s in sentences) {
      counts[s] = (counts[s] ?? 0) + 1;
    }
    if (counts.values.any((c) => c >= 3)) {
      return sentences.first;
    }
  }
  return input;
}
