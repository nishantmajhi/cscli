/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - a first lex program (like the Unix wc tool)
 * Counts lines, words, characters, blank spaces and tabs in its input.
 * Build: flex cd_count_lines_words_chars.l && gcc lex.yy.c -o wc_lex
 * Run:   ./wc_lex < file.txt     (or type text, end with Ctrl-D)
 */
%option noyywrap nounput noinput
%{
#include <stdio.h>
long lines = 0, words = 0, chars = 0, spaces = 0, tabs = 0;
%}

%%
[^ \t\n]+   { words++; chars += yyleng; }
" "         { spaces++; chars++; }
\t          { tabs++; chars++; }
\n          { lines++; chars++; }
%%

int main(void) {
    yylex();
    printf("Lines      : %ld\n", lines);
    printf("Words      : %ld\n", words);
    printf("Characters : %ld\n", chars);
    printf("Spaces     : %ld\n", spaces);
    printf("Tabs       : %ld\n", tabs);
    return 0;
}
