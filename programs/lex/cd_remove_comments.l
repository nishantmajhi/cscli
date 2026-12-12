/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - using start conditions
 * Removes C comments (// and multi-line) from a program while keeping
 * string literals intact, and reports how many comments were removed.
 * Uses an exclusive start condition COMMENT for the multi-line case.
 * Build: flex cd_remove_comments.l && gcc lex.yy.c -o nocomment
 * Run:   ./nocomment < input.c > output.c
 */
%option noyywrap nounput noinput
%x COMMENT
%{
#include <stdio.h>
int removed = 0;
%}

%%
\"([^"\\\n]|\\.)*\"   { ECHO;                      /* strings may contain // */ }
"//"[^\n]*            { removed++; }
"/*"                  { removed++; BEGIN(COMMENT); }
<COMMENT>"*/"         { BEGIN(INITIAL); }
<COMMENT>\n           { ECHO;                      /* keep line numbers */ }
<COMMENT>.            { }
.|\n                  { ECHO; }
%%

int main(void) {
    yylex();
    fprintf(stderr, "Comments removed: %d\n", removed);
    return 0;
}
