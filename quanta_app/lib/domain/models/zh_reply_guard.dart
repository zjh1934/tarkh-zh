/// 中文友好输出护栏。
///
/// 低比特量化（96E-Turbo / Q4Core-Q2-PV）模型容易出现整句复读，
/// 而引擎层没有 repetition penalty 接口。这里在 App 层截断循环，
/// 并防止复读内容写回 _history 形成越来越长的脏 KV 前缀。
///
/// 另外：Qwen 系列权重里带有一段英文自我介绍模板，剪枝量化后
/// system prompt 也压不住，遇到「自我介绍一下」会整段背英文。
/// 这里对短小的纯英文身份回答做一次定向覆写。
final RegExp _kIdentityEn = RegExp(
  r"I\s*'*m an AI assistant|I am an AI assistant|developed by Alibaba Cloud|How can I (?:assist|help) you",
  caseSensitive: false,
);
final RegExp _kHan = RegExp(r'[\u4e00-\u9fff]');
final RegExp _kLatin = RegExp(r'[A-Za-z]');

const String _kChineseSelfIntro =
    '我是运行在这台手机上的本地 AI 助手，可以回答问题、写文字、辅助编程。'
    '请用中文告诉我你需要什么。';

String _rewriteEnglishIdentity(String input) {
  final text = input.trim();
  if (text.length > 400) return input;
  if (_kHan.allMatches(text).length >= 8) return input;
  if (_kLatin.allMatches(text).length < 20) return input;
  if (!_kIdentityEn.hasMatch(text)) return input;
  return _kChineseSelfIntro;
}

String sanitizeChineseReply(String input) {
  if (input.isEmpty) return input;
  final text = _rewriteEnglishIdentity(input);
  if (text != input) return text;

  final lines = text.split('\n');
  final seenLines = <String>{};
  for (var i = 0; i < lines.length; i++) {
    final key = lines[i].trim();
    if (key.length < 8) continue;
    if (!seenLines.add(key)) {
      final kept = lines.take(i).join('\n').trimRight();
      return kept.isEmpty ? text : kept;
    }
  }

  final sentences = <String>[];
  var buf = StringBuffer();
  for (final ch in text.split('')) {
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
  return text;
}
