/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Semantic analysis - type checking and type conversion (pair: lex/cd_type_checker.l)
 * Declarations put (name, type) in a symbol table; expressions get a
 * synthesized attribute 'type'. Reports undeclared and redeclared names,
 * operand type errors (e.g. % on float, arithmetic on bool) and assignment
 * mismatches, and notes implicit int-to-float coercions (widening).
 * Build: bison -y -d cd_type_checker.y && flex cd_type_checker.l &&
 *        gcc y.tab.c lex.yy.c -o typecheck
 * Run:   ./typecheck < program.txt
 */
%{
#include <stdio.h>
#include <string.h>
int yylex(void);
void yyerror(const char *s);
extern int yylineno;

enum { T_ERR, T_INT, T_FLOAT, T_BOOL };
static const char *tname[] = { "error", "int", "float", "bool" };

static struct { char name[32]; int type; } sym[100];
static int nsym = 0, errors = 0, decl_type;

static int lookup(const char *n) {
    for (int i = 0; i < nsym; i++) if (strcmp(sym[i].name, n) == 0) return i;
    return -1;
}
static void declare(const char *n, int t) {
    if (lookup(n) >= 0) { printf("line %d: error: '%s' redeclared\n", yylineno, n); errors++; return; }
    strncpy(sym[nsym].name, n, 31); sym[nsym++].type = t;
    printf("line %d: declared %s : %s\n", yylineno, n, tname[t]);
}
static int arith(int a, char op, int b) {      /* result type of a op b */
    if (a == T_ERR || b == T_ERR) return T_ERR;
    if (a == T_BOOL || b == T_BOOL) {
        printf("line %d: error: operator '%c' applied to bool\n", yylineno, op); errors++; return T_ERR;
    }
    if (op == '%' && (a == T_FLOAT || b == T_FLOAT)) {
        printf("line %d: error: operator %% needs int operands\n", yylineno); errors++; return T_ERR;
    }
    if (a != b) { printf("line %d: note: int operand converted to float (inttofloat)\n", yylineno); return T_FLOAT; }
    return a;
}
%}

%union { char *str; int type; }
%token <str> ID
%token INT FLOAT BOOL INTCONST FLOATCONST BOOLCONST RELOP AND
%type  <type> expr type

%left AND
%nonassoc RELOP
%left '+' '-'
%left '*' '/' '%'

%%
program : /* empty */
        | program decl
        | program assign
        ;
decl    : type { decl_type = $1; } idlist ';'
        ;
type    : INT      { $$ = T_INT; }
        | FLOAT    { $$ = T_FLOAT; }
        | BOOL     { $$ = T_BOOL; }
        ;
idlist  : ID               { declare($1, decl_type); }
        | idlist ',' ID    { declare($3, decl_type); }
        ;
assign  : ID '=' expr ';'  {
              int i = lookup($1);
              if (i < 0) { printf("line %d: error: '%s' undeclared\n", yylineno, $1); errors++; }
              else if ($3 == T_ERR) ;
              else if (sym[i].type == $3)
                  printf("line %d: ok: %s = <%s>\n", yylineno, $1, tname[$3]);
              else if (sym[i].type == T_FLOAT && $3 == T_INT)
                  printf("line %d: ok: %s = inttofloat(<int>)\n", yylineno, $1);
              else { printf("line %d: error: cannot assign %s to %s variable '%s'\n",
                            yylineno, tname[$3], tname[sym[i].type], $1); errors++; }
          }
        ;
expr    : expr '+' expr    { $$ = arith($1, '+', $3); }
        | expr '-' expr    { $$ = arith($1, '-', $3); }
        | expr '*' expr    { $$ = arith($1, '*', $3); }
        | expr '/' expr    { $$ = arith($1, '/', $3); }
        | expr '%' expr    { $$ = arith($1, '%', $3); }
        | expr RELOP expr  { $$ = (arith($1, '<', $3) == T_ERR) ? T_ERR : T_BOOL; }
        | expr AND expr    { if ($1 == T_BOOL && $3 == T_BOOL) $$ = T_BOOL;
                             else { if ($1 != T_ERR && $3 != T_ERR) { printf("line %d: error: && needs bool operands\n", yylineno); errors++; } $$ = T_ERR; } }
        | '(' expr ')'     { $$ = $2; }
        | INTCONST         { $$ = T_INT; }
        | FLOATCONST       { $$ = T_FLOAT; }
        | BOOLCONST        { $$ = T_BOOL; }
        | ID               { int i = lookup($1);
                             if (i < 0) { printf("line %d: error: '%s' undeclared\n", yylineno, $1); errors++; $$ = T_ERR; }
                             else $$ = sym[i].type; }
        ;
%%

void yyerror(const char *s) { printf("line %d: %s\n", yylineno, s); errors++; }

int main(void) {
    yyparse();
    printf("\n%d semantic/syntax error(s).\n", errors);
    return 0;
}
