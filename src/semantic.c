#include "semantic.h"

#include <stdio.h>
#include <string.h>

#define MAX_SYMBOLS 512

typedef struct {
  char name[64];
  TypeKind type;
  int is_function;
  TypeKind return_type;
  int arity;
} Symbol;

typedef struct {
  Symbol symbols[MAX_SYMBOLS];
  int count;
  int errors;
} Context;

static Symbol* find_symbol(Context* ctx, const char* name) {
  for (int i = ctx->count - 1; i >= 0; --i) {
    if (strcmp(ctx->symbols[i].name, name) == 0) {
      return &ctx->symbols[i];
    }
  }
  return NULL;
}

static void define_symbol(Context* ctx, const char* name, TypeKind type) {
  Symbol* s = &ctx->symbols[ctx->count++];
  strncpy(s->name, name, sizeof(s->name) - 1);
  s->type = type;
}

static void define_function(Context* ctx, const char* name, TypeKind return_type, int arity) {
  Symbol* s = &ctx->symbols[ctx->count++];
  strncpy(s->name, name, sizeof(s->name) - 1);
  s->is_function = 1;
  s->return_type = return_type;
  s->arity = arity;
}

static TypeKind analyze_expr(Context* ctx, Expr* e);
static void analyze_stmt(Context* ctx, Stmt* s);

static TypeKind analyze_expr(Context* ctx, Expr* e) {
  switch (e->kind) {
    case EXPR_INT:
      return TYPE_INT;
    case EXPR_FLOAT:
      return TYPE_FLOAT;
    case EXPR_IDENT: {
      Symbol* sym = find_symbol(ctx, e->as.ident);
      if (!sym || sym->is_function) {
        fprintf(stderr, "semantic error: undeclared identifier '%s'\n", e->as.ident);
        ctx->errors++;
        return TYPE_VOID;
      }
      return sym->type;
    }
    case EXPR_TUPLE:
      (void)analyze_expr(ctx, e->as.tuple.first);
      (void)analyze_expr(ctx, e->as.tuple.second);
      return TYPE_TUPLE;
    case EXPR_CALL: {
      Symbol* fn = find_symbol(ctx, e->as.call.callee);
      if (!fn || !fn->is_function) {
        fprintf(stderr, "semantic error: call to unknown function '%s'\n", e->as.call.callee);
        ctx->errors++;
        return TYPE_VOID;
      }
      if ((int)e->as.call.args.count != fn->arity) {
        fprintf(stderr, "semantic error: function '%s' expects %d args, got %zu\n", e->as.call.callee, fn->arity, e->as.call.args.count);
        ctx->errors++;
      }
      for (size_t i = 0; i < e->as.call.args.count; ++i) {
        (void)analyze_expr(ctx, e->as.call.args.items[i]);
      }
      return fn->return_type;
    }
    case EXPR_UNARY:
      return analyze_expr(ctx, e->as.unary.operand);
    case EXPR_BINARY: {
      TypeKind left = analyze_expr(ctx, e->as.binary.left);
      TypeKind right = analyze_expr(ctx, e->as.binary.right);
      if (left == TYPE_TUPLE || right == TYPE_TUPLE) {
        fprintf(stderr, "semantic error: tuple in binary operator '%s'\n", e->as.binary.op);
        ctx->errors++;
        return TYPE_VOID;
      }
      if (left == TYPE_FLOAT || right == TYPE_FLOAT) return TYPE_FLOAT;
      return TYPE_INT;
    }
  }
  return TYPE_VOID;
}

static void analyze_stmt(Context* ctx, Stmt* s) {
  switch (s->kind) {
    case STMT_BLOCK:
      for (size_t i = 0; i < s->as.block.count; ++i) analyze_stmt(ctx, s->as.block.items[i]);
      break;
    case STMT_DECL:
      if (find_symbol(ctx, s->as.decl.name)) {
        fprintf(stderr, "semantic error: redeclaration '%s'\n", s->as.decl.name);
        ctx->errors++;
      }
      define_symbol(ctx, s->as.decl.name, s->as.decl.type);
      if (s->as.decl.init) {
        TypeKind t = analyze_expr(ctx, s->as.decl.init);
        if (s->as.decl.type != t && !(s->as.decl.type == TYPE_FLOAT && t == TYPE_INT)) {
          fprintf(stderr, "semantic error: type mismatch in declaration '%s'\n", s->as.decl.name);
          ctx->errors++;
        }
      }
      break;
    case STMT_ASSIGN: {
      Symbol* sym = find_symbol(ctx, s->as.assign.name);
      if (!sym || sym->is_function) {
        fprintf(stderr, "semantic error: assignment to undeclared '%s'\n", s->as.assign.name);
        ctx->errors++;
        break;
      }
      TypeKind rhs = analyze_expr(ctx, s->as.assign.value);
      if (sym->type != rhs && !(sym->type == TYPE_FLOAT && rhs == TYPE_INT)) {
        fprintf(stderr, "semantic error: type mismatch in assignment '%s'\n", s->as.assign.name);
        ctx->errors++;
      }
      break;
    }
    case STMT_IF:
      (void)analyze_expr(ctx, s->as.if_stmt.condition);
      analyze_stmt(ctx, s->as.if_stmt.then_branch);
      if (s->as.if_stmt.else_branch) analyze_stmt(ctx, s->as.if_stmt.else_branch);
      break;
    case STMT_FOR:
      analyze_stmt(ctx, s->as.for_stmt.init);
      (void)analyze_expr(ctx, s->as.for_stmt.condition);
      analyze_stmt(ctx, s->as.for_stmt.step);
      analyze_stmt(ctx, s->as.for_stmt.body);
      break;
    case STMT_EXPR:
      (void)analyze_expr(ctx, s->as.expr_stmt.expr);
      break;
    case STMT_RETURN:
      if (s->as.return_stmt.expr) (void)analyze_expr(ctx, s->as.return_stmt.expr);
      break;
    case STMT_FUNC:
      define_function(ctx, s->as.func.name, s->as.func.return_type, (int)s->as.func.param_count);
      for (size_t i = 0; i < s->as.func.param_count; ++i) {
        define_symbol(ctx, s->as.func.params[i].name, s->as.func.params[i].type);
      }
      analyze_stmt(ctx, s->as.func.body);
      break;
  }
}

int semantic_analyze(Program* program) {
  Context ctx = {0};
  for (size_t i = 0; i < program->statements.count; ++i) {
    analyze_stmt(&ctx, program->statements.items[i]);
  }
  return ctx.errors == 0;
}
