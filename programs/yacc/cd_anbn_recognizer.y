/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Syntax analysis with yacc - recognizing a context-free language
 * Accepts lines of the form a^n b^n (n >= 1), which no regular expression
 * (and hence no lex pattern alone) can recognize, using S -> a S b | a b.
 * The scanner is hand-written in this file.
 * Build: bison -y cd_anbn_recognizer.y && gcc y.tab.c -o anbn
 * Run:   printf "ab\naabb\naab\nabab\n" | ./anbn
 */
%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *s);
%}

%token A B NL OTHER

%%
input : /* empty */
      | input line
      ;
line  : s NL             { printf("valid   : n = %d\n", $1); }
      | error NL         { yyerrok; }
      ;
s     : A s B            { $$ = $2 + 1; }
      | A B              { $$ = 1; }
      ;
%%

int yylex(void) {
    int c = getchar();
    switch (c) {
    case EOF:  return 0;
    case 'a':  return A;
    case 'b':  return B;
    case '\n': return NL;
    default:   return OTHER;
    }
}

void yyerror(const char *s) { (void)s; printf("invalid : not of the form a^n b^n\n"); }

int main(void) { return yyparse(); }
