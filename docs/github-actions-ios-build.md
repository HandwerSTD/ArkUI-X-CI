# 使用 GitHub Actions 编译 ArkUI-X iOS SDK

工作流文件位于 [build-ios-sdk.yml](../.github/workflows/build-ios-sdk.yml)。

## 使用方式

1. 在 GitHub 打开仓库 **Actions** -> **Build ArkUI-X iOS SDK** -> 点击 **Run workflow**。
2. 首次运行直接保持默认参数即可：`target_scope=arm64-device-and-sim`（含真机 ARM64 + ARM64 模拟器，跳过 Intel x86_64 模拟器）、`runtime_mode=release`、`runner=macos-15`。

## 关键参数说明

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `branch` | `master` | `arkui-x/manifest` 的分支或 Tag（如 `master`、`ArkUI-X-1.0.0-Release`） |
| `runner` | `macos-15` | 推荐 `macos-15`（Apple Silicon，速度快且预装最新 Xcode） |
| `target_scope` | `arm64-device-and-sim` | `arm64-device-and-sim`（默认，编真机 ARM64 + ARM64 模拟器，跳过 x86_64 模拟器省 1/3 时间并正常产出 `.xcframework`）；`arm64-device-only` 仅编真机；`all` 编真机 + 双模拟器 |
| `runtime_mode` | `release` | 可选 `release` / `debug` / `profile` |
| `gen_full_sdk` | `false` | 仅在 `target_scope=all` 时生效，同时编译 release/debug/profile 全版本 SDK |
| `xcode_path` | 空 | 留空使用 runner 默认 Xcode；如需固定版本可填如 `/Applications/Xcode_16.2.app` |
| `extra_gn_args` | 空 | 额外 GN 参数，空格分隔 |
| `soft_timeout_minutes` | `290` | 软超时分钟数（默认 4 小时 50 分）；到点会优雅中止并**优先保存 `ccache` 缓存**，避免撞上 GitHub 6 小时硬超时白跑 |
| `publish_release` | `false` | 设为 `true` 会自动将产物发布到 GitHub Release |

## 工作流已内置的踩坑修复与优化

1. **修复海外节点 npm 卡死与 ohpm 503**：自动将 `build.sh` 与 `prebuilts_download.sh` 的 npm 源切换为 `https://registry.npmjs.org/`（保留 `@ohos` 源），配置 npm 30s 超时防挂起，并跳过纯 SDK 编译不需要的 `oh-command-line-tools`（海外常 503）。
2. **修复 `build/misc/mac/find_sdk.py` 不认 macOS 15+ SDK**：自动放宽正则支持 `MacOSX15+` / `MacOSX26+`。
3. **绕过 `raw.gitcode.com` WAF 418 与华为云 403**：通过 Homebrew 直接安装 `repo`，并在 `prebuilts_download.sh` 注入浏览器 User-Agent。
4. **预编译工具链缓存 + `ccache` 跨次接力缓存**：
   - 按 `prebuilts_download_config.json` 哈希缓存 `openharmony_prebuilts` 压缩包（约 2 GB，远小于解压后的 11 GB），下次触发直接跳过跨洋下载、本地直接校验解压，保存完缓存后即删除压缩包释放磁盘；
   - `ccache` 上限设为 `5G`（与工具链缓存合计约 7 GB，安全低于 GitHub 单仓库 10 GB 缓存上限，不会互相挤出）；若选择了 `target_scope=all` 单次来不及编完，290 分钟时会自动落盘保存 `ccache`，再次触发即可接力完成。
5. **每 5 分钟心跳日志**：打印当前最占 CPU 的进程、磁盘剩余空间与 `ccache` 统计，一眼判断是正在全速编译还是卡住。
