/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Scanner for the three-address code generator (pair: yacc/cd_three_address_code.y)
 * Build: bison -y -d cd_three_address_code.y && flex cd_three_address_code.l &&
 *        gcc y.tab.c lex.yy.c -o tac
 * Run:   ./tac < program.txt
 */
%option noyywrap nounput noinput
%{
#include <string.h>
#include "y.tab.h"
%}

%%
"if"                     { return IF; }
"else"                   { return ELSE; }
"while"                  { return WHILE; }
[A-Za-z_][A-Za-z0-9_]*   { yylval.str = strdup(yytext); return ID; }
[0-9]+                   { yylval.str = strdup(yytext); return NUM; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.str = strdup(yytext); return RELOP; }
[ \t\r\n]+               { }
.                        { return yytext[0]; }
%%
