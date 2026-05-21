#include "ast.h"
#include "codegen.h"
#include "ir.h"
#include "semantic.h"

#include <stdio.h>
#include <stdlib.h>

extern int yyparse(void);
extern FILE* yyin;
extern Program* g_program;

static void print_ir(const IRProgram* ir) {
  for (size_t i = 0; i < ir->count; ++i) {
    printf("%s\n", ir->lines[i]);
  }
}

int main(int argc, char** argv) {
  if (argc < 3) {
    fprintf(stderr, "usage: %s <input.min> <output.o>\n", argv[0]);
    return 1;
  }

  yyin = fopen(argv[1], "r");
  if (!yyin) {
    perror("fopen");
    return 1;
  }

  if (yyparse() != 0 || !g_program) {
    fprintf(stderr, "parse failed\n");
    fclose(yyin);
    return 1;
  }
  fclose(yyin);

  if (!semantic_analyze(g_program)) {
    fprintf(stderr, "semantic analysis failed\n");
    return 1;
  }

  IRProgram ir = ir_generate(g_program);
  print_ir(&ir);

  if (!codegen_write_object(&ir, argv[2])) {
    ir_free(&ir);
    return 1;
  }

  ir_free(&ir);
  ast_free_program(g_program);
  return 0;
}
