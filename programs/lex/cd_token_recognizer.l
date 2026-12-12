/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - specification and recognition of tokens
 * Recognizes keywords, identifiers, integer/real numbers, operators,
 * punctuation, string literals and comments, printing one token per line.
 * Build: flex cd_token_recognizer.l && gcc lex.yy.c -o tokens
 * Run:   ./tokens < program.c     (or type text, end with Ctrl-D)
 */
%option noyywrap nounput noinput
%{
#include <stdio.h>
int line = 1;
%}

DIGIT    [0-9]
LETTER   [A-Za-z_]
ID       {LETTER}({LETTER}|{DIGIT})*
INT      {DIGIT}+
REAL     {DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?

%%
^[ \t]*"#".*                 { printf("%3d  PREPROCESSOR %s\n", line, yytext); }
"/*"([^*]|\*+[^*/])*\*+"/"   { /* multi-line comment: count its newlines */
                               printf("%3d  COMMENT      (block)\n", line);
                               for (char *p = yytext; *p; p++) if (*p == '\n') line++; }
"//".*                       { printf("%3d  COMMENT      (line)\n", line); }

int|float|char|double|void|if|else|while|for|do|return|break|continue|switch|case {
                               printf("%3d  KEYWORD      %s\n", line, yytext); }
{ID}                         { printf("%3d  IDENTIFIER   %s\n", line, yytext); }
{REAL}                       { printf("%3d  REAL         %s\n", line, yytext); }
{INT}                        { printf("%3d  INTEGER      %s\n", line, yytext); }
\"([^"\\\n]|\\.)*\"          { printf("%3d  STRING       %s\n", line, yytext); }
"=="|"!="|"<="|">="|"<"|">"  { printf("%3d  RELOP        %s\n", line, yytext); }
"&&"|"||"|"!"                { printf("%3d  LOGICAL_OP   %s\n", line, yytext); }
"++"|"--"                    { printf("%3d  INC_DEC      %s\n", line, yytext); }
"+"|"-"|"*"|"/"|"%"          { printf("%3d  ARITH_OP     %s\n", line, yytext); }
"="|"+="|"-="|"*="|"/="      { printf("%3d  ASSIGN_OP    %s\n", line, yytext); }
[(){}\[\];,]                 { printf("%3d  PUNCTUATION  %s\n", line, yytext); }
\n                           { line++; }
[ \t\r]+                     { /* skip white space */ }
{DIGIT}+{LETTER}+            { printf("%3d  ERROR        invalid identifier '%s'\n", line, yytext); }
.                            { printf("%3d  ERROR        unknown character '%s'\n", line, yytext); }
%%

int main(void) {
    printf("LINE TOKEN        LEXEME\n");
    yylex();
    return 0;
}
