#!/bin/bash
set -e

echo "=== System dependencies ==="

sudo apt-get update

sudo apt-get install -y \
    git \
    wget \
    curl \
    flex \
    bison \
    gperf \
    build-essential \
    cmake \
    ninja-build \
    ccache \
    pkg-config \
    python3 \
    python3-pip \
    python3-setuptools \
    python3-serial \
    libffi-dev \
    libssl-dev \
    dfu-util \
    libusb-1.0-0

echo "=== Cloning ESP-IDF ==="

if [ ! -d "$HOME/esp-idf" ]; then
    git clone -b v5.5.2 --recursive https://github.com/espressif/esp-idf.git $HOME/esp-idf
fi

cd $HOME/esp-idf

echo "=== Installing ESP-IDF tools (NO external venv) ==="

./install.sh esp32s3

echo "=== ESP-IDF environment setup ==="

echo 'source $HOME/esp-idf/export.sh' >> ~/.bashrc

echo "=== MicroPython setup ==="

cd /workspaces

if [ ! -d micropython ]; then
    git clone https://github.com/micropython/micropython.git
fi

cd micropython

git submodule update --init --recursive

echo "=== Building mpy-cross ==="

cd mpy-cross
make -j$(nproc)

echo "=== Setup complete ==="