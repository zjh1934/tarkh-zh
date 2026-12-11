# Tarkh 中文友好版（基于上游 v1.3.1）

> 上游：https://github.com/RubenTorney/tarkh

## 改了什么

| 问题 | 上游 | 本分支 |
| --- | --- | --- |
| 顶栏「中文」只是 UI 翻译，不进 prompt | `settings.language` 不参与请求拼装 | 默认简体中文，并注入中文 system prompt |
| 默认没有 system 消息 | `systemPrompt = ''` | 默认「始终使用简体中文回答……」 |
| 开联网后每轮塞一段英文模板 | `formatSearchContext` 只有英/法 | 新增中文分支，标题、指令、提问全部中文 |
| Inkling 兜底注入英文指令 | `Respond to the latest user message in its language.` | 改为中文 |
| 车轱辘话回写历史，越聊越脏 | 引擎无 repetition penalty | App 层 `sanitizeChineseReply` 截断重复行/句，且不写回 `_history` |
| Think 默认开，思维链常是英文 | `think = true` | 默认关闭 |
| 与官方版不能并存 | `dev.quanta.quanta_app` | `dev.tarkh.cn` |

## 安装

Releases 里下载 `tarkh-zh-cn-arm64.apk`，直接安装（可与官方版并存，数据独立，默认中文设置一定会生效）。

## 必须说清的局限

这是 **App / prompt 层** 的中文友好，不是重训权重。上游 `96E-Turbo` 剪掉 62.5% 专家、
MoE 压到 Q2，中文理解本身被压缩削弱，中文校准语料也没公开。
要更好的中文理解，换 `256E-Unpruned`（0% 剪枝，16GB+ 内存）或换 MiniCPM5 档。

原生引擎（quanta_core）未改动，本分支复用官方 v1.3.1 APK 内的 .so，由 CI 注入 jniLibs。
模型权重、量化工具链仍归上游作者所有，本分支只改 Flutter / Kotlin 层。
