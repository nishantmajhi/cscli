/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Syntax analysis - syntax checker for a C subset (pair: lex/cd_syntax_checker.l)
 * Checks declarations, assignments, if/else, while, return and blocks
 * inside one function and reports each syntax error with its line number,
 * recovering at ';' or '}' using the yacc 'error' token.
 * Build: bison -y -d cd_syntax_checker.y && flex cd_syntax_checker.l &&
 *        gcc y.tab.c lex.yy.c -o checker
 * Run:   ./checker < program.c
 */
%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *s);
extern int yylineno;
int errors = 0;
%}

%token TYPE IF ELSE WHILE RETURN ID NUM RELOP AND OR
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE
%left OR
%left AND
%left RELOP
%left '+' '-'
%left '*' '/' '%'

%%
program   : TYPE ID '(' params ')' block
          ;
params    : /* empty */
          | param_list
          ;
param_list: TYPE ID
          | param_list ',' TYPE ID
          ;
block     : '{' stmts '}'
          ;
stmts     : /* empty */
          | stmts stmt
          ;
stmt      : TYPE id_list ';'
          | ID '=' expr ';'
          | IF '(' expr ')' stmt %prec LOWER_THAN_ELSE   /* dangling else */
          | IF '(' expr ')' stmt ELSE stmt
          | WHILE '(' expr ')' stmt
          | RETURN expr ';'
          | block
          | ';'
          | error ';'          { yyerrok; }
          | error '}'          { yyerrok; }
          ;
id_list   : init
          | id_list ',' init
          ;
init      : ID
          | ID '=' expr
          ;
expr      : expr '+' expr | expr '-' expr | expr '*' expr | expr '/' expr | expr '%' expr
          | expr RELOP expr | expr AND expr | expr OR expr
          | '(' expr ')' | ID | NUM
          | ID '(' args ')'
          ;
args      : /* empty */
          | arg_list
          ;
arg_list  : expr
          | arg_list ',' expr
          ;
%%

void yyerror(const char *s) {
    errors++;
    fprintf(stderr, "line %d: %s\n", yylineno, s);
}

int main(void) {
    yyparse();
    if (errors == 0) printf("Program is syntactically correct.\n");
    else printf("%d syntax error(s) found.\n", errors);
    return errors != 0;
}
