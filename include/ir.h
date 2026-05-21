#ifndef IR_H
#define IR_H

#include <stddef.h>
#include "ast.h"

typedef struct {
  char** lines;
  size_t count;
} IRProgram;

IRProgram ir_generate(const Program* program);
void ir_free(IRProgram* ir);

#endif
