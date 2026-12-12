/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Type Systems, Type Checking and Type Conversion
 * A type checker for expressions over int, float, char and bool with type
 * expressions for arrays and functions. It implements the rules
 *   E1 op E2 : max(type1, type2) with implicit widening (char < int < float),
 *   E1 relop E2 : bool,   a[i] : element type if i is int,
 *   f(arg) : result type if the argument type matches,
 * and reports type errors. Expressions are given as small syntax trees.
 * Build: gcc -Wall -std=c11 cd_type_checking.c -o typecheck
 * Run:   ./typecheck
 */
#include <stdio.h>
#include <string.h>

typedef enum { CHAR, INT, FLOAT, BOOL, ARRAY, FUNC, ERR } Kind;
typedef struct Type { Kind kind; const struct Type *elem, *arg, *result; int size; } Type;

static const Type tchar = { CHAR }, tint = { INT }, tfloat = { FLOAT }, tbool = { BOOL }, terr = { ERR };
static const Type arr_int = { ARRAY, &tint, 0, 0, 10 };              /* array(10, int) */
static const Type fn_float_int = { FUNC, 0, &tfloat, &tint, 0 };     /* float -> int  */

static void type_str(const Type *t, char *buf) {
    static const char *n[] = { "char", "int", "float", "bool", "", "", "type_error" };
    char a[64], b[64];
    if (t->kind == ARRAY) { type_str(t->elem, a); sprintf(buf, "array(%d, %s)", t->size, a); }
    else if (t->kind == FUNC) { type_str(t->arg, a); type_str(t->result, b); sprintf(buf, "%s -> %s", a, b); }
    else strcpy(buf, n[t->kind]);
}

/* expression nodes */
typedef struct Expr { char op; const char *name; const Type *type; const struct Expr *l, *r; } Expr;
static int numeric(const Type *t) { return t->kind == CHAR || t->kind == INT || t->kind == FLOAT; }

static const Type *check(const Expr *e, int depth) {
    char s1[64], s2[64];
    const Type *t = &terr, *a, *b;
    switch (e->op) {
    case 'v': t = e->type; break;                             /* identifier or constant */
    case '+': case '-': case '*': case '/':
        a = check(e->l, depth + 1); b = check(e->r, depth + 1);
        if (numeric(a) && numeric(b)) {
            t = a->kind >= b->kind ? a : b;                     /* max in widening order */
            if (a->kind != b->kind) {
                type_str(a->kind < b->kind ? a : b, s1); type_str(t, s2);
                printf("%*s  coercion: %s operand widened to %s\n", depth * 2, "", s1, s2);
            }
        } else if (a->kind != ERR && b->kind != ERR) {
            type_str(a, s1); type_str(b, s2);
            printf("%*s  ERROR: operator %c cannot be applied to %s and %s\n", depth * 2, "", e->op, s1, s2);
        }
        break;
    case '<':
        a = check(e->l, depth + 1); b = check(e->r, depth + 1);
        if (numeric(a) && numeric(b)) t = &tbool;
        else if (a->kind != ERR && b->kind != ERR) printf("%*s  ERROR: relational operator needs numeric operands\n", depth * 2, "");
        break;
    case '&':
        a = check(e->l, depth + 1); b = check(e->r, depth + 1);
        if (a->kind == BOOL && b->kind == BOOL) t = &tbool;
        else printf("%*s  ERROR: && needs bool operands\n", depth * 2, "");
        break;
    case '[':
        a = check(e->l, depth + 1); b = check(e->r, depth + 1);
        if (a->kind != ARRAY) printf("%*s  ERROR: indexing a non-array\n", depth * 2, "");
        else if (b->kind != INT && b->kind != CHAR) printf("%*s  ERROR: array index must be an integer\n", depth * 2, "");
        else t = a->elem;
        break;
    case '(':
        a = check(e->l, depth + 1); b = check(e->r, depth + 1);
        if (a->kind != FUNC) printf("%*s  ERROR: call of a non-function\n", depth * 2, "");
        else if (b->kind == a->arg->kind || (numeric(b) && numeric(a->arg) && b->kind < a->arg->kind)) t = a->result;
        else { type_str(a->arg, s1); type_str(b, s2); printf("%*s  ERROR: argument should be %s, got %s\n", depth * 2, "", s1, s2); }
        break;
    }
    return t;
}

int main(void) {
    Expr i = { 'v', "i", &tint }, x = { 'v', "x", &tfloat }, c = { 'v', "c", &tchar }, ok = { 'v', "ok", &tbool };
    Expr a = { 'v', "a", &arr_int }, f = { 'v', "f", &fn_float_int }, two = { 'v', "2", &tint };
    Expr e1 = { '+', 0, 0, &i, &x };                   /* i + x       */
    Expr ai = { '[', 0, 0, &a, &i };                   /* a[i]        */
    Expr e2 = { '*', 0, 0, &ai, &two };                /* a[i] * 2    */
    Expr ax = { '[', 0, 0, &a, &x };                   /* a[x]        */
    Expr fi = { '(', 0, 0, &f, &i };                   /* f(i)        */
    Expr fo = { '(', 0, 0, &f, &ok };                  /* f(ok)       */
    Expr rel = { '<', 0, 0, &c, &x };                  /* c < x       */
    Expr land = { '&', 0, 0, &rel, &ok };              /* c < x && ok */
    Expr bad = { '+', 0, 0, &ok, &i };                 /* ok + i      */
    struct { const char *text; Expr *e; } tests[] = {
        { "i + x", &e1 }, { "a[i] * 2", &e2 }, { "a[x]", &ax }, { "f(i)", &fi }, { "f(ok)", &fo },
        { "c < x && ok", &land }, { "ok + i", &bad },
    };
    printf("Declarations: int i; float x; char c; bool ok; int a[10]; int f(float);\n\n");
    for (size_t k = 0; k < sizeof tests / sizeof *tests; k++) {
        char buf[64];
        printf("%s\n", tests[k].text);
        type_str(check(tests[k].e, 0), buf);
        printf("  => type: %s\n\n", buf);
    }
    return 0;
}
