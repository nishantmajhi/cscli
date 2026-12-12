/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Ambiguous grammars resolved with precedence and associativity
 * The ambiguous grammar E -> E+E | E-E | E*E | E/E | E^E | -E | (E) | num is
 * made deterministic by %left/%right declarations. Each input line is
 * printed fully parenthesized (showing how it was grouped) and evaluated.
 * yylex is written by hand in this file, so no lex file is needed.
 * Build: bison -y cd_expression_precedence.y && gcc y.tab.c -o prec -lm
 * Run:   echo "1 - 2 - 3 + 4 * 2 ^ 3 ^ 2" | ./prec
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
int yylex(void);
void yyerror(const char *s);

static char *join(const char *a, const char *op, const char *b) {
    char *s = malloc(strlen(a) + strlen(b) + strlen(op) + 5);
    if (*a) sprintf(s, "(%s %s %s)", a, op, b);
    else    sprintf(s, "(%s%s)", op, b);           /* unary operator */
    return s;
}
%}

%union { struct { double val; char *text; } n; }
%token <n> NUM
%type  <n> e

%left '+' '-'          /* lowest precedence, left associative */
%left '*' '/'
%right '^'             /* exponent is right associative */
%right UMINUS          /* highest: so -2^2 groups as (-2)^2 here */

%%
lines : /* empty */
      | lines e '\n'      { printf("grouping: %s\nvalue   : %g\n\n", $2.text, $2.val); }
      | lines '\n'
      | lines error '\n'  { yyerrok; }
      ;
e     : e '+' e           { $$.val = $1.val + $3.val; $$.text = join($1.text, "+", $3.text); }
      | e '-' e           { $$.val = $1.val - $3.val; $$.text = join($1.text, "-", $3.text); }
      | e '*' e           { $$.val = $1.val * $3.val; $$.text = join($1.text, "*", $3.text); }
      | e '/' e           { $$.val = $1.val / $3.val; $$.text = join($1.text, "/", $3.text); }
      | e '^' e           { $$.val = pow($1.val, $3.val); $$.text = join($1.text, "^", $3.text); }
      | '-' e %prec UMINUS { $$.val = -$2.val; $$.text = join("", "-", $2.text); }
      | '(' e ')'         { $$ = $2; }
      | NUM               { $$ = $1; }
      ;
%%

int yylex(void) {
    int c;
    while ((c = getchar()) == ' ' || c == '\t') ;
    if (c == EOF) return 0;
    if (isdigit(c) || c == '.') {
        char buf[64]; int i = 0;
        do { if (i < 63) buf[i++] = c; c = getchar(); } while (isdigit(c) || c == '.');
        ungetc(c, stdin);
        buf[i] = '\0';
        yylval.n.val = atof(buf);
        yylval.n.text = strdup(buf);
        return NUM;
    }
    return c;
}

void yyerror(const char *s) { fprintf(stderr, "error: %s\n", s); }

int main(void) { return yyparse(); }
