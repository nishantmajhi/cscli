/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Intermediate code generation - three-address code for assignments
 * A recursive-descent translator (SDT) that generates three-address code
 * for assignment statements with + - * / unary minus, parentheses and
 * array references a[i] (address = base + i * width, width 4).
 * Each E.addr is a name, constant or new temporary t1, t2, ...
 * Build: gcc -Wall -std=c11 cd_three_address_code.c -o tac
 * Run:   ./tac ["x = a[i] * -b + (c - d) / e"]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

static const char *ip;
static int ntemp = 0;

static char *newtemp(void) { char *t = malloc(8); sprintf(t, "t%d", ++ntemp); return t; }
static void skip(void) { while (isspace((unsigned char)*ip)) ip++; }
static void die(const char *m) { fprintf(stderr, "syntax error: %s at '%s'\n", m, ip); exit(1); }
static char *word(void) {                         /* identifier or number */
    skip();
    const char *s = ip;
    while (isalnum((unsigned char)*ip) || *ip == '_') ip++;
    if (s == ip) die("operand expected");
    char *w = malloc(ip - s + 1);
    memcpy(w, s, ip - s); w[ip - s] = 0;
    return w;
}

static char *expr(void);
static char *factor(void) {
    skip();
    if (*ip == '(') { ip++; char *a = expr(); skip(); if (*ip++ != ')') die("')' expected"); return a; }
    if (*ip == '-') { ip++; char *a = factor(), *t = newtemp(); printf("    %s = minus %s\n", t, a); return t; }
    char *name = word();
    skip();
    if (*ip == '[') {                              /* array element: base[index] */
        ip++;
        char *idx = expr();
        skip(); if (*ip++ != ']') die("']' expected");
        char *off = newtemp(), *t = newtemp();
        printf("    %s = %s * 4\n", off, idx);
        printf("    %s = %s[%s]\n", t, name, off);
        return t;
    }
    return name;
}
static char *term(void) {
    char *a = factor();
    for (skip(); *ip == '*' || *ip == '/'; skip()) {
        char op = *ip++;
        char *b = factor(), *t = newtemp();
        printf("    %s = %s %c %s\n", t, a, op, b);
        a = t;
    }
    return a;
}
static char *expr(void) {
    char *a = term();
    for (skip(); *ip == '+' || *ip == '-'; skip()) {
        char op = *ip++;
        char *b = term(), *t = newtemp();
        printf("    %s = %s %c %s\n", t, a, op, b);
        a = t;
    }
    return a;
}

static void statement(const char *s) {
    ip = s; ntemp = 0;
    printf("%s\n", s);
    char *lhs = word();
    skip();
    if (*ip++ != '=') die("'=' expected");
    char *rhs = expr();
    skip();
    if (*ip) die("unexpected text");
    printf("    %s = %s\n\n", lhs, rhs);
}

int main(int argc, char **argv) {
    if (argc > 1) { statement(argv[1]); return 0; }
    statement("a = b * -c + b * -c");
    statement("x = a[i] * -b + (c - d) / e");
    statement("y = (p + q) * (p + q) - r / 2");
    return 0;
}
