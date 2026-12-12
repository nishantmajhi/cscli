/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Scanner for the syntax tree builder (pair: yacc/cd_abstract_syntax_tree.y)
 * Build: bison -y -d cd_abstract_syntax_tree.y && flex cd_abstract_syntax_tree.l &&
 *        gcc y.tab.c lex.yy.c -o ast
 * Run:   echo "x = a + b * (c - 4);" | ./ast
 */
%option noyywrap nounput noinput
%{
#include <string.h>
#include "y.tab.h"
%}

%%
[A-Za-z_][A-Za-z0-9_]*   { yylval.str = strdup(yytext); return ID; }
[0-9]+                   { yylval.str = strdup(yytext); return NUM; }
[ \t\r\n]+               { }
.                        { return yytext[0]; }
%%
