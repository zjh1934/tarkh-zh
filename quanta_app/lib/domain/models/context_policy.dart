import 'dart:math' as math;

/// 上下文管理策略（context policy / history trimming policy）。
///
/// 这不是「一个滚动开关」，而是「每轮发给模型的对话历史怎么裁剪」的策略族。
/// 上游原本只有 full（全量重发），长对话会直接触发服务端
/// `Prompt + n_predict exceeds loaded context size` 的 400 拒绝。
///
/// 关键工程约束：quanta_core / llama.cpp 服务端按「最长公共前缀」复用 KV。
/// 每轮都掐头会让前缀每轮都变，实测前缀命中率从 ~93% 掉到 ~28%
/// （llama.cpp 社区 compaction 基准）。所以 rolling 采用「批量触发」：
/// 只有估算超过预算才一次性推进窗口起点，之后窗口保持稳定，KV 继续命中。
enum ContextPolicy {
  /// 全量历史：KV 命中率最高，但长对话会撞 400。
  full,

  /// 滚动窗口（推荐）：稳定 system 前缀 + 最近 N 轮；超预算才批量推进。
  rolling,

  /// 要点压缩：滚动时把被丢掉的轮次压成一条「历史要点」放在前面。
  compact,
}

/// 粗略 token 估算：汉字按 1 token/字，其余字符按 ~3.2 字符/token。
/// 不引入 tokenizer，够用于预算判断即可（宁可保守）。
int estimateTokens(String s) {
  if (s.isEmpty) return 0;
  var han = 0;
  var other = 0;
  for (final r in s.runes) {
    if (r >= 0x4e00 && r <= 0x9fff) {
      han++;
    } else {
      other++;
    }
  }
  return han + (other / 3.2).ceil();
}

int _messagesTokens(Iterable<Map<String, dynamic>> msgs) {
  var n = 0;
  for (final m in msgs) {
    final c = m['content'];
    if (c is String) n += estimateTokens(c);
    if (c is List) n += estimateTokens(c.toString());
    n += 8; // role / 模板标记
  }
  return n;
}

/// 持有滚动窗口起点。未超预算时起点不动 —— 这是保住 KV 前缀命中的关键。
class ContextWindow {
  int _start = 0;
  ContextPolicy? _policy;

  void reset() {
    _start = 0;
    _policy = null;
  }

  int get start => _start;

  /// 返回本轮真正发给模型的历史消息。
  List<Map<String, dynamic>> build({
    required List<Map<String, dynamic>> history,
    required ContextPolicy policy,
    required int contextSize,
    required int maxTokens,
    required int rollingTurns,
    required double budgetRatio,
    required String systemPrompt,
  }) {
    if (_policy != policy) {
      _start = 0;
      _policy = policy;
    }
    if (history.isEmpty) return history;
    if (policy == ContextPolicy.full) {
      _start = 0;
      return history;
    }

    // 给回复和模板留位置，避免服务端 400。
    final budget = ((contextSize - maxTokens - 192) * budgetRatio)
        .floor()
        .clamp(256, math.max(256, contextSize - maxTokens - 192));
    final sysTokens = estimateTokens(systemPrompt) + 24;

    // 若当前窗口仍在预算内：起点不动，前缀逐字不变 -> KV 100% 命中。
    if (_start == 0) {
      if (sysTokens + _messagesTokens(history) <= budget) return history;
    } else {
      final tail = history.sublist(_start.clamp(0, history.length));
      if (sysTokens + _messagesTokens(tail) <= budget) return tail;
    }

    // 超预算：一次性推进，直到重新落进预算（批量压缩，而非每轮掐头）。
    var start = _start;
    while (start < history.length) {
      final tail = history.sublist(start);
      if (sysTokens + _messagesTokens(tail) <= budget) break;
      start += 2; // 一次丢一整轮（user + assistant）
    }
    // 至少保留最近 rollingTurns 轮。
    final minKeep = rollingTurns * 2;
    final floorStart = (history.length - minKeep).clamp(0, history.length);
    if (start > floorStart &&
        sysTokens + _messagesTokens(history.sublist(floorStart)) <= budget) {
      start = floorStart;
    }
    start = start.clamp(0, history.length);
    _start = start;
    if (start == 0) return history;

    final kept = history.sublist(start);
    if (policy == ContextPolicy.compact) {
      final dropped = history.sublist(0, start);
      final buf = StringBuffer();
      for (final m in dropped) {
        final c = m['content'];
        if (c is! String || c.trim().isEmpty) continue;
        final first = c.split('\n').first.trim();
        if (first.isEmpty) continue;
        final short = first.length > 90 ? first.substring(0, 90) : first;
        buf.writeln('${m['role'] == 'user' ? '用户' : '助手'}：$short');
        if (buf.length > 900) break;
      }
      return [
        {
          'role': 'system',
          'content':
              '[历史要点] 以下是较早对话的关键句，仅供背景参考，请勿重复：\n${buf.toString().trim()}',
        },
        ...kept,
      ];
    }
    return kept;
  }
}
