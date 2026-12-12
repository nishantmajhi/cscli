/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Scanner for the type checker (pair: yacc/cd_type_checker.y)
 * Build: bison -y -d cd_type_checker.y && flex cd_type_checker.l &&
 *        gcc y.tab.c lex.yy.c -o typecheck
 * Run:   ./typecheck < program.txt
 */
%option noyywrap nounput noinput yylineno
%{
#include <string.h>
#include "y.tab.h"
%}

%%
"int"                    { return INT; }
"float"                  { return FLOAT; }
"bool"                   { return BOOL; }
"true"|"false"           { return BOOLCONST; }
[A-Za-z_][A-Za-z0-9_]*   { yylval.str = strdup(yytext); return ID; }
[0-9]+"."[0-9]+          { return FLOATCONST; }
[0-9]+                   { return INTCONST; }
"<"|">"|"<="|">="|"=="   { return RELOP; }
"&&"                     { return AND; }
[ \t\r\n]+               { }
.                        { return yytext[0]; }
%%
