FROM docker.1ms.run/library/ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Shanghai \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# Use Huawei Cloud Ubuntu 22.04 mirror for fast package downloads
RUN sed -i 's|http://archive.ubuntu.com/ubuntu|http://repo.huaweicloud.com/ubuntu|g; s|http://security.ubuntu.com/ubuntu|http://repo.huaweicloud.com/ubuntu|g' /etc/apt/sources.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates tzdata && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Switch /bin/sh from dash to bash (required by ArkUI-X build.sh)
RUN echo "dash dash/sh boolean false" | debconf-set-selections && \
    dpkg-reconfigure -f noninteractive dash && \
    ln -sf /bin/bash /bin/sh

# Install all packages required by:
# 1) ArkUI-X start-overview.md
# 2) OpenHarmony build/scripts/build_package_list.json (Ubuntu 22.04)
# 3) prebuilts_download.sh & repo & git-lfs
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        binutils \
        git \
        git-lfs \
        gnupg \
        flex \
        bison \
        gperf \
        build-essential \
        zip \
        unzip \
        curl \
        wget \
        patch \
        rsync \
        file \
        bc \
        cpio \
        m4 \
        ccache \
        zlib1g-dev \
        libc6-dev-i386 \
        lib32ncurses-dev \
        libncurses5 \
        x11proto-core-dev \
        libx11-dev \
        lib32z1-dev \
        libgl1-mesa-dev \
        libxml2-utils \
        xsltproc \
        python3 \
        python3-pip \
        python3-venv \
        python-is-python3 \
        ruby \
        openssl \
        libssl-dev \
        libtinfo5 \
        libelf-dev \
        liblz4-tool \
        default-jdk \
        genext2fs \
        u-boot-tools \
        mtools \
        mtd-utils \
        scons \
        gcc-arm-linux-gnueabi \
        gcc-arm-none-eabi \
        pkg-config \
        ninja-build \
        cmake \
        xz-utils \
        openssh-client && \
    rm -rf /var/lib/apt/lists/*

# Install JDK 18.0.2 (recommended by ArkUI-X start-overview.md)
RUN mkdir -p /opt && \
    curl -fSL "https://repo.huaweicloud.com/openjdk/18.0.2/openjdk-18.0.2_linux-x64_bin.tar.gz" -o /tmp/openjdk-18.0.2.tar.gz && \
    tar -xzf /tmp/openjdk-18.0.2.tar.gz -C /opt && \
    rm -f /tmp/openjdk-18.0.2.tar.gz

ENV JAVA_HOME=/opt/jdk-18.0.2
ENV ANDROID_HOME=/opt/android-sdk
ENV PATH=${JAVA_HOME}/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/build-tools/28.0.3:${ANDROID_HOME}/platform-tools:${PATH}

# Install Android Command-Line Tools & required SDK/NDK components:
# - ndk;21.3.6528147
# - platforms;android-26
# - build-tools;28.0.3
# - platform-tools
RUN mkdir -p ${ANDROID_HOME}/cmdline-tools && \
    curl -fSL "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" -o /tmp/cmdline-tools.zip && \
    unzip -q /tmp/cmdline-tools.zip -d /tmp/cmdline-tools-extract && \
    mv /tmp/cmdline-tools-extract/cmdline-tools ${ANDROID_HOME}/cmdline-tools/latest && \
    rm -rf /tmp/cmdline-tools.zip /tmp/cmdline-tools-extract && \
    yes | sdkmanager --sdk_root=${ANDROID_HOME} --licenses >/dev/null || true && \
    sdkmanager --sdk_root=${ANDROID_HOME} --install \
        "ndk;21.3.6528147" \
        "platforms;android-26" \
        "build-tools;28.0.3" \
        "platform-tools"

# Install GitCode repo tool, Python requests, and User-Agent helper for Huawei Cloud mirror (HTTP 403 workaround)
RUN curl -fSL "https://raw.gitcode.com/gitcode-dev/repo/raw/main/repo-py3" -o /usr/local/bin/repo && \
    chmod a+x /usr/local/bin/repo && \
    pip3 install --no-cache-dir -i https://repo.huaweicloud.com/repository/pypi/simple requests && \
    mkdir -p /opt/python-ua-patch && \
    printf 'import urllib.request\nopener = urllib.request.build_opener()\nopener.addheaders = [("User-Agent", "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36")]\nurllib.request.install_opener(opener)\n' > /opt/python-ua-patch/sitecustomize.py

# Configure git & git-lfs defaults for non-interactive repo sync
RUN git lfs install && \
    git config --global user.name "arkuix-builder" && \
    git config --global user.email "arkuix-builder@local.dev" && \
    git config --global color.ui auto && \
    git config --global http.postBuffer 524288000 && \
    git config --global core.longpaths true

ENV CCACHE_DIR=/root/.ccache \
    USE_CCACHE=1

WORKDIR /workspace/arkui-x

CMD ["sleep", "infinity"]
