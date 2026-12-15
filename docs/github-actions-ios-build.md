# 使用 GitHub Actions 编译 ArkUI-X iOS SDK

工作流文件位于 [build-ios-sdk.yml](../.github/workflows/build-ios-sdk.yml)。

## 使用方式

1. 在 GitHub 新建一个仓库（**建议 Public 仓库**以获得免费 macOS runner 额度；Private 仓库会按分钟计费，macOS runner 按 10x 计费）。
2. 将 `.github/workflows/build-ios-sdk.yml` 推送到该仓库默认分支（例如 `main`）。
3. 打开仓库的 **Actions** -> **Build ArkUI-X iOS SDK** -> 点击 **Run workflow**。

## 关键参数说明

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `branch` | `master` | `arkui-x/manifest` 的分支或 Tag（如 `master`、`ArkUI-X-1.0.0-Release`） |
| `runner` | `macos-15` | 推荐 `macos-15`（Apple Silicon，速度快且预装最新 Xcode） |
| `runtime_mode` | `release` | 可选 `release` / `debug` / `profile` |
| `gen_full_sdk` | `false` | 设为 `true` 会同时编译 release/debug/profile 全版本 SDK（耗时和磁盘占用明显增加） |
| `xcode_path` | 空 | 留空使用 runner 默认 Xcode；如需固定版本可填如 `/Applications/Xcode_16.2.app` |
| `extra_gn_args` | 空 | 额外 GN 参数，空格分隔，例如 `build_target_arch="arm64"`（仅编真机 arm64，进一步提速省空间） |
| `publish_release` | `false` | 设为 `true` 会自动将产物发布到 GitHub Release，方便下载大文件 |

## 工作流已内置的关键踩坑处理

1. **自动清理 macOS runner 磁盘空间**：GitHub 托管的 macOS runner 初始剩余空间紧张，脚本会自动保留当前激活的 Xcode 并删除其他冗余 Xcode、Android SDK、无用浏览器/工具链缓存以及下载后的 `openharmony_prebuilts` 压缩包，尽可能腾出空间。
2. **修复华为云镜像源 403 问题**：通过 `PYTHONPATH` 注入轻量 `sitecustomize.py` 设置浏览器 `User-Agent`，避免 `prebuilts_download.sh` 下载华为云工具链时触发 HTTP 403。
3. **Apple Silicon (`darwin-arm64`) 路径兼容**：ArkUI-X `prebuilts_download_config.json` 将 macOS 的 `gn`/`ninja` 解压至 `prebuilts/build-tools/darwin-x86/bin`，而 `build.sh` 在 arm64 下查找 `darwin-arm64/bin`，脚本会自动建立软链并确保 Rosetta 2 可用。
4. **失败自动留存日志**：若编译失败，会自动将 `build_ios.log` 上传为 Artifact（保留 7 天）方便排查。

## 注意事项

- GitHub 免费托管 `macos-15` runner 存在单 Job 6 小时超时与本地磁盘上限；首次测试建议先保持 `gen_full_sdk=false`，必要时配合 `extra_gn_args` 缩小目标架构（如 `build_target_arch="arm64"`）。
- 如需将 `publish_release` 设为 `true`，请确保仓库 **Settings -> Actions -> General -> Workflow permissions** 允许 `Read and write permissions`（工作流中也已声明 `permissions: contents: write`）。
