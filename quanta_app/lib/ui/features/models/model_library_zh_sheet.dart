import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/native_engine.dart';
import '../../../domain/models/model_catalog.dart';
import '../../../domain/models/model_catalog_zh.dart';

/// 中文友好版「模型下载」页。
///
/// 与上游 RAM Library 的区别：
/// - 全部换国内可达源（魔搭 / HF-Mirror / AtomGit / GitCode）；
/// - 按「4B 日常 / 8B 质量 / 宽松对齐 / 上游原生 / 工具」分组；
/// - 上游默认主推的 35B 包置顶做显眼的高内存警示；
/// - 每条给页面、文件直链（已核实文件名才给）、命令行三种获取方式。
class ModelLibraryZhSheet extends StatefulWidget {
  const ModelLibraryZhSheet({
    super.key,
    required this.memory,
    required this.installedModels,
    required this.onOpenUrl,
    required this.dropFolder,
    this.busy = false,
  });

  final EngineMemory? memory;
  final List<LocalModel> installedModels;
  final Future<void> Function(String url) onOpenUrl;
  final String? dropFolder;
  final bool busy;

  @override
  State<ModelLibraryZhSheet> createState() => _ModelLibraryZhSheetState();
}

class _ModelLibraryZhSheetState extends State<ModelLibraryZhSheet> {
  final _search = TextEditingController();
  String _query = '';
  ZhModelGroup? _group;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  double? get _ramGb {
    final total = widget.memory?.total;
    if (total == null || total <= 0) return null;
    return RamTier.nominalDeviceRamGb(total);
  }

  Future<void> _copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已复制$what'), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ram = _ramGb;

    final models = kZhModels.where((m) {
      if (_group != null && m.group != _group) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return ('${m.name} ${m.id} ${m.summary} ${m.params} ${m.source.label}')
          .toLowerCase()
          .contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _highRamWarning(context),
        const SizedBox(height: 10),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: '搜索模型 / 参数 / 来源…',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip(null, '全部'),
              for (final g in ZhModelGroup.values) _chip(g, g.title),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          ram == null
              ? '未能读取设备内存，请按机型自行判断'
              : '检测到约 ${ram.toStringAsFixed(0)} GB 内存 · 标「装不下」的请跳过',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        if (widget.dropFolder != null) _dropHint(context),
        for (final m in models) _card(context, m, ram),
        const SizedBox(height: 8),
        Text(
          '说明：模型权重均来自第三方仓库，本页只做索引，不托管任何权重。'
          '通用 GGUF 走 llama.cpp 兼容路径，不是 quanta_core 原生加速；'
          '上游 Tarkh 仓库没有 LICENSE 文件，商用前请自行确认权利状态。',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _chip(ZhModelGroup? group, String label) {
    final selected = _group == group;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 11.5)),
        selected: selected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => setState(() => _group = group),
      ),
    );
  }

  Widget _highRamWarning(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final m = kHighRamWarningModel;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.error.withValues(alpha: 0.55), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 19, color: scheme.error),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  '⚠ 上游默认模型门槛很高，别急着下',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            '${m.name}：${m.sizeGb.toStringAsFixed(2)} GiB 磁盘，'
            '需 ${m.minRamGb}GB+ 内存，剪枝 62.5%、MoE 压到 Q2，'
            '中文理解与指令跟随明显偏弱，还需另下 .pack 草稿包。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Text(
            '中文日常建议先装 4B 档：Qwen3-4B-Q4_K_M（2.5GB，8GB 手机可跑）。',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _dropHint(BuildContext context) {
    final f = widget.dropFolder!.replaceFirst('/storage/emulated/0', '');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text('下载好的 .gguf / .pack 放进 $f，然后回 App 点 Rescan。',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, ZhModel m, double? ram) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tooBig = ram != null && ram < m.minRamGb;
    final risky = m.risk != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(
          color: tooBig
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    m.name,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                _tag(m.source.label, scheme.primaryContainer),
                const SizedBox(width: 5),
                _tag(tooBig ? '装不下' : '${m.minRamGb}GB+',
                    tooBig ? scheme.errorContainer : scheme.secondaryContainer),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              '${m.params} · ${m.quant} · ${m.sizeGb.toStringAsFixed(2)} GB · 中文 ${m.chineseFit}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(m.summary, style: theme.textTheme.bodySmall),
            if (risky) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: scheme.errorContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('⚠ ${m.risk}', style: theme.textTheme.bodySmall),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => widget.onOpenUrl(m.pageUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: const Text('打开下载页', style: TextStyle(fontSize: 11.5)),
                ),
                if (m.fileUrl != null)
                  OutlinedButton.icon(
                    onPressed: () => _copy(m.fileUrl!, '文件直链'),
                    icon: const Icon(Icons.link_rounded, size: 15),
                    label: const Text('复制直链', style: TextStyle(fontSize: 11.5)),
                  ),
                if (m.cli != null)
                  OutlinedButton.icon(
                    onPressed: () => _copy(m.cli!, '下载命令'),
                    icon: const Icon(Icons.terminal_rounded, size: 15),
                    label: const Text('复制命令', style: TextStyle(fontSize: 11.5)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 10)),
    );
  }
}
