/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2-2.3: Parser generator (yacc/bison) - desk calculator (pair: lex/cd_calculator.l)
 * Grammar with %left/%right precedence and %prec for unary minus; semantic
 * actions compute values (synthesized attributes). Variables a-z can be assigned.
 * Build: bison -y -d cd_calculator.y && flex cd_calculator.l &&
 *        gcc y.tab.c lex.yy.c -o calc -lm
 * Run:   ./calc   (one expression or assignment per line; Ctrl-D to quit)
 */
%{
#include <stdio.h>
#include <math.h>
int yylex(void);
void yyerror(const char *s);
double vars[26];
%}

%union { double dval; int index; }
%token <dval> NUMBER
%token <index> VARIABLE
%type  <dval> expr

%right '='
%left '+' '-'
%left '*' '/' '%'
%right '^'
%right UMINUS

%%
input   : /* empty */
        | input line
        ;
line    : '\n'
        | expr '\n'                 { printf("= %g\n", $1); }
        | VARIABLE '=' expr '\n'    { vars[$1] = $3; printf("%c = %g\n", $1 + 'a', $3); }
        | error '\n'                { yyerrok; }
        ;
expr    : expr '+' expr             { $$ = $1 + $3; }
        | expr '-' expr             { $$ = $1 - $3; }
        | expr '*' expr             { $$ = $1 * $3; }
        | expr '/' expr             { if ($3 == 0) { yyerror("division by zero"); $$ = 0; } else $$ = $1 / $3; }
        | expr '%' expr             { $$ = fmod($1, $3); }
        | expr '^' expr             { $$ = pow($1, $3); }
        | '-' expr %prec UMINUS     { $$ = -$2; }
        | '(' expr ')'              { $$ = $2; }
        | NUMBER                    { $$ = $1; }
        | VARIABLE                  { $$ = vars[$1]; }
        ;
%%

void yyerror(const char *s) { fprintf(stderr, "error: %s\n", s); }

int main(void) {
    printf("Calculator: enter expressions (e.g. 2+3*4, x=5, -(x+1)^2)\n");
    yyparse();
    return 0;
}
