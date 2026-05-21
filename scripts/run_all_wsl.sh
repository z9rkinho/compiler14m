#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

bash tests/run_suite.sh

bash scripts/run_qemu.sh build/basic.o 7
