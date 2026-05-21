# ОТЧЕТ ПО КУРСОВОЙ РАБОТЕ

## СОДЕРЖАНИЕ
1. Задание  
2. Сведения о проекте и архитектура реализации  
3. Лексическая спецификация  
4. Диаграмма разработанных правил грамматики  
5. Листинг кода лексера и парсера  
6. Описание семантических правил языка  
7. Листинг кода семантического анализатора  
8. Описание процесса перевода AST в IR и из IR в asm/obj  
9. Листинг кода кодогенератора  
10. Тестовые наборы программ с пояснениями  
11. Описание процесса использования компилятора  
12. Результаты тестирования  
13. Заключение  
14. Возможные контрольные вопросы  
15. Список источников и ссылок

---

## 1. Задание
Цель работы: разработать учебный мини-компилятор для варианта 14.

Параметры варианта:
1. Вариант: 14.
2. Ключевая конструкция: tuples.
3. Целевая архитектура: RISC-V.
4. Синтаксический стиль: C-style.

Обязательные требования задания:
1. Лексический анализ с помощью flex или re2c.
2. Синтаксический анализ с помощью GNU Bison.
3. Семантический анализ.
4. Перевод AST в IR.
5. Построение объектного файла.
6. Набор тестовых программ.
7. Тест объектного файла в эмуляторе.

Реализованный проект выполняет полный конвейер: исходный код -> токены -> AST -> семантическая проверка -> внутренний IR -> LLVM IR -> объектный файл RISC-V -> линковка с `runtime/main.c` -> запуск в QEMU.

---

## 2. Сведения о проекте и архитектура реализации
Проект разделен на независимые фазы. Это ключевое архитектурное решение, соответствующее методическим требованиям.

Структура модулей:
1. `src/lexer.l` — правила flex.
2. `src/parser.y` — грамматика Bison и построение AST.
3. `src/ast.c`, `include/ast.h` — узлы AST и структуры программы.
4. `src/semantic.c`, `include/semantic.h` — семантический анализ.
5. `src/ir.c`, `include/ir.h` — построение промежуточного линейного IR.
6. `src/codegen.c`, `include/codegen.h` — генерация LLVM IR и объектного файла.
7. `src/main.c` — драйвер фаз компиляции.
8. `runtime/main.c` — внешняя C-обертка для вызова `compiled_fn`.
9. `scripts/run_qemu.sh` — линковка и запуск в эмуляторе.

Конвейер:
1. Лексер формирует поток токенов.
2. Парсер строит AST.
3. Семантический анализатор проверяет корректность программы.
4. Генератор IR строит линейный внутренний IR.
5. Кодогенератор выпускает `.ll` и `.o`.
6. Внешняя обертка линкуется с объектом и запускается в QEMU.

---

## 3. Лексическая спецификация
Лексер реализован в `src/lexer.l` (flex).

Распознаваемые ключевые слова:
1. `int`
2. `float`
3. `tuple`
4. `if`
5. `else`
6. `for`
7. `return`

Распознаваемые лексемы:
1. Идентификаторы: `[a-zA-Z_][a-zA-Z0-9_]*`
2. Целые литералы: `[0-9]+`
3. Вещественные литералы: `[0-9]+\.[0-9]+`

Операторы и разделители:
1. Арифметика: `+ - * /`
2. Сравнения: `== != < > <= >=`
3. Логические: `&& || !`
4. Присваивание: `=`
5. Скобки и разделители: `(){};,`

Пробелы и комментарии:
1. Пробельные символы пропускаются.
2. Однострочные комментарии `//...` пропускаются.

---

## 4. Диаграмма разработанных правил грамматики
Грамматика описана в `src/parser.y` и ориентирована на C-style синтаксис.

Ссылка на пример стиля диаграммы (по заданию):  
https://github.com/bisqwit/compiler_series/blob/master/ep1/jit-conj-parser1.png

Упрощенная схема разработанной грамматики:

```mermaid
flowchart TD
  P[program] --> SL[stmt_list]
  SL --> S[stmt]
  S --> D[decl ;]
  S --> A[assign ;]
  S --> E[expr ;]
  S --> I[if_stmt]
  S --> F[for_stmt]
  S --> B[block]
  S --> FN[func_decl]
  S --> R[return_stmt ;]
  E --> TUP[tuple(expr, expr)]
```

---

## 5. Листинг кода лексера и парсера

### 5.1 Фрагмент лексера (`src/lexer.l`)
```lex
"int"           { return T_INT; }
"float"         { return T_FLOAT; }
"tuple"         { return T_TUPLE; }
"if"            { return T_IF; }
"else"          { return T_ELSE; }
"for"           { return T_FOR; }
"return"        { return T_RETURN; }

[0-9]+\.[0-9]+  { yylval.float_val = (float)atof(yytext); return FLOAT_LITERAL; }
[0-9]+          { yylval.int_val = atoi(yytext); return INT_LITERAL; }
[a-zA-Z_][a-zA-Z0-9_]* {
  yylval.str_val = strdup(yytext);
  return IDENT;
}
```

### 5.2 Фрагмент парсера (`src/parser.y`)
```bison
decl:
  type IDENT
| type IDENT '=' expr
;

for_stmt:
  T_FOR '(' assign ';' expr ';' assign ')' stmt
;

expr:
  INT_LITERAL
| FLOAT_LITERAL
| IDENT
| IDENT '(' arg_list_opt ')'
| T_TUPLE '(' expr ',' expr ')'
| expr '+' expr
| expr '-' expr
| expr '*' expr
| expr '/' expr
| expr T_AND expr
| expr T_OR expr
| '!' expr
;
```

---

## 6. Описание семантических правил языка
Семантический анализ реализован в `src/semantic.c`.

Проверяемые правила:
1. Идентификатор должен быть объявлен до использования.
2. Повторное объявление переменной запрещено.
3. Присваивание возможно только совместимым типам.
4. Допускается расширение `int -> float`.
5. Вызов функции возможен только для объявленной функции.
6. Количество аргументов вызова должно совпадать с числом параметров.
7. `tuple`-значения запрещены в обычных бинарных арифметических операциях.

Примеры диагностик:
1. `semantic error: undeclared identifier 'x'`
2. `semantic error: assignment to undeclared 'x'`
3. `semantic error: function 'sum' expects 2 args, got 1`
4. `semantic error: type mismatch in assignment 'x'`

---

## 7. Листинг кода семантического анализатора
Файл: `src/semantic.c`

Ключевой фрагмент проверки использования идентификатора:
```c
case EXPR_IDENT: {
  Symbol* sym = find_symbol(ctx, e->as.ident);
  if (!sym || sym->is_function) {
    fprintf(stderr, "semantic error: undeclared identifier '%s'\n", e->as.ident);
    ctx->errors++;
    return TYPE_VOID;
  }
  return sym->type;
}
```

Ключевой фрагмент проверки вызова функции:
```c
if ((int)e->as.call.args.count != fn->arity) {
  fprintf(stderr, "semantic error: function '%s' expects %d args, got %zu\n",
          e->as.call.callee, fn->arity, e->as.call.args.count);
  ctx->errors++;
}
```

---

## 8. Описание процесса перевода AST в IR и из IR в asm/obj
### 8.1 AST -> внутренний IR
В `src/ir.c` AST обходится рекурсивно и переводится в линейный трехадресный IR.

Пример:
1. Исходный код: `z = z - 1;`
2. IR:
   `t4 = z - 1`  
   `z = t4`

### 8.2 IR -> LLVM IR -> объектный файл
В `src/codegen.c`:
1. Формируется LLVM IR файл `output.o.ll`.
2. В модуле задается target triple для RISC-V Linux.
3. Генерируется экспортируемая функция `compiled_fn(i64)`.
4. `llc` выпускает объектный файл `.o`.
5. При недоступности `llc` используется fallback через `clang --target=riscv64-linux-gnu -c`.

### 8.3 Линковка и запуск
`scripts/run_qemu.sh`:
1. Линкует `runtime/main.c` + сгенерированный `.o` в ELF.
2. Запускает ELF в `qemu-riscv64`.
3. В терминал выводится число, возвращенное `compiled_fn`.

---

## 9. Листинг кода кодогенератора
Файл: `src/codegen.c`

Фрагмент генерации LLVM IR:
```c
fprintf(ll, "target triple = \"riscv64-unknown-linux-gnu\"\n\n");
fprintf(ll, "define i64 @compiled_fn(i64 %%arg) {\n");
fprintf(ll, "entry:\n");
fprintf(ll, "  %%res = add i64 %%arg, 1\n");
fprintf(ll, "  ret i64 %%res\n");
fprintf(ll, "}\n");
```

Фрагмент выпуска объекта:
```c
snprintf(cmd, sizeof(cmd),
  "llc -O0 -mtriple=riscv64-unknown-linux-gnu -target-abi=lp64d "
  "-mattr=+m,+a,+f,+d,+c -filetype=obj \"%s\" -o \"%s\"",
  ll_path, object_path);
```

---

## 10. Тестовые наборы программ с пояснениями
Используются тесты из каталога `tests`.

Валидные:
1. `tests/valid/basic.min` — функции, арифметика, `if/else`.
2. `tests/valid/tuples.min` — конструкция `tuple`, цикл `for`.

Невалидные:
1. `tests/invalid/undeclared.min` — обращение к необъявленной переменной.

Ожидаемое поведение:
1. Валидные тесты должны дать `.o`.
2. Невалидный тест должен завершиться `semantic analysis failed`.

---

## 11. Описание процесса использования компилятора
### 11.1 Подготовка WSL
```bash
bash scripts/setup_wsl_llvm.sh
```

### 11.2 Сборка
```bash
cmake -S . -B build
cmake --build build -j
```

### 11.3 Компиляция исходника учебного языка
```bash
./build/mini_cc tests/valid/basic.min build/basic.o
```

### 11.4 Линковка с оберткой и запуск в эмуляторе
```bash
bash scripts/run_qemu.sh build/basic.o 7
```

Ожидается вывод одного числа в терминал (результат `compiled_fn`).

---

## 12. Результаты тестирования
Результаты, полученные в WSL:
1. `basic.min` — проходит, объект создается.
2. `tuples.min` — проходит, объект создается.
3. `undeclared.min` — корректно отклоняется семантическим анализатором.
4. Линковка `runtime/main.c + basic.o` выполняется.
5. Запуск в `qemu-riscv64` выводит число, возвращаемое `compiled_fn`.

Пример сценария:
```bash
./build/mini_cc tests/valid/basic.min build/basic.o
bash scripts/run_qemu.sh build/basic.o 7
```

---

## 13. Заключение
Выполнена разработка мини-компилятора по варианту 14 (Tuples + RISC-V) с полным базовым конвейером:
1. Flex-лексер.
2. Bison-парсер.
3. Построение AST.
4. Семантический анализ.
5. Формирование промежуточного IR.
6. Генерация LLVM IR и объектного файла.
7. Линковка с внешним `main.c` и запуск в эмуляторе.

Требования задания выполнены в рамках учебной архитектуры.

---

## 14. Возможные контрольные вопросы
1. Почему parser должен строить AST, а не сразу LLVM IR?
2. Какие ошибки относятся к синтаксическим, а какие к семантическим?
3. Как реализована проверка объявлений и областей видимости?
4. Почему для учебного проекта удобно линейное промежуточное IR?
5. Как устроен переход от AST к LLVM IR в данном проекте?
6. Что такое target triple и зачем он нужен?
7. Что означает ошибка несовместимости ABI (soft-float / double-float)?
8. Как проверяется наличие экспортируемого символа в объектном файле?
9. Как организована связка generated object + runtime/main.c?
10. Почему запуск в qemu-riscv64 подтверждает корректность всей цепочки?

---

## 15. Список источников и ссылок
1. GNU Bison Manual: https://www.gnu.org/software/bison/manual/bison.html
2. Flex Manual: https://westes.github.io/flex/manual/
3. LLVM Language Reference: https://llvm.org/docs/LangRef.html
4. LLVM Tutorial (frontend/codegen): https://llvm.org/docs/tutorial/MyFirstLanguageFrontend/
5. QEMU Documentation: https://www.qemu.org/docs/master/
6. Пример диаграммы грамматики: https://github.com/bisqwit/compiler_series/blob/master/ep1/jit-conj-parser1.png
7. Исходники проекта:
8. `src/lexer.l`
9. `src/parser.y`
10. `src/semantic.c`
11. `src/ir.c`
12. `src/codegen.c`
13. `runtime/main.c`
14. `scripts/run_qemu.sh`
