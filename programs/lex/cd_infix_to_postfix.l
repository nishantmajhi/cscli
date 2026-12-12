/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Scanner for the infix-to-postfix translator (pair: yacc/cd_infix_to_postfix.y)
 * Returns identifiers and numbers (lexeme copied into yylval) and operators.
 * Build: bison -y -d cd_infix_to_postfix.y && flex cd_infix_to_postfix.l &&
 *        gcc y.tab.c lex.yy.c -o postfix
 * Run:   echo "a + b * (c - d) / 2" | ./postfix
 */
%option noyywrap nounput noinput
%{
#include <string.h>
#include "y.tab.h"
%}

%%
[A-Za-z_][A-Za-z0-9_]*|[0-9]+   { yylval.str = strdup(yytext); return OPERAND; }
[-+*/^()]                       { return yytext[0]; }
\n                              { return '\n'; }
[ \t\r]+                        { }
.                               { return yytext[0]; }
%%
