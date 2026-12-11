/// 中文友好版模型目录：全部走国内可达源（魔搭 / HF-Mirror / AtomGit / GitCode）。
///
/// 设计原则：
/// 1) 主体是手机真能跑的 4B / 8B GGUF（Q4_K_M 为主）；
/// 2) 上游 35B 原生包单独成组并置顶显眼警示，避免 12GB 机误下；
/// 3) 「宽松对齐 / 去审查」全部是第三方去拒绝方向产物，单独分组、单独标风险；
/// 4) 每条同时给「页面」「文件直链（仅已核实文件名）」「命令行」，
///    直链若返回网页说明镜像尚未缓存，退回页面链接即可。
enum ZhModelGroup {
  daily4b('4B 级 · 中文日常', '8GB 手机推荐，2.5–2.8 GB'),
  quality8b('8B 级 · 质量优先', '12GB+ 内存，约 5 GB'),
  relaxed('宽松对齐 · 第三方', '去拒绝方向产物，风险自担'),
  upstream('上游原生引擎专用', '高内存，需 Tarkh 私有格式'),
  tools('工具与加速包', '小模型 / 草稿包 / 视觉塔'),
  ;

  const ZhModelGroup(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

enum ZhSource {
  modelScope('魔搭', '国内直连'),
  hfMirror('HF 镜像', 'hf-mirror.com'),
  atomGit('AtomGit', '国内镜像'),
  gitCode('GitCode', '国内镜像'),
  ;

  const ZhSource(this.label, this.note);
  final String label;
  final String note;
}

class ZhModel {
  const ZhModel({
    required this.id,
    required this.name,
    required this.group,
    required this.source,
    required this.params,
    required this.quant,
    required this.sizeGb,
    required this.minRamGb,
    required this.pageUrl,
    required this.summary,
    this.fileUrl,
    this.cli,
    this.chineseFit = '好',
    this.risk,
    this.highRamWarning = false,
    this.needsCompanion = false,
  });

  final String id;
  final String name;
  final ZhModelGroup group;
  final ZhSource source;
  final String params;
  final String quant;
  final double sizeGb;
  final int minRamGb;
  final String pageUrl;
  final String? fileUrl;
  final String? cli;
  final String summary;
  final String chineseFit;
  final String? risk;
  final bool highRamWarning;
  final bool needsCompanion;
}

const String _ms = 'https://modelscope.cn/models/';
const String _msFile =
    'https://www.modelscope.cn/api/v1/models/';
const String _hf = 'https://hf-mirror.com/';

String _msDirect(String repo, String file) =>
    '${_msFile}$repo/repo?Revision=master&FilePath=$file';

String _hfDirect(String repo, String file) =>
    '${_hf}$repo/resolve/main/$file?download=true';

/// 置顶警示：上游默认主推的 35B 包门槛最高、中文最弱，必须一眼看见。
final ZhModel kHighRamWarningModel = ZhModel(
  id: 'qwen4-35b-tarkh',
  name: 'Qwen4-35B-A3B · Tarkh Mobile 96E-Turbo',
  group: ZhModelGroup.upstream,
  source: ZhSource.hfMirror,
  params: '35B-A3B MoE',
  quant: 'Q4Core-Q2-PV / 剪枝 62.5%',
  sizeGb: 10.10,
  minRamGb: 16,
  pageUrl: '${_hf}RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
  cli: 'HF_ENDPOINT=https://hf-mirror.com hf download RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF --local-dir ./qwen4',
  summary:
      '上游默认主推档。10.10 GiB 磁盘 / 约 4.74 GiB 活跃内存，需 16GB+ 手机；'
      '剪掉 62.5% 专家且 MoE 压到 Q2，中文理解与指令跟随明显偏弱，'
      '并需同目录的 qwen4-dflash2-q4.pack 草稿包才能跑到标称速度。',
  chineseFit: '弱',
  highRamWarning: true,
  needsCompanion: true,
);

final List<ZhModel> kZhModels = [
  // ---- 4B 级 · 中文日常 ----
  ZhModel(
    id: 'qwen3-4b-q4km',
    name: 'Qwen3-4B · Q4_K_M（首选）',
    group: ZhModelGroup.daily4b,
    source: ZhSource.modelScope,
    params: '4B',
    quant: 'Q4_K_M',
    sizeGb: 2.5,
    minRamGb: 8,
    pageUrl: '${_ms}Qwen/Qwen3-4B-GGUF',
    fileUrl: _msDirect('Qwen/Qwen3-4B-GGUF', 'Qwen3-4B-Q4_K_M.gguf'),
    cli:
        'modelscope download --model Qwen/Qwen3-4B-GGUF Qwen3-4B-Q4_K_M.gguf --local_dir ./models',
    summary: '阿里官方中文模型，Apache-2.0。中文跟随最好，8GB 机最稳的甜点档。',
    chineseFit: '很好',
  ),
  ZhModel(
    id: 'qwen3-4b-2507',
    name: 'Qwen3-4B-Instruct-2507 · Q4_K_M',
    group: ZhModelGroup.daily4b,
    source: ZhSource.modelScope,
    params: '4B',
    quant: 'Q4_K_M',
    sizeGb: 2.5,
    minRamGb: 8,
    pageUrl: '${_ms}Voconly/Qwen3-4B-Instruct-2507-Q4_K_M-GGUF',
    fileUrl: _msDirect('Voconly/Qwen3-4B-Instruct-2507-Q4_K_M-GGUF',
        'Qwen3-4B-Instruct-2507-Q4_K_M.gguf'),
    cli:
        'modelscope download --model Voconly/Qwen3-4B-Instruct-2507-Q4_K_M-GGUF Qwen3-4B-Instruct-2507-Q4_K_M.gguf --local_dir ./models',
    summary: '2507 指令版量化，日常问答偏稳；与官方 4B 二选一即可。',
    chineseFit: '很好',
  ),
  ZhModel(
    id: 'qwen35-4b',
    name: 'Qwen3.5-4B · Q4_K_M',
    group: ZhModelGroup.daily4b,
    source: ZhSource.modelScope,
    params: '4.21B',
    quant: 'Q4_K_M',
    sizeGb: 2.71,
    minRamGb: 8,
    pageUrl: '${_ms}diodel/Qwen3.5-4B-Q4_K_M-GGUF',
    fileUrl:
        _msDirect('diodel/Qwen3.5-4B-Q4_K_M-GGUF', 'Qwen3.5-4B-Q4_K_M.gguf'),
    cli:
        'modelscope download --model diodel/Qwen3.5-4B-Q4_K_M-GGUF Qwen3.5-4B-Q4_K_M.gguf --local_dir ./models',
    summary: '较新的 Qwen3.5 架构，Apache-2.0。若引擎报架构不支持，退回 Qwen3-4B。',
    chineseFit: '很好',
  ),
  ZhModel(
    id: 'translategemma-4b',
    name: 'TranslateGemma-4B · 翻译专用',
    group: ZhModelGroup.daily4b,
    source: ZhSource.modelScope,
    params: '4B',
    quant: 'Q4_K_M / Q8_0',
    sizeGb: 2.6,
    minRamGb: 8,
    pageUrl: '${_ms}42ailab/TranslateGemma-4B-GGUF',
    cli:
        'modelscope download --model 42ailab/TranslateGemma-4B-GGUF --local_dir ./models',
    summary: '55 语种翻译专用，中英互译质量高于同尺寸通用模型；不适合开放聊天。',
    chineseFit: '好',
  ),

  // ---- 8B 级 ----
  ZhModel(
    id: 'qwen3-8b-q4km',
    name: 'Qwen3-8B · Q4_K_M',
    group: ZhModelGroup.quality8b,
    source: ZhSource.modelScope,
    params: '8B',
    quant: 'Q4_K_M',
    sizeGb: 5.03,
    minRamGb: 12,
    pageUrl: '${_ms}Qwen/Qwen3-8B-GGUF',
    fileUrl: _msDirect('Qwen/Qwen3-8B-GGUF', 'Qwen3-8B-Q4_K_M.gguf'),
    cli:
        'modelscope download --model Qwen/Qwen3-8B-GGUF Qwen3-8B-Q4_K_M.gguf --local_dir ./models',
    summary: '官方 8B，推理与长文更强，但需 12GB+ 内存并关掉后台 App。',
    chineseFit: '很好',
  ),

  // ---- 宽松对齐（第三方去审查） ----
  ZhModel(
    id: 'qwen3-4b-uncensored',
    name: 'Qwen3-4B-Uncensored · Q4_K_M',
    group: ZhModelGroup.relaxed,
    source: ZhSource.hfMirror,
    params: '4B',
    quant: 'Q4_K_M',
    sizeGb: 2.50,
    minRamGb: 8,
    pageUrl: '${_hf}hletrd/Qwen3-4B-Uncensored-GGUF',
    fileUrl:
        _hfDirect('hletrd/Qwen3-4B-Uncensored-GGUF', 'Qwen3-4B-Uncensored-Q4_K_M.gguf'),
    cli:
        'HF_ENDPOINT=https://hf-mirror.com hf download hletrd/Qwen3-4B-Uncensored-GGUF Qwen3-4B-Uncensored-Q4_K_M.gguf --local-dir ./models',
    summary:
        '社区 Abliterated 版：移除拒绝方向，HarmBench 拒答率由 72% 降至 2%，'
        'Apache-2.0，带 imatrix 校准。中文底子仍是 Qwen3-4B。',
    chineseFit: '好',
    risk: '第三方去对齐产物，非阿里官方，输出不再受安全对齐约束；请自行判断使用场景与合规边界。',
  ),
  ZhModel(
    id: 'qwen3-vl-4b-unredacted',
    name: 'Qwen3-VL-4B · Unredacted（视觉）',
    group: ZhModelGroup.relaxed,
    source: ZhSource.atomGit,
    params: '4B VL',
    quant: 'GGUF 多档',
    sizeGb: 3.0,
    minRamGb: 8,
    pageUrl:
        'https://atomgit.com/hf_mirrors/Dani-3/Qwen3-VL-4B-Instruct-Unredacted-MAX-GGUF',
    summary: '4B 视觉语言模型的少受限 GGUF，国内 AtomGit 镜像。看图需另配 mmproj。',
    chineseFit: '好',
    risk: '第三方弱化了拒绝机制；文件名与量化档以页面为准，本页只给仓库入口。',
    needsCompanion: true,
  ),

  // ---- 上游原生（高内存） ----
  kHighRamWarningModel,
  ZhModel(
    id: 'qwen4-256e',
    name: 'Qwen4-35B-A3B · 256E-Unpruned',
    group: ZhModelGroup.upstream,
    source: ZhSource.hfMirror,
    params: '35B-A3B MoE',
    quant: 'IQ4XS / 0% 剪枝',
    sizeGb: 15.42,
    minRamGb: 16,
    pageUrl: '${_hf}RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
    summary: '0% 剪枝，中文与推理明显好于 96E-Turbo，但 15.42 GiB，只建议 16GB+ 机。',
    chineseFit: '中',
    highRamWarning: true,
  ),
  ZhModel(
    id: 'minicpm5-15b',
    name: 'MiniCPM5-15B-A2.5B · Tarkh Mobile',
    group: ZhModelGroup.upstream,
    source: ZhSource.hfMirror,
    params: '15B-A2.5B MoE',
    quant: '0% 剪枝',
    sizeGb: 5.74,
    minRamGb: 12,
    pageUrl: '${_hf}RTorney/MiniCPM5-15B-A2.5B-Tarkh-Mobile-GGUF',
    summary: '面壁官方中文模型，0% 剪枝，中文跟随比 Qwen4 Turbo 档正常得多。',
    chineseFit: '很好',
  ),
  ZhModel(
    id: 'inkling2-mini',
    name: 'Inkling-2-Mini · 128K 常驻',
    group: ZhModelGroup.upstream,
    source: ZhSource.hfMirror,
    params: '27B MoE',
    quant: 'Q4_0 / 循环层',
    sizeGb: 3.17,
    minRamGb: 8,
    pageUrl: '${_hf}RTorney/Inkling-2-Mini-Tarkh-Mobile',
    summary: '3.17 GiB 跑 128K 上下文，24 物理层循环当 48 层用；英语/代码向，中文一般。',
    chineseFit: '中',
  ),

  // ---- 工具与加速包 ----
  ZhModel(
    id: 'tarkh-agent-gallery',
    name: 'Tarkh Agent 小模型合集（0.4–5 GB）',
    group: ZhModelGroup.tools,
    source: ZhSource.hfMirror,
    params: '0.6B–8B',
    quant: 'Q4_0 / Q4_K_M',
    sizeGb: 1.2,
    minRamGb: 6,
    pageUrl: '${_hf}RTorney/Tarkh-Agent-Mobile-GGUF',
    cli:
        'HF_ENDPOINT=https://hf-mirror.com hf download RTorney/Tarkh-Agent-Mobile-GGUF --local-dir ./models',
    summary: '蒸馏/QAT 小模型：Qwen3、Gemma3、Phi-4-mini、离线生成 PPTX 的 0.8B 等。',
    chineseFit: '中',
  ),
  ZhModel(
    id: 'dflash2-pack',
    name: 'qwen4-dflash2-q4.pack（草稿加速）',
    group: ZhModelGroup.tools,
    source: ZhSource.hfMirror,
    params: '草稿',
    quant: 'Q4',
    sizeGb: 0.21,
    minRamGb: 6,
    pageUrl: '${_hf}RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
    fileUrl: _hfDirect('RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
        'qwen4-dflash2-q4.pack'),
    summary: '212 MiB。与 35B 主模型放同一目录，App 自动识别；缺它 decode 约减半。',
    chineseFit: '—',
    needsCompanion: true,
  ),
  ZhModel(
    id: 'mmproj-q8',
    name: 'mmproj-Qwen4-35B-A3B-Q8_0.gguf（视觉塔）',
    group: ZhModelGroup.tools,
    source: ZhSource.hfMirror,
    params: 'ViT',
    quant: 'Q8_0',
    sizeGb: 0.59,
    minRamGb: 8,
    pageUrl: '${_hf}RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
    fileUrl: _hfDirect('RTorney/Qwen4-35B-A3B-Tarkh-Mobile-GGUF',
        'mmproj-Qwen4-35B-A3B-Q8_0.gguf'),
    summary: '586 MiB。导入后输入栏才出现「眼睛」；不看图就别装，省约 600 MiB。',
    chineseFit: '—',
    needsCompanion: true,
  ),
];
