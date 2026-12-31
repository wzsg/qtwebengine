FROM python:3.11-slim-bookworm
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y \
    build-essential clang-19 lld-19 llvm-19 libclang-rt-19-dev libclang-19-dev cmake ninja-build bison flex gperf perl git ca-certificates curl file pkg-config p7zip-full unzip xz-utils python3 python-is-python3 \
    libx11-dev libx11-xcb-dev libxcomposite-dev libxcursor-dev libxdamage-dev libxext-dev libxfixes-dev libxi-dev libxkbcommon-dev libxkbcommon-x11-dev libxrandr-dev libxrender-dev libxtst-dev libxss-dev libxshmfence-dev libxkbfile-dev libxcb1-dev libxcb-cursor-dev libxcb-glx0-dev libxcb-dri3-dev libxcb-keysyms1-dev libxcb-image0-dev libxcb-randr0-dev libxcb-shm0-dev libxcb-icccm4-dev libxcb-sync-dev libxcb-xfixes0-dev libxcb-shape0-dev libxcb-xinerama0-dev libxcb-xkb-dev \
    libegl1-mesa-dev libgl-dev libgles2-mesa-dev libvulkan-dev libgbm-dev libdrm-dev libnss3-dev libnspr4-dev libasound2-dev libatk1.0-dev libatk-bridge2.0-dev libatspi2.0-dev libcups2-dev libcairo2-dev libdbus-1-dev libfontconfig1-dev libfreetype6-dev libglib2.0-dev libgtk-3-dev libjpeg-dev libpng-dev libpulse-dev libpci-dev libudev-dev libwayland-dev zlib1g-dev && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir 'nodejs-wheel==22.14.0' 'html5lib==1.1' 'cmake>=3.30,<4' 'ninja>=1.12' jinja2 six packaging pyyaml setuptools
ENV PATH=/usr/lib/llvm-19/bin:$PATH CC=clang CXX=clang++
WORKDIR /lab
