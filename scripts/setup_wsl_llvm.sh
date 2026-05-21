#!/usr/bin/env bash
set -euo pipefail

sudo apt update
sudo apt install -y \
  build-essential \
  cmake \
  flex \
  bison \
  llvm \
  clang \
  lld \
  qemu-user \
  qemu-system-misc \
  gcc-riscv64-linux-gnu \
  binutils-riscv64-linux-gnu

echo "WSL LLVM toolchain setup completed."
