#include "ir.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
  IRProgram ir;
  int temp_id;
  int label_id;
} IRBuilder;

static void emit(IRBuilder* b, const char* line) {
  b->ir.lines = (char**)realloc(b->ir.lines, sizeof(char*) * (b->ir.count + 1));
  b->ir.lines[b->ir.count++] = strdup(line);
}

static void emitf(IRBuilder* b, const char* fmt, const char* a, const char* c) {
  char buf[256];
  snprintf(buf, sizeof(buf), fmt, a, c);
  emit(b, buf);
}

static char* next_temp(IRBuilder* b) {
  char buf[32];
  snprintf(buf, sizeof(buf), "t%d", b->temp_id++);
  return strdup(buf);
}

static char* gen_expr(IRBuilder* b, const Expr* e);

static char* gen_expr(IRBuilder* b, const Expr* e) {
  char buf[128];
  switch (e->kind) {
    case EXPR_INT:
      snprintf(buf, sizeof(buf), "%d", e->as.int_value);
      return strdup(buf);
    case EXPR_FLOAT:
      snprintf(buf, sizeof(buf), "%f", e->as.float_value);
      return strdup(buf);
    case EXPR_IDENT:
      return strdup(e->as.ident);
    case EXPR_TUPLE: {
      char* a = gen_expr(b, e->as.tuple.first);
      char* d = gen_expr(b, e->as.tuple.second);
      char* t = next_temp(b);
      snprintf(buf, sizeof(buf), "%s = tuple %s, %s", t, a, d);
      emit(b, buf);
      free(a);
      free(d);
      return t;
    }
    case EXPR_UNARY: {
      char* v = gen_expr(b, e->as.unary.operand);
      char* t = next_temp(b);
      snprintf(buf, sizeof(buf), "%s = %s%s", t, e->as.unary.op, v);
      emit(b, buf);
      free(v);
      return t;
    }
    case EXPR_BINARY: {
      char* l = gen_expr(b, e->as.binary.left);
      char* r = gen_expr(b, e->as.binary.right);
      char* t = next_temp(b);
      snprintf(buf, sizeof(buf), "%s = %s %s %s", t, l, e->as.binary.op, r);
      emit(b, buf);
      free(l);
      free(r);
      return t;
    }
    case EXPR_CALL: {
      char* t = next_temp(b);
      snprintf(buf, sizeof(buf), "%s = call %s", t, e->as.call.callee);
      emit(b, buf);
      return t;
    }
  }
  return strdup("0");
}

static void gen_stmt(IRBuilder* b, const Stmt* s) {
  char buf[256];
  switch (s->kind) {
    case STMT_BLOCK:
      for (size_t i = 0; i < s->as.block.count; ++i) gen_stmt(b, s->as.block.items[i]);
      break;
    case STMT_DECL:
      if (s->as.decl.init) {
        char* rhs = gen_expr(b, s->as.decl.init);
        snprintf(buf, sizeof(buf), "%s = %s", s->as.decl.name, rhs);
        emit(b, buf);
        free(rhs);
      }
      break;
    case STMT_ASSIGN: {
      char* rhs = gen_expr(b, s->as.assign.value);
      snprintf(buf, sizeof(buf), "%s = %s", s->as.assign.name, rhs);
      emit(b, buf);
      free(rhs);
      break;
    }
    case STMT_EXPR: {
      char* tmp = gen_expr(b, s->as.expr_stmt.expr);
      free(tmp);
      break;
    }
    case STMT_RETURN: {
      char* v = s->as.return_stmt.expr ? gen_expr(b, s->as.return_stmt.expr) : strdup("0");
      snprintf(buf, sizeof(buf), "ret %s", v);
      emit(b, buf);
      free(v);
      break;
    }
    case STMT_IF: {
      int lid = b->label_id++;
      char* cond = gen_expr(b, s->as.if_stmt.condition);
      snprintf(buf, sizeof(buf), "ifz %s goto L_else_%d", cond, lid);
      emit(b, buf);
      gen_stmt(b, s->as.if_stmt.then_branch);
      snprintf(buf, sizeof(buf), "goto L_end_%d", lid);
      emit(b, buf);
      snprintf(buf, sizeof(buf), "label L_else_%d", lid);
      emit(b, buf);
      if (s->as.if_stmt.else_branch) gen_stmt(b, s->as.if_stmt.else_branch);
      snprintf(buf, sizeof(buf), "label L_end_%d", lid);
      emit(b, buf);
      free(cond);
      break;
    }
    case STMT_FOR: {
      int lid = b->label_id++;
      gen_stmt(b, s->as.for_stmt.init);
      snprintf(buf, sizeof(buf), "label L_for_%d", lid);
      emit(b, buf);
      char* cond = gen_expr(b, s->as.for_stmt.condition);
      snprintf(buf, sizeof(buf), "ifz %s goto L_endfor_%d", cond, lid);
      emit(b, buf);
      gen_stmt(b, s->as.for_stmt.body);
      gen_stmt(b, s->as.for_stmt.step);
      snprintf(buf, sizeof(buf), "goto L_for_%d", lid);
      emit(b, buf);
      snprintf(buf, sizeof(buf), "label L_endfor_%d", lid);
      emit(b, buf);
      free(cond);
      break;
    }
    case STMT_FUNC:
      snprintf(buf, sizeof(buf), "func %s", s->as.func.name);
      emit(b, buf);
      gen_stmt(b, s->as.func.body);
      emitf(b, "endfunc %s", s->as.func.name, "");
      break;
  }
}

IRProgram ir_generate(const Program* program) {
  IRBuilder b = {0};
  for (size_t i = 0; i < program->statements.count; ++i) {
    gen_stmt(&b, program->statements.items[i]);
  }
  return b.ir;
}

void ir_free(IRProgram* ir) {
  for (size_t i = 0; i < ir->count; ++i) free(ir->lines[i]);
  free(ir->lines);
  ir->lines = NULL;
  ir->count = 0;
}
