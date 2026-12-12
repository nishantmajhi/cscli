/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Scanner for the C-subset syntax checker (pair: yacc/cd_syntax_checker.y)
 * Recognizes keywords, identifiers, numbers and operators of a small C
 * subset and keeps the line number for error messages.
 * Build: bison -y -d cd_syntax_checker.y && flex cd_syntax_checker.l &&
 *        gcc y.tab.c lex.yy.c -o checker
 * Run:   ./checker < program.c
 */
%option noyywrap nounput noinput yylineno
%{
#include "y.tab.h"
%}

%%
"int"|"float"|"char"     { return TYPE; }
"if"                     { return IF; }
"else"                   { return ELSE; }
"while"                  { return WHILE; }
"return"                 { return RETURN; }
[A-Za-z_][A-Za-z0-9_]*   { return ID; }
[0-9]+("."[0-9]+)?       { return NUM; }
"<="|">="|"=="|"!="|"<"|">"  { return RELOP; }
"&&"                     { return AND; }
"||"                     { return OR; }
"//".*                   { }
[ \t\r\n]+               { }
.                        { return yytext[0]; }
%%
