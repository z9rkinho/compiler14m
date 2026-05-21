cmake_minimum_required(VERSION 3.20)
project(mini_cc C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

find_package(BISON REQUIRED)
find_package(FLEX REQUIRED)

set(GENERATED_DIR ${CMAKE_CURRENT_BINARY_DIR}/generated)
file(MAKE_DIRECTORY ${GENERATED_DIR})

BISON_TARGET(Parser src/parser.y ${GENERATED_DIR}/parser.tab.c DEFINES_FILE ${GENERATED_DIR}/parser.tab.h)
FLEX_TARGET(Lexer src/lexer.l ${GENERATED_DIR}/lexer.yy.c)
ADD_FLEX_BISON_DEPENDENCY(Lexer Parser)

add_executable(mini_cc
  src/main.c
  src/ast.c
  src/semantic.c
  src/ir.c
  src/codegen.c
  ${BISON_Parser_OUTPUTS}
  ${FLEX_Lexer_OUTPUTS}
)

target_include_directories(mini_cc PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}/include
  ${GENERATED_DIR}
)

target_compile_definitions(mini_cc PRIVATE $<$<C_COMPILER_ID:MSVC>:YY_NO_UNISTD_H=1>)
