/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Syntax Directed Translation - infix to postfix (pair: lex/cd_infix_to_postfix.l)
 * A translation scheme with semantic actions placed at the END of each
 * production (postfix SDT): operands are printed when reduced, operators
 * after both their operands, which yields postfix (reverse Polish) notation.
 * Build: bison -y -d cd_infix_to_postfix.y && flex cd_infix_to_postfix.l &&
 *        gcc y.tab.c lex.yy.c -o postfix
 * Run:   echo "a + b * (c - d) / 2" | ./postfix
 */
%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);
void yyerror(const char *s);
%}

%union { char *str; }
%token <str> OPERAND

%left '+' '-'
%left '*' '/'
%right '^'

%%
lines : /* empty */
      | lines line
      ;
line  : e '\n'         { printf("\n"); }
      | '\n'
      | error '\n'     { yyerrok; }
      ;
e     : e '+' e        { printf("+ "); }
      | e '-' e        { printf("- "); }
      | e '*' e        { printf("* "); }
      | e '/' e        { printf("/ "); }
      | e '^' e        { printf("^ "); }
      | '(' e ')'
      | OPERAND        { printf("%s ", $1); free($1); }
      ;
%%

void yyerror(const char *s) { fprintf(stderr, "\nerror: %s\n", s); }

int main(void) {
    printf("Postfix form of each input line:\n");
    return yyparse();
}
