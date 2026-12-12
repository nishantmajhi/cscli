/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Intermediate code generation - three-address code (pair: lex/cd_three_address_code.l)
 * Syntax-directed translation of assignments, arithmetic expressions,
 * if / if-else and while statements into three-address code with
 * temporaries t1, t2, ... and labels L1, L2, ... Marker nonterminals
 * (empty rules) emit the jumps and labels at the right moment.
 * Build: bison -y -d cd_three_address_code.y && flex cd_three_address_code.l &&
 *        gcc y.tab.c lex.yy.c -o tac
 * Run:   ./tac < program.txt    e.g.  while (i < n) { s = s + a * i; i = i + 1; }
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int yylex(void);
void yyerror(const char *s);

static int ntemp = 0, nlabel = 0, nline = 0;
static char *newtemp(void) {
    char buf[16];
    sprintf(buf, "t%d", ++ntemp);
    return strdup(buf);
}
static int newlabel(void) { return ++nlabel; }
static void emit(const char *fmt, const char *a, const char *b, const char *c) {
    printf("%3d:  ", ++nline);
    printf(fmt, a, b, c);
    printf("\n");
}
static void emit_label(int l) { printf("L%d:\n", l); }
static char *binop(const char *x, const char *op, const char *y) {
    char *t = newtemp();
    printf("%3d:  %s = %s %s %s\n", ++nline, t, x, op, y);
    return t;
}
%}

%union { char *str; int lbl; }
%token <str> ID NUM RELOP
%token IF ELSE WHILE
%type  <str> expr cond
%type  <lbl> ifmark elsemark whead wcond

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE
%left '+' '-'
%left '*' '/'
%right UMINUS

%%
program : /* empty */
        | program stmt
        ;
stmt    : ID '=' expr ';'                 { emit("%s = %s", $1, $3, NULL); }
        | '{' program '}'
        | IF '(' cond ')' ifmark stmt %prec LOWER_THAN_ELSE
                                          { emit_label($5); }
        | IF '(' cond ')' ifmark stmt ELSE elsemark stmt
                                          { emit_label($8); }
        | WHILE whead '(' cond ')' wcond stmt
                                          { char l[16]; sprintf(l, "L%d", $2);
                                            emit("goto %s", l, NULL, NULL); emit_label($6); }
        ;
/* markers: $<str>-1 / $<lbl>-2 reach values already on the parser stack */
ifmark  : /* empty */   { char l[16]; $$ = newlabel(); sprintf(l, "L%d", $$);
                          emit("ifFalse %s goto %s", $<str>-1, l, NULL); }
        ;
elsemark: /* empty */   { char l[16]; $$ = newlabel(); sprintf(l, "L%d", $$);
                          emit("goto %s", l, NULL, NULL); emit_label($<lbl>-2); }
        ;
whead   : /* empty */   { $$ = newlabel(); emit_label($$); }
        ;
wcond   : /* empty */   { char l[16]; $$ = newlabel(); sprintf(l, "L%d", $$);
                          emit("ifFalse %s goto %s", $<str>-1, l, NULL); }
        ;
cond    : expr RELOP expr   { $$ = malloc(strlen($1) + strlen($2) + strlen($3) + 3);
                              sprintf($$, "%s %s %s", $1, $2, $3); }
        ;
expr    : expr '+' expr     { $$ = binop($1, "+", $3); }
        | expr '-' expr     { $$ = binop($1, "-", $3); }
        | expr '*' expr     { $$ = binop($1, "*", $3); }
        | expr '/' expr     { $$ = binop($1, "/", $3); }
        | '-' expr %prec UMINUS { $$ = newtemp(); emit("%s = minus %s", $$, $2, NULL); }
        | '(' expr ')'      { $$ = $2; }
        | ID                { $$ = $1; }
        | NUM               { $$ = $1; }
        ;
%%

void yyerror(const char *s) { fprintf(stderr, "error: %s\n", s); }

int main(void) {
    printf("Three-address code:\n");
    return yyparse();
}
