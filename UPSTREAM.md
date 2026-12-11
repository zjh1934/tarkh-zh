# 与上游的关系

本仓库是 [`RubenTorney/tarkh`](https://github.com/RubenTorney/tarkh) 的非官方二次开发版（fork），
基线版本 **v1.3.1**（上游 commit `e39c436`）。

## 边界

- **不改**：`quanta_core/` 原生引擎、模型权重、量化格式、`.pack` 草稿包。
- **只改**：`quanta_app/` 的 Flutter / Kotlin 层、默认配置、联网搜索模板、CI 打包。
- 原生 `.so` 直接复用官方 v1.3.1 APK，由 CI 注入 `jniLibs`，不重编 C++。
- 上游仓库目前 **没有 LICENSE 文件**。本分支新增的文档与 `zh_reply_guard.dart` 可按 MIT 使用，
  其余代码的权利状态沿用上游，商用前请自行确认。

## 同步上游

```bash
git remote add upstream https://github.com/RubenTorney/tarkh.git
git fetch upstream
git merge upstream/main          # 或 rebase，解决冲突后推送
```

同步后重新跑 Actions 里的 `Build Tarkh 中文友好版 APK`，发布新 Release。

## 回馈上游

- 引擎 / 模型 / 量化问题 → [上游 Issues](https://github.com/RubenTorney/tarkh/issues)
- 中文文档或通用改进 → 从干净的 `upstream/main` 分支开小 PR，不要拿本分支 `main` 直接提
- 中文版专属问题 → [本仓库 Issues](https://github.com/zjh1934/tarkh-zh/issues)

## 让上游访客找到这里

- 上游 [Forks 页面](https://github.com/RubenTorney/tarkh/forks) 自动列出本仓库（可按最近更新 / 星标排序）
- 上游 [Network / members](https://github.com/RubenTorney/tarkh/network/members)
- 向上游提交的社区版链接 PR（若被合并，会出现在上游 README）
- 本仓库 `README.md` 首屏与 About 描述均含 `tarkh` / `RubenTorney/tarkh` 字样，便于 GitHub 与搜索引擎检索
