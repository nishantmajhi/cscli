/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Syntax tree representation (pair: lex/cd_abstract_syntax_tree.l)
 * Semantic actions build an abstract syntax tree with mknode/mkleaf (an
 * S-attributed definition: each node pointer is a synthesized attribute).
 * The tree is printed sideways, in prefix and in postfix form, and evaluated
 * when it contains only numbers.
 * Build: bison -y -d cd_abstract_syntax_tree.y && flex cd_abstract_syntax_tree.l &&
 *        gcc y.tab.c lex.yy.c -o ast
 * Run:   echo "x = a + b * (c - 4); y = (2 + 3) * 4;" | ./ast
 */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int yylex(void);
void yyerror(const char *s);

typedef struct node {
    char *label;                   /* operator or leaf lexeme */
    struct node *left, *right;
} Node;

static Node *mknode(const char *op, Node *l, Node *r) {
    Node *n = malloc(sizeof *n);
    n->label = strdup(op); n->left = l; n->right = r;
    return n;
}
static Node *mkleaf(char *lexeme) { Node *n = mknode(lexeme, NULL, NULL); free(lexeme); return n; }

static void print_tree(Node *n, int depth) {      /* right subtree on top */
    if (!n) return;
    print_tree(n->right, depth + 1);
    printf("%*s%s\n", depth * 6, "", n->label);
    print_tree(n->left, depth + 1);
}
static void prefix(Node *n)  { if (n) { printf("%s ", n->label); prefix(n->left); prefix(n->right); } }
static void postfix(Node *n) { if (n) { postfix(n->left); postfix(n->right); printf("%s ", n->label); } }
static int constant(Node *n, double *v) {          /* evaluate if all leaves are numbers */
    double a, b;
    if (!n->left) { char *end; *v = strtod(n->label, &end); return *end == '\0'; }
    if (!constant(n->left, &a)) return 0;
    if (n->right == NULL) { *v = -a; return 1; }   /* unary minus */
    if (!constant(n->right, &b)) return 0;
    switch (n->label[0]) {
    case '+': *v = a + b; break;
    case '-': *v = a - b; break;
    case '*': *v = a * b; break;
    default:  *v = a / b; break;
    }
    return 1;
}
static void free_tree(Node *n) { if (n) { free_tree(n->left); free_tree(n->right); free(n->label); free(n); } }
%}

%union { char *str; struct node *np; }
%token <str> ID NUM
%type  <np> expr

%left '+' '-'
%left '*' '/'
%right UMINUS

%%
stmts : /* empty */
      | stmts stmt
      ;
stmt  : ID '=' expr ';'  {
            Node *root = mknode("=", mkleaf($1), $3);
            double v;
            printf("Syntax tree (rotated: root at left, right child above):\n");
            print_tree(root, 0);
            printf("Prefix : "); prefix(root);  printf("\n");
            printf("Postfix: "); postfix(root); printf("\n");
            if (constant($3, &v)) printf("Value  : %s = %g\n", root->left->label, v);
            printf("\n");
            free_tree(root);
        }
      ;
expr  : expr '+' expr          { $$ = mknode("+", $1, $3); }
      | expr '-' expr          { $$ = mknode("-", $1, $3); }
      | expr '*' expr          { $$ = mknode("*", $1, $3); }
      | expr '/' expr          { $$ = mknode("/", $1, $3); }
      | '-' expr %prec UMINUS  { $$ = mknode("neg", $2, NULL); }
      | '(' expr ')'           { $$ = $2;   /* parentheses vanish in an AST */ }
      | ID                     { $$ = mkleaf($1); }
      | NUM                    { $$ = mkleaf($1); }
      ;
%%

void yyerror(const char *s) { fprintf(stderr, "error: %s\n", s); }

int main(void) { return yyparse(); }
