/* Course: CSC376 Compiler Design and Construction
 * Unit 1.2: A simple one-pass compiler - syntax-directed translator (infix to postfix)
 * The classic first translator: a lexical analyzer (lexan) returning NUM,
 * ID and operator tokens with attributes, a predictive parser for
 *   expr -> term rest,  rest -> + term {print('+')} rest | - term {print('-')} rest | e
 *   term -> factor ( * factor {print('*')} | / factor {print('/')} )*
 *   factor -> ( expr ) | num {print(num)} | id {print(id)}
 * and an emitter. Translates each line of input until end of file.
 * Build: gcc -Wall -std=c11 cd_infix_to_postfix_translator.c -o translator
 * Run:   printf "9-5+2\ncount*(rate+60)/2\n" | ./translator
 */
#include <stdio.h>
#include <stdlib.h>
#include <ctype.h>
#include <setjmp.h>

enum { NUM = 256, ID, DONE };
static int lookahead, tokenval, lineno = 1;
static char lexbuf[64];
static jmp_buf on_error;

static int lexan(void) {                        /* lexical analyzer */
    int c;
    for (;;) {
        c = getchar();
        if (c == ' ' || c == '\t') continue;
        if (isdigit(c)) { ungetc(c, stdin); if (scanf("%d", &tokenval) != 1) tokenval = 0; return NUM; }
        if (isalpha(c)) {
            int n = 0;
            while (isalnum(c) && n < 63) { lexbuf[n++] = (char)c; c = getchar(); }
            lexbuf[n] = 0;
            ungetc(c, stdin);
            return ID;
        }
        if (c == EOF) return DONE;
        return c;                               /* operators, parentheses, newline */
    }
}
static void error(const char *m) { printf("  <- syntax error on line %d: %s\n", lineno, m); longjmp(on_error, 1); }
static void match(int t) { if (lookahead == t) lookahead = lexan(); else error("unexpected token"); }
static void emit(int t) {                       /* emitter */
    if (t == NUM) printf("%d ", tokenval);
    else if (t == ID) printf("%s ", lexbuf);
    else printf("%c ", t);
}

static void expr(void);
static void factor(void) {
    if (lookahead == '(') { match('('); expr(); match(')'); }
    else if (lookahead == NUM) { emit(NUM); match(NUM); }
    else if (lookahead == ID) { emit(ID); match(ID); }
    else error("operand expected");
}
static void term(void) {
    factor();
    while (lookahead == '*' || lookahead == '/') { int t = lookahead; match(t); factor(); emit(t); }
}
static void expr(void) {
    term();
    while (lookahead == '+' || lookahead == '-') { int t = lookahead; match(t); term(); emit(t); }   /* rest */
}

int main(void) {
    lookahead = lexan();
    while (lookahead != DONE) {
        if (setjmp(on_error)) {                 /* recover: skip to end of line */
            while (lookahead != '\n' && lookahead != DONE) lookahead = lexan();
        } else if (lookahead != '\n') {
            printf("postfix: ");
            expr();
            if (lookahead != '\n' && lookahead != DONE) error("extra input");
            printf("\n");
        }
        if (lookahead == '\n') { lineno++; lookahead = lexan(); }
    }
    return 0;
}
