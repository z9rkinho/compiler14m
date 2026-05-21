%option noyywrap

%{
#include "ast.h"
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>
%}

%%
"int"           { return T_INT; }
"float"         { return T_FLOAT; }
"tuple"         { return T_TUPLE; }
"if"            { return T_IF; }
"else"          { return T_ELSE; }
"for"           { return T_FOR; }
"return"        { return T_RETURN; }

"&&"            { return T_AND; }
"||"            { return T_OR; }
"=="            { return T_EQ; }
"!="            { return T_NEQ; }
"<="            { return T_LE; }
">="            { return T_GE; }

[0-9]+\.[0-9]+  { yylval.float_val = (float)atof(yytext); return FLOAT_LITERAL; }
[0-9]+          { yylval.int_val = atoi(yytext); return INT_LITERAL; }
[a-zA-Z_][a-zA-Z0-9_]* {
  yylval.str_val = strdup(yytext);
  return IDENT;
}

[ \t\r\n]+      { }
"//".*          { }

.               { return yytext[0]; }
%%
