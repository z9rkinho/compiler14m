#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <generated_object.o> [input_value]"
  exit 1
fi

OBJ="$1"
INPUT_VALUE="${2:-7}"
OUT_ELF="${OBJ%.o}.demo.elf"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MAIN_C="$PROJECT_ROOT/runtime/main.c"

if [ ! -f "$MAIN_C" ]; then
  echo "runtime/main.c not found: $MAIN_C"
  exit 1
fi

if command -v riscv64-linux-gnu-gcc >/dev/null 2>&1; then
  riscv64-linux-gnu-gcc -static -O0 "$MAIN_C" "$OBJ" -o "$OUT_ELF"
elif command -v clang >/dev/null 2>&1; then
  clang --target=riscv64-linux-gnu -static -O0 "$MAIN_C" "$OBJ" -o "$OUT_ELF"
else
  echo "RISC-V C linker/compiler not found (need riscv64-linux-gnu-gcc or clang --target)."
  exit 1
fi

if command -v qemu-riscv64 >/dev/null 2>&1; then
  echo "Running demo under qemu-riscv64 with input=${INPUT_VALUE}"
  qemu-riscv64 "$OUT_ELF" "$INPUT_VALUE"
elif command -v qemu-system-riscv64 >/dev/null 2>&1; then
  echo "qemu-riscv64 is missing; qemu-system-riscv64 cannot run this Linux ELF demo directly."
  echo "Install qemu-user package in WSL: sudo apt install qemu-user"
  exit 1
else
  echo "QEMU for RISC-V was not found. Install qemu-user in WSL."
  exit 1
fi
