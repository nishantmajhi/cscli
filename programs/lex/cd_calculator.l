/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Lexical analyzer for the yacc calculator (pair: yacc/cd_calculator.y)
 * Returns NUMBER (with its value in yylval), single-letter VARIABLE names,
 * operators and newlines to the parser generated from cd_calculator.y.
 * Build: bison -y -d cd_calculator.y && flex cd_calculator.l &&
 *        gcc y.tab.c lex.yy.c -o calc -lm
 * Run:   ./calc      then type expressions, e.g.  x = 2 ^ 3   and   x * (4 - 1)
 */
%option noyywrap nounput noinput
%{
#include <stdlib.h>
#include "y.tab.h"
%}

%%
[0-9]+("."[0-9]+)?   { yylval.dval = atof(yytext); return NUMBER; }
[a-z]                { yylval.index = yytext[0] - 'a'; return VARIABLE; }
[-+*/^%()=]          { return yytext[0]; }
\n                   { return '\n'; }
[ \t\r]+             { }
.                    { return yytext[0];   /* the parser reports the error */ }
%%
