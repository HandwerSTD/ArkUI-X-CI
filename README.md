# ArkUI-X CI & Containerized Build

本仓库提供两套 ArkUI-X 最新源码编译方案：

1. **GitHub Actions 云端编译 iOS SDK**（使用 GitHub 托管的 macOS runner）：见 [.github/workflows/build-ios-sdk.yml](.github/workflows/build-ios-sdk.yml) 与 [使用说明](docs/github-actions-ios-build.md)
2. **本地 Docker 容器编译 Android SDK**（Ubuntu 22.04 + JDK 18.0.2 + Android NDK 21.3.6528147 / Platform 26 / Build-Tools 28.0.3）：见 [Dockerfile](Dockerfile) 与 [docker-compose.yml](docker-compose.yml)

## 快速开始：GitHub Actions 编译 iOS SDK

打开仓库 **Actions** -> **Build ArkUI-X iOS SDK** -> 点击 **Run workflow**，按需选择 `branch`、`runner`、`runtime_mode`、`gen_full_sdk` 等参数即可运行。

## 快速开始：Docker 编译 Android SDK

```bash
# 1. 构建镜像并启动容器
docker compose up -d --build

# 2. 进入容器同步最新 master 源码
docker exec -it arkuix-android-builder bash -lc '
  cd /workspace/arkui-x
  repo init -u https://gitcode.com/arkui-x/manifest.git -b master --no-repo-verify --depth=1
  repo sync -c --no-tags -j8
  repo forall -c "git lfs pull"
'

# 3. 下载预编译工具链（通过 PYTHONPATH 规避华为云镜像源对 Python-urllib 的 HTTP 403）
docker exec -it arkuix-android-builder bash -lc '
  cd /workspace/arkui-x
  PYTHONPATH=/opt/python-ua-patch bash ./build/prebuilts_download.sh --build-arkuix --skip-ssl --disable-rich
'

# 4. 编译 Android 目标
docker exec -it arkuix-android-builder bash -lc '
  cd /workspace/arkui-x
  ./build.sh --product-name arkui-x --target-os android
'
```
