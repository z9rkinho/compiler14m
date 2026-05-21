#ifndef AST_H
#define AST_H

#include <stddef.h>

typedef enum {
  TYPE_INT,
  TYPE_FLOAT,
  TYPE_TUPLE,
  TYPE_VOID
} TypeKind;

typedef enum {
  EXPR_INT,
  EXPR_FLOAT,
  EXPR_IDENT,
  EXPR_BINARY,
  EXPR_UNARY,
  EXPR_CALL,
  EXPR_TUPLE
} ExprKind;

typedef enum {
  STMT_BLOCK,
  STMT_DECL,
  STMT_ASSIGN,
  STMT_IF,
  STMT_FOR,
  STMT_EXPR,
  STMT_RETURN,
  STMT_FUNC
} StmtKind;

typedef struct Expr Expr;
typedef struct Stmt Stmt;

typedef struct {
  char* name;
  TypeKind type;
} Param;

typedef struct {
  Expr** items;
  size_t count;
} ExprList;

typedef struct {
  Stmt** items;
  size_t count;
} StmtList;

struct Expr {
  ExprKind kind;
  TypeKind inferred_type;
  union {
    int int_value;
    float float_value;
    char* ident;
    struct { char op[3]; Expr* left; Expr* right; } binary;
    struct { char op[3]; Expr* operand; } unary;
    struct { char* callee; ExprList args; } call;
    struct { Expr* first; Expr* second; } tuple;
  } as;
};

struct Stmt {
  StmtKind kind;
  union {
    StmtList block;
    struct { TypeKind type; char* name; Expr* init; } decl;
    struct { char* name; Expr* value; } assign;
    struct { Expr* condition; Stmt* then_branch; Stmt* else_branch; } if_stmt;
    struct { Stmt* init; Expr* condition; Stmt* step; Stmt* body; } for_stmt;
    struct { Expr* expr; } expr_stmt;
    struct { Expr* expr; } return_stmt;
    struct {
      TypeKind return_type;
      char* name;
      Param* params;
      size_t param_count;
      Stmt* body;
    } func;
  } as;
};

typedef struct {
  StmtList statements;
} Program;

Expr* ast_make_int(int value);
Expr* ast_make_float(float value);
Expr* ast_make_ident(char* name);
Expr* ast_make_binary(const char* op, Expr* left, Expr* right);
Expr* ast_make_unary(const char* op, Expr* operand);
Expr* ast_make_call(char* callee, ExprList args);
Expr* ast_make_tuple(Expr* first, Expr* second);

Stmt* ast_make_block(StmtList block);
Stmt* ast_make_decl(TypeKind type, char* name, Expr* init);
Stmt* ast_make_assign(char* name, Expr* value);
Stmt* ast_make_if(Expr* cond, Stmt* then_branch, Stmt* else_branch);
Stmt* ast_make_for(Stmt* init, Expr* cond, Stmt* step, Stmt* body);
Stmt* ast_make_expr_stmt(Expr* expr);
Stmt* ast_make_return(Expr* expr);
Stmt* ast_make_func(TypeKind return_type, char* name, Param* params, size_t param_count, Stmt* body);

ExprList ast_expr_list_push(ExprList list, Expr* expr);
StmtList ast_stmt_list_push(StmtList list, Stmt* stmt);

Program* ast_make_program(StmtList statements);
void ast_free_program(Program* program);

#endif
