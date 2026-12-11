# 固定包名与固定签名

## 为什么以前要卸载重装

两个原因叠加：

1. **默认值被本地存档覆盖**：上游 `PrefsStore.load()` 里
   `systemPrompt: prefs.getString(...) ?? ''`、`think: ... ?? true`、
   语言跟随系统 locale。旧存档里存过的空 system prompt 会一直压住中文版默认值，
   很多人只能靠「清数据 / 卸载重装」才看到效果。
   → 本版加了 `quanta.zhDefaultsVersion` 一次性迁移（当前版本 2），
   升级后自动写入中文默认值，之后用户自定义仍保留。
2. **签名不稳定**：上游 release 用 Android 默认 debug keystore，
   CI 每次 runner 生成的证书不同，覆盖安装会被系统拒绝。

## 本版做法

- 包名固定 `dev.tarkh.cn`（CI 有 grep 校验），可与官方版 `dev.quanta.quanta_app` 并存。
- CI 注入仓库内固定密钥的 base64（同一份 `tarkh-zh.jks`），
  `build.gradle.kts` 显式引用，签名证书指纹恒定：

```
SHA256: D6:D8:B4:6E:EF:C5:17:FD:94:EA:51:86:CA:B1:FB:DC:99:8E:81:C4:55:D1:4D:FD:06:55:49:92:F8:DB:62:29
Alias:  tarkhzh
```

**直接覆盖安装即可，不用卸载，模型文件和聊天记录都不会丢。**

## 安全说明

这是一把**公开在仓库里**的自测签名密钥，口令也写在 workflow 里。
它只解决「同一项目连续覆盖安装」这一个问题，**不提供任何分发完整性保证**。
请勿用它签发面向公众的正式应用；若要正式发布，请自建私有 keystore 并把
`storePassword` / `keyPassword` 放进 CI Secrets。
