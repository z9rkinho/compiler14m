#include "ast.h"

#include <stdlib.h>
#include <string.h>

static char* ast_strdup(const char* s) {
  size_t n = strlen(s) + 1;
  char* out = (char*)malloc(n);
  memcpy(out, s, n);
  return out;
}

static Expr* alloc_expr(ExprKind kind) {
  Expr* e = (Expr*)calloc(1, sizeof(Expr));
  e->kind = kind;
  e->inferred_type = TYPE_VOID;
  return e;
}

static Stmt* alloc_stmt(StmtKind kind) {
  Stmt* s = (Stmt*)calloc(1, sizeof(Stmt));
  s->kind = kind;
  return s;
}

Expr* ast_make_int(int value) {
  Expr* e = alloc_expr(EXPR_INT);
  e->as.int_value = value;
  e->inferred_type = TYPE_INT;
  return e;
}

Expr* ast_make_float(float value) {
  Expr* e = alloc_expr(EXPR_FLOAT);
  e->as.float_value = value;
  e->inferred_type = TYPE_FLOAT;
  return e;
}

Expr* ast_make_ident(char* name) {
  Expr* e = alloc_expr(EXPR_IDENT);
  e->as.ident = ast_strdup(name);
  return e;
}

Expr* ast_make_binary(const char* op, Expr* left, Expr* right) {
  Expr* e = alloc_expr(EXPR_BINARY);
  strncpy(e->as.binary.op, op, sizeof(e->as.binary.op) - 1);
  e->as.binary.left = left;
  e->as.binary.right = right;
  return e;
}

Expr* ast_make_unary(const char* op, Expr* operand) {
  Expr* e = alloc_expr(EXPR_UNARY);
  strncpy(e->as.unary.op, op, sizeof(e->as.unary.op) - 1);
  e->as.unary.operand = operand;
  return e;
}

Expr* ast_make_call(char* callee, ExprList args) {
  Expr* e = alloc_expr(EXPR_CALL);
  e->as.call.callee = ast_strdup(callee);
  e->as.call.args = args;
  return e;
}

Expr* ast_make_tuple(Expr* first, Expr* second) {
  Expr* e = alloc_expr(EXPR_TUPLE);
  e->as.tuple.first = first;
  e->as.tuple.second = second;
  e->inferred_type = TYPE_TUPLE;
  return e;
}

Stmt* ast_make_block(StmtList block) {
  Stmt* s = alloc_stmt(STMT_BLOCK);
  s->as.block = block;
  return s;
}

Stmt* ast_make_decl(TypeKind type, char* name, Expr* init) {
  Stmt* s = alloc_stmt(STMT_DECL);
  s->as.decl.type = type;
  s->as.decl.name = ast_strdup(name);
  s->as.decl.init = init;
  return s;
}

Stmt* ast_make_assign(char* name, Expr* value) {
  Stmt* s = alloc_stmt(STMT_ASSIGN);
  s->as.assign.name = ast_strdup(name);
  s->as.assign.value = value;
  return s;
}

Stmt* ast_make_if(Expr* cond, Stmt* then_branch, Stmt* else_branch) {
  Stmt* s = alloc_stmt(STMT_IF);
  s->as.if_stmt.condition = cond;
  s->as.if_stmt.then_branch = then_branch;
  s->as.if_stmt.else_branch = else_branch;
  return s;
}

Stmt* ast_make_for(Stmt* init, Expr* cond, Stmt* step, Stmt* body) {
  Stmt* s = alloc_stmt(STMT_FOR);
  s->as.for_stmt.init = init;
  s->as.for_stmt.condition = cond;
  s->as.for_stmt.step = step;
  s->as.for_stmt.body = body;
  return s;
}

Stmt* ast_make_expr_stmt(Expr* expr) {
  Stmt* s = alloc_stmt(STMT_EXPR);
  s->as.expr_stmt.expr = expr;
  return s;
}

Stmt* ast_make_return(Expr* expr) {
  Stmt* s = alloc_stmt(STMT_RETURN);
  s->as.return_stmt.expr = expr;
  return s;
}

Stmt* ast_make_func(TypeKind return_type, char* name, Param* params, size_t param_count, Stmt* body) {
  Stmt* s = alloc_stmt(STMT_FUNC);
  s->as.func.return_type = return_type;
  s->as.func.name = ast_strdup(name);
  s->as.func.params = params;
  s->as.func.param_count = param_count;
  s->as.func.body = body;
  return s;
}

ExprList ast_expr_list_push(ExprList list, Expr* expr) {
  list.items = (Expr**)realloc(list.items, sizeof(Expr*) * (list.count + 1));
  list.items[list.count++] = expr;
  return list;
}

StmtList ast_stmt_list_push(StmtList list, Stmt* stmt) {
  list.items = (Stmt**)realloc(list.items, sizeof(Stmt*) * (list.count + 1));
  list.items[list.count++] = stmt;
  return list;
}

Program* ast_make_program(StmtList statements) {
  Program* p = (Program*)calloc(1, sizeof(Program));
  p->statements = statements;
  return p;
}

void ast_free_program(Program* program) {
  (void)program;
}
