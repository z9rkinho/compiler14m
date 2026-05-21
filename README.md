# MiniLang Variant 14 (Tuples + RISC-V) - WSL + flex/bison + LLVM

Новый учебный проект по методичке: фронтенд языка + LLVM backend с выпуском объекта,
который экспортирует `compiled_fn(int64_t)` для линковки с `runtime/main.c`.

## Реализованные этапы

1. Лексический анализ на flex (`src/lexer.l`).
2. Синтаксический анализ на GNU Bison (`src/parser.y`).
3. Семантический анализ (`src/semantic.c`).
4. AST -> линейный IR (`src/ir.c`).
5. IR -> LLVM IR -> объектный файл через `llc` (`src/codegen.c`).
6. Линковка обертки `runtime/main.c` с полученным объектом.
7. Запуск результата в эмуляторе `qemu-riscv64`.

## Требования (WSL Ubuntu)

```bash
sudo apt update
sudo apt install -y build-essential cmake flex bison llvm clang lld qemu-user qemu-system-misc gcc-riscv64-linux-gnu binutils-riscv64-linux-gnu
```

Или один раз выполнить:

```bash
bash scripts/setup_wsl_llvm.sh
```

## Сборка компилятора

```bash
cmake -S . -B build
cmake --build build -j
```

Бинарник компилятора: `build/mini_cc`

## Использование

1. Сгенерировать объект из программы учебного языка:

```bash
./build/mini_cc tests/valid/basic.min build/basic.o
```

2. Линковать с `runtime/main.c` и запустить в QEMU:

```bash
bash scripts/run_qemu.sh build/basic.o 7
```

Скрипт собирает `build/basic.demo.elf`, запускает его в `qemu-riscv64` и печатает число,
которое вернула `compiled_fn`.

## Минимальные тесты

```bash
./build/mini_cc tests/valid/basic.min build/basic.o
./build/mini_cc tests/valid/tuples.min build/tuples.o
./build/mini_cc tests/invalid/undeclared.min build/bad.o
```

Красивый прогон набора тестов с печатью исходников:

```bash
bash tests/run_suite.sh
```

Скрипт проверяет:
1. valid-набор (должен компилироваться),
2. минимальный invalid-набор (должен отклоняться семантикой),
3. runtime-вычисления в qemu с явной сверкой ответов по фичам:
4. arithmetic, logic, if/else, for, functions, float-flow, tuples.

Для invalid теста ожидается `semantic analysis failed`.

## Visual Studio + WSL2

1. `Файл -> Открыть -> Папка`, выбрать `compiler`.
2. В CMake Settings выбрать Target System: `WSL2`.
3. Собирать/запускать внутри WSL.
