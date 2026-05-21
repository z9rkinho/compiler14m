%{
#include "ast.h"
#include <stdio.h>
#include <stdlib.h>

Program* g_program = NULL;

int yylex(void);
void yyerror(const char* s) { fprintf(stderr, "parse error: %s\n", s); }
%}

%code requires {
#include <stddef.h>
#include "ast.h"
}

%union {
  int int_val;
  float float_val;
  char* str_val;
  Expr* expr;
  Stmt* stmt;
  TypeKind type;
  ExprList expr_list;
  StmtList stmt_list;
  Param param;
  struct { Param* items; size_t count; } params;
}

%token T_INT T_FLOAT T_TUPLE T_IF T_ELSE T_FOR T_RETURN
%token T_AND T_OR T_EQ T_NEQ T_LE T_GE
%token <int_val> INT_LITERAL
%token <float_val> FLOAT_LITERAL
%token <str_val> IDENT

%type <expr> expr
%type <stmt> stmt block decl assign if_stmt for_stmt func_decl return_stmt
%type <type> type
%type <expr_list> arg_list arg_list_opt
%type <stmt_list> stmt_list
%type <param> param
%type <params> param_list param_list_opt

%left T_OR
%left T_AND
%left T_EQ T_NEQ
%left '<' '>' T_LE T_GE
%left '+' '-'
%left '*' '/'
%right '!'

%%

program:
  stmt_list { g_program = ast_make_program($1); }
;

stmt_list:
  /* empty */ { $$ = (StmtList){0}; }
| stmt_list stmt { $$ = ast_stmt_list_push($1, $2); }
;

stmt:
  decl ';' { $$ = $1; }
| assign ';' { $$ = $1; }
| expr ';' { $$ = ast_make_expr_stmt($1); }
| if_stmt { $$ = $1; }
| for_stmt { $$ = $1; }
| block { $$ = $1; }
| func_decl { $$ = $1; }
| return_stmt ';' { $$ = $1; }
;

block:
  '{' stmt_list '}' { $$ = ast_make_block($2); }
;

decl:
  type IDENT { $$ = ast_make_decl($1, $2, NULL); }
| type IDENT '=' expr { $$ = ast_make_decl($1, $2, $4); }
;

assign:
  IDENT '=' expr { $$ = ast_make_assign($1, $3); }
;

if_stmt:
  T_IF '(' expr ')' stmt { $$ = ast_make_if($3, $5, NULL); }
| T_IF '(' expr ')' stmt T_ELSE stmt { $$ = ast_make_if($3, $5, $7); }
;

for_stmt:
  T_FOR '(' assign ';' expr ';' assign ')' stmt { $$ = ast_make_for($3, $5, $7, $9); }
;

return_stmt:
  T_RETURN expr { $$ = ast_make_return($2); }
;

func_decl:
  type IDENT '(' param_list_opt ')' block {
    $$ = ast_make_func($1, $2, $4.items, $4.count, $6);
  }
;

param_list_opt:
  /* empty */ { $$.items = NULL; $$.count = 0; }
| param_list { $$ = $1; }
;

param_list:
  param {
    $$.count = 1;
    $$.items = (Param*)malloc(sizeof(Param));
    $$.items[0] = $1;
  }
| param_list ',' param {
    $$.count = $1.count + 1;
    $$.items = (Param*)realloc($1.items, sizeof(Param) * $$.count);
    $$.items[$$.count - 1] = $3;
  }
;

param:
  type IDENT { $$.type = $1; $$.name = $2; }
;

arg_list_opt:
  /* empty */ { $$ = (ExprList){0}; }
| arg_list { $$ = $1; }
;

arg_list:
  expr { $$ = ast_expr_list_push((ExprList){0}, $1); }
| arg_list ',' expr { $$ = ast_expr_list_push($1, $3); }
;

type:
  T_INT { $$ = TYPE_INT; }
| T_FLOAT { $$ = TYPE_FLOAT; }
| T_TUPLE { $$ = TYPE_TUPLE; }
;

expr:
  INT_LITERAL { $$ = ast_make_int($1); }
| FLOAT_LITERAL { $$ = ast_make_float($1); }
| IDENT { $$ = ast_make_ident($1); }
| IDENT '(' arg_list_opt ')' { $$ = ast_make_call($1, $3); }
| T_TUPLE '(' expr ',' expr ')' { $$ = ast_make_tuple($3, $5); }
| '(' expr ')' { $$ = $2; }
| expr '+' expr { $$ = ast_make_binary("+", $1, $3); }
| expr '-' expr { $$ = ast_make_binary("-", $1, $3); }
| expr '*' expr { $$ = ast_make_binary("*", $1, $3); }
| expr '/' expr { $$ = ast_make_binary("/", $1, $3); }
| expr '<' expr { $$ = ast_make_binary("<", $1, $3); }
| expr '>' expr { $$ = ast_make_binary(">", $1, $3); }
| expr T_LE expr { $$ = ast_make_binary("<=", $1, $3); }
| expr T_GE expr { $$ = ast_make_binary(">=", $1, $3); }
| expr T_EQ expr { $$ = ast_make_binary("==", $1, $3); }
| expr T_NEQ expr { $$ = ast_make_binary("!=", $1, $3); }
| expr T_AND expr { $$ = ast_make_binary("&&", $1, $3); }
| expr T_OR expr { $$ = ast_make_binary("||", $1, $3); }
| '!' expr { $$ = ast_make_unary("!", $2); }
;

%%
