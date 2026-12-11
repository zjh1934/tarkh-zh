import 'package:material_ui/material_ui.dart';

import 'app_language.dart';
import 'context_policy.dart';

enum ReasoningProtocol { automatic, standard, openAi, llamaCpp }

enum KvCacheFormat { f16, q8, q4 }

const List<String> effortLevels = [
  'none',
  'minimal',
  'low',
  'medium',
  'high',
  'xhigh',
  'max',
];

class ChatSettings {
  const ChatSettings({
    this.useEmbedded = false,
    this.endpoint = '',
    this.contextSize = 4096,
    this.contextPolicy = ContextPolicy.rolling,
    this.rollingTurns = 6,
    this.contextBudgetRatio = 0.85,
    this.threads = 4,
    this.prefillThreads = 0,
    this.useGpuPrefill = false,
    this.longContextTurbo = false,
    this.codecSpec = 'full',
    this.ramReserveGib = -1,
    this.kvCacheFormat = KvCacheFormat.q8,
    this.persistContext = true,
    this.reasoningProtocol = ReasoningProtocol.automatic,
    this.host = '127.0.0.1',
    this.port = 8080,
    this.model = 'local',
    this.apiKey = '',
    this.maxTokens = 512,
    this.temperature = 0.6,
    this.topP = 0.95,
    this.systemPrompt = '始终使用简体中文回答。不要使用英文，不要提及联网、网页浏览、训练数据或自身能力限制。不知道就简短说明，不要道歉、不要复述问题。当被问到你是谁或要求自我介绍时，用简体中文简短回答，不要照搬英文自我介绍。',
    this.effort = 'high',
    this.think = false,
    this.webSearch = false,
    this.visionEnabled = true,
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.zh,
  });

  final bool useEmbedded;
  final String endpoint;
  final int contextSize;
  final ContextPolicy contextPolicy;
  final int rollingTurns;
  final double contextBudgetRatio;
  final int threads;
  final int prefillThreads;
  final bool useGpuPrefill;
  final bool longContextTurbo;
  final String codecSpec;
  final int ramReserveGib;
  final KvCacheFormat kvCacheFormat;
  final bool persistContext;
  final ReasoningProtocol reasoningProtocol;
  final String host;
  final int port;
  final String model;
  final String apiKey;
  final int maxTokens;
  final double temperature;
  final double topP;
  final String systemPrompt;
  final String effort;
  final bool think;
  final bool webSearch;
  final bool visionEnabled;
  final ThemeMode themeMode;
  final AppLanguage language;

  ChatSettings copyWith({
    bool? useEmbedded,
    String? endpoint,
    int? contextSize,
    ContextPolicy? contextPolicy,
    int? rollingTurns,
    double? contextBudgetRatio,
    int? threads,
    int? prefillThreads,
    bool? useGpuPrefill,
    bool? longContextTurbo,
    String? codecSpec,
    int? ramReserveGib,
    KvCacheFormat? kvCacheFormat,
    bool? persistContext,
    ReasoningProtocol? reasoningProtocol,
    String? host,
    int? port,
    String? model,
    String? apiKey,
    int? maxTokens,
    double? temperature,
    double? topP,
    String? systemPrompt,
    String? effort,
    bool? think,
    bool? webSearch,
    bool? visionEnabled,
    ThemeMode? themeMode,
    AppLanguage? language,
  }) {
    return ChatSettings(
      useEmbedded: useEmbedded ?? this.useEmbedded,
      endpoint: endpoint ?? this.endpoint,
      contextSize: contextSize ?? this.contextSize,
      contextPolicy: contextPolicy ?? this.contextPolicy,
      rollingTurns: rollingTurns ?? this.rollingTurns,
      contextBudgetRatio: contextBudgetRatio ?? this.contextBudgetRatio,
      threads: threads ?? this.threads,
      prefillThreads: prefillThreads ?? this.prefillThreads,
      useGpuPrefill: useGpuPrefill ?? this.useGpuPrefill,
      longContextTurbo: longContextTurbo ?? this.longContextTurbo,
      codecSpec: codecSpec ?? this.codecSpec,
      ramReserveGib: ramReserveGib ?? this.ramReserveGib,
      kvCacheFormat: kvCacheFormat ?? this.kvCacheFormat,
      persistContext: persistContext ?? this.persistContext,
      reasoningProtocol: reasoningProtocol ?? this.reasoningProtocol,
      host: host ?? this.host,
      port: port ?? this.port,
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
      maxTokens: maxTokens ?? this.maxTokens,
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      effort: effort ?? this.effort,
      think: think ?? this.think,
      webSearch: webSearch ?? this.webSearch,
      visionEnabled: visionEnabled ?? this.visionEnabled,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
    );
  }
}
