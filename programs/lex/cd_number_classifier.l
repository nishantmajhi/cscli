/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - regular definitions for numeric constants
 * Classifies each word of the input as a decimal integer, octal, hexadecimal,
 * binary, real number, real number with exponent, or "not a number".
 * Build: flex cd_number_classifier.l && gcc lex.yy.c -o numbers
 * Run:   echo "42 017 0x1F 0b101 3.14 6.02e23 .5 12abc" | ./numbers
 */
%option noyywrap nounput noinput
%{
#include <stdio.h>
%}

D      [0-9]
EXP    [eE][+-]?{D}+

%%
[+-]?0[0-7]+                       { printf("%-12s octal integer\n", yytext); }
[+-]?0[xX][0-9a-fA-F]+             { printf("%-12s hexadecimal integer\n", yytext); }
[+-]?0[bB][01]+                    { printf("%-12s binary integer\n", yytext); }
[+-]?{D}+                          { printf("%-12s decimal integer\n", yytext); }
[+-]?({D}+"."{D}*|"."{D}+)         { printf("%-12s real number\n", yytext); }
[+-]?({D}+"."?{D}*|"."{D}+){EXP}   { printf("%-12s real number with exponent\n", yytext); }
[^ \t\n]+                          { printf("%-12s not a number\n", yytext); }
[ \t\n]+                           { }
%%

int main(void) {
    yylex();
    return 0;
}
