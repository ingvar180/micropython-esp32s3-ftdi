#!/bin/bash

set -e

echo "Installing build dependencies..."

sudo apt-get update

sudo apt-get install -y \
    build-essential \
    cmake \
    ninja-build \
    ccache \
    git \
    wget \
    curl \
    flex \
    bison \
    gperf \
    pkg-config \
    python3 \
    python3-pip \
    python3-venv \
    python3-setuptools \
    python3-serial \
    libffi-dev \
    libssl-dev \
    dfu-util \
    libusb-1.0-0

echo "Installing Python packages..."

pip3 install --upgrade pip

pip3 install \
    pyserial \
    esptool \
    cryptography \
    pyelftools \
    requests

echo "Cloning ESP-IDF..."

if [ ! -d "$HOME/esp-idf" ]; then
    git clone \
        -b v5.5.2 \
        --recursive \
        https://github.com/espressif/esp-idf.git \
        $HOME/esp-idf
fi

cd $HOME/esp-idf

./install.sh esp32s3

echo "Configuring environment..."

grep -q esp-idf ~/.bashrc || cat << EOF >> ~/.bashrc

export IDF_PATH=$HOME/esp-idf
source \$IDF_PATH/export.sh
EOF

echo "Preparing MicroPython..."

cd /workspaces

if [ ! -d micropython ]; then
    git clone \
        https://github.com/micropython/micropython.git
fi

cd micropython

git submodule update --init --recursive

echo "Building mpy-cross..."

cd mpy-cross

make -j$(nproc)

echo "Setup complete."