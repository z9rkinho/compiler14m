#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

VALID_TESTS=(
  "tests/valid/arithmetic.min"
  "tests/valid/logic_if.min"
  "tests/valid/for_sum.min"
  "tests/valid/call_chain.min"
  "tests/valid/float_flow.min"
  "tests/valid/tuples.min"
)

INVALID_TESTS=(
  "tests/invalid/undeclared.min"
)

RUNTIME_CASES=(
  "arithmetic:0:9:2+3*4-5"
  "logic_if:0:1:(5<8 && 8>3) => then"
  "for_sum:0:10"
  "call_chain:0:12:add2(10)=12"
  "float_flow:0:6:(1.5<2.5) => 4+2"
  "tuples:0:3:sum(0..2) with tuple declaration"
)

print_header() {
  echo -e "${CYAN}Mini C-Syntax Compiler Test Suite (Variant 14: Tuples + RISC-V)${RESET}"
  echo "------------------------------------------------------------------"
}

print_source() {
  local file="$1"
  echo -e "${YELLOW}Source: ${file}${RESET}"
  sed 's/^/  | /' "$file"
}

build_compiler() {
  echo -e "${CYAN}[build] configuring and building mini_cc${RESET}"
  cmake -S . -B build >/dev/null
  cmake --build build -j >/dev/null
}

run_valid() {
  local test_file="$1"
  local name
  name="$(basename "$test_file" .min)"
  local obj="build/${name}.o"

  print_source "$test_file"
  if ./build/mini_cc "$test_file" "$obj" >/tmp/mini_valid_${name}.log 2>&1; then
    echo -e "${GREEN}  OK${RESET} valid test '${name}' -> ${obj}"
    return 0
  fi

  echo -e "${RED}  FAIL${RESET} valid test '${name}'"
  sed 's/^/    /' /tmp/mini_valid_${name}.log
  return 1
}

run_invalid() {
  local test_file="$1"
  local name
  name="$(basename "$test_file" .min)"
  local obj="build/${name}.o"

  print_source "$test_file"
  if ./build/mini_cc "$test_file" "$obj" >/tmp/mini_invalid_${name}.log 2>&1; then
    echo -e "${RED}  FAIL${RESET} invalid test '${name}' unexpectedly succeeded"
    return 1
  fi

  echo -e "${GREEN}  OK${RESET} invalid test '${name}' rejected as expected"
  sed 's/^/    /' /tmp/mini_invalid_${name}.log
  return 0
}

main() {
  print_header
  build_compiler

  local valid_ok=0
  local valid_total=0
  local invalid_ok=0
  local invalid_total=0

  echo -e "\n${CYAN}[valid inputs: must compile]${RESET}"
  for t in "${VALID_TESTS[@]}"; do
    valid_total=$((valid_total + 1))
    if run_valid "$t"; then
      valid_ok=$((valid_ok + 1))
    fi
    echo
  done

  echo -e "${CYAN}[invalid inputs: must be rejected]${RESET}"
  for t in "${INVALID_TESTS[@]}"; do
    invalid_total=$((invalid_total + 1))
    if run_invalid "$t"; then
      invalid_ok=$((invalid_ok + 1))
    fi
    echo
  done

  echo "summary: valid ${valid_ok}/${valid_total}, invalid ${invalid_ok}/${invalid_total}"

  echo -e "\n${CYAN}[runtime checks: qemu answers]${RESET}"
  local runtime_ok=0
  local runtime_total=0
  for c in "${RUNTIME_CASES[@]}"; do
    runtime_total=$((runtime_total + 1))
    local test_name="${c%%:*}"
    local rest="${c#*:}"
    local input="${rest%%:*}"
    rest="${rest#*:}"
    local expected="${rest%%:*}"
    local explain="${rest#*:}"
    if [[ "$explain" == "$rest" ]]; then
      explain=""
    fi
    echo -e "${YELLOW}Runtime source: tests/valid/${test_name}.min${RESET}"
    sed 's/^/  | /' "tests/valid/${test_name}.min"
    if [[ -n "$explain" ]]; then
      echo "  expected math: ${explain}"
    fi
    echo "  expected result: ${expected}"
    local out
    out="$(bash scripts/run_qemu.sh "build/${test_name}.o" "$input" | tail -n 1)"
    if [[ "$out" == "$expected" ]]; then
      runtime_ok=$((runtime_ok + 1))
      echo -e "${GREEN}  OK${RESET} test=${test_name}, input=${input} -> output=${out}"
    else
      echo -e "${RED}  FAIL${RESET} test=${test_name}, input=${input} -> output=${out}, expected=${expected}"
    fi
  done

  echo "summary: runtime ${runtime_ok}/${runtime_total}"

  if [[ "$valid_ok" -eq "$valid_total" && "$invalid_ok" -eq "$invalid_total" && "$runtime_ok" -eq "$runtime_total" ]]; then
    echo -e "result: ${GREEN}PASSED${RESET}"
    exit 0
  fi

  echo -e "result: ${RED}FAILED${RESET}"
  exit 1
}

main "$@"
