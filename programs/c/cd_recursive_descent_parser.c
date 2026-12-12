/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Top-down parsing - recursive descent parser
 * One procedure per nonterminal for the grammar (left recursion removed):
 *   E -> T E'    E' -> + T E' | - T E' | e
 *   T -> F T'    T' -> * F T' | / F T' | e
 *   F -> ( E ) | id | num
 * The parser also evaluates the expression (identifiers have value 1..26
 * from their letter, to keep the demo self-contained) and traces calls.
 * Build: gcc -Wall -std=c11 cd_recursive_descent_parser.c -o rdp
 * Run:   ./rdp ["expression"]
 */
#include <stdio.h>
#include <stdlib.h>
#include <ctype.h>

static const char *ip;            /* input pointer */
static int depth = 0, error = 0;

static void skip(void);
static void trace(const char *nt) { skip(); printf("%*s%s  (next: '%s')\n", depth * 2, "", nt, *ip ? (char[]){ *ip, 0 } : "$"); }
static void skip(void) { while (*ip == ' ') ip++; }
static void fail(const char *msg) {
    if (!error) printf("Syntax error at '%s': %s\n", *ip ? ip : "$", msg);
    error = 1;
}

static double E(void);
static double F(void) {
    double v = 0;
    trace("F"); depth++;
    skip();
    if (*ip == '(') {
        ip++;
        v = E();
        skip();
        if (*ip == ')') ip++; else fail("expected ')'");
    } else if (isdigit((unsigned char)*ip)) {
        v = strtod(ip, (char **)&ip);
    } else if (isalpha((unsigned char)*ip)) {
        v = tolower((unsigned char)*ip) - 'a' + 1;
        while (isalnum((unsigned char)*ip)) ip++;
    } else fail("expected '(', id or number");
    depth--;
    return v;
}
static double Tprime(double left) {      /* inherited attribute: value so far */
    trace("T'"); depth++;
    skip();
    while (*ip == '*' || *ip == '/') {   /* T' -> * F T' realised as a loop */
        char op = *ip++;
        double r = F();
        left = op == '*' ? left * r : left / r;
        skip();
    }
    depth--;
    return left;
}
static double T(void) { trace("T"); depth++; double v = Tprime(F()); depth--; return v; }
static double Eprime(double left) {
    trace("E'"); depth++;
    skip();
    while (*ip == '+' || *ip == '-') {
        char op = *ip++;
        double r = T();
        left = op == '+' ? left + r : left - r;
        skip();
    }
    depth--;
    return left;
}
static double E(void) { trace("E"); depth++; double v = Eprime(T()); depth--; return v; }

int main(int argc, char **argv) {
    const char *input = argc > 1 ? argv[1] : "(a + 2) * c - 8 / 4";
    ip = input;
    printf("Input: %s   (a=1, b=2, c=3, ...)\nCall trace:\n", input);
    double v = E();
    skip();
    if (*ip && !error) fail("unexpected symbol after expression");
    if (!error) printf("\nString accepted. Value = %g\n", v);
    else printf("\nString rejected.\n");
    return error;
}
