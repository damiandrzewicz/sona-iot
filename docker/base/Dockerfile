FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG ARM_GCC_VERSION=14.2.1-1.1
ARG OPENOCD_VERSION=0.12.0-7

ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV TZ=Etc/UTC
ENV ARM_GCC_ROOT=/opt/xpack-arm-none-eabi-gcc-${ARM_GCC_VERSION}
ENV OPENOCD_ROOT=/opt/xpack-openocd-${OPENOCD_VERSION}
ENV PATH=${ARM_GCC_ROOT}/bin:${OPENOCD_ROOT}/bin:/root/.local/bin:${PATH}

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    gdb-multiarch \
    libncursesw6 \
    make \
    ninja-build \
    pkg-config \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    scons \
    software-properties-common \
    tar \
    unzip \
    udev \
    usbutils \
    wget \
    xz-utils \
    build-essential \
    cmake \
    less \
    file \
    jq \
    vim-tiny \
    && rm -rf /var/lib/apt/lists/*

RUN wget -qO- https://github.com/xpack-dev-tools/arm-none-eabi-gcc-xpack/releases/download/v${ARM_GCC_VERSION}/xpack-arm-none-eabi-gcc-${ARM_GCC_VERSION}-linux-x64.tar.gz \
    | tar -xz -C /opt

RUN wget -qO- https://github.com/xpack-dev-tools/openocd-xpack/releases/download/v${OPENOCD_VERSION}/xpack-openocd-${OPENOCD_VERSION}-linux-x64.tar.gz \
    | tar -xz -C /opt

RUN python3 -m pip install --no-cache-dir --break-system-packages \
    lbuild==1.21.6 \
    GitPython \
    jinja2 \
    pyelftools \
    pygments

RUN arm-none-eabi-g++ --version \
    && openocd --version \
    && lbuild --version \
    && scons --version

WORKDIR /workspace
