/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Recognition of tokens - transition diagrams
 * Codes the classic transition diagrams for relop (<, <=, <>, =, >, >=),
 * identifiers and unsigned numbers (digits, fraction, exponent) as
 * switch-on-state functions, including the "retract" of one character
 * on states marked with *.
 * Build: gcc -Wall -std=c11 cd_transition_diagram_tokens.c -o diagrams
 * Run:   ./diagrams
 */
#include <stdio.h>
#include <ctype.h>
#include <string.h>

static const char *in;     /* input pointer (forward) */
static int pos;

static int nextc(void) { return in[pos] ? in[pos++] : (pos++, '\0'); }
static void retract(void) { pos--; }

/* relop diagram: states 0..8 as in the dragon book */
static const char *relop(void) {
    int state = 0, c;
    for (;;) {
        c = nextc();
        switch (state) {
        case 0:
            if (c == '<') state = 1;
            else if (c == '=') return "EQ";            /* state 5 */
            else if (c == '>') state = 6;
            else { retract(); return NULL; }
            break;
        case 1:
            if (c == '=') return "LE";                 /* state 2 */
            if (c == '>') return "NE";                 /* state 3 */
            retract(); return "LT";                    /* state 4* */
        case 6:
            if (c == '=') return "GE";                 /* state 7 */
            retract(); return "GT";                    /* state 8* */
        }
    }
}

static int identifier(void) {                          /* letter (letter|digit)* */
    int c = nextc();
    if (!isalpha(c)) { retract(); return 0; }
    while (isalnum(c = nextc())) ;
    retract();                                         /* * : give back the other char */
    return 1;
}

/* unsigned number: digit+ (. digit+)? (E (+|-)? digit+)? */
static int number(void) {
    int state = 12, c, accept = 0, accept_pos = pos;
    for (;;) {
        c = nextc();
        switch (state) {
        case 12: if (isdigit(c)) state = 13; else { retract(); return 0; } break;
        case 13: accept = 1; accept_pos = pos - 1;
                 if (isdigit(c)) ; else if (c == '.') state = 14; else if (c == 'E' || c == 'e') state = 16;
                 else { pos = accept_pos; return accept; } break;
        case 14: if (isdigit(c)) state = 15; else { pos = accept_pos; return accept; } break;
        case 15: accept_pos = pos - 1;
                 if (isdigit(c)) ; else if (c == 'E' || c == 'e') state = 16;
                 else { pos = accept_pos; return 1; } break;
        case 16: if (c == '+' || c == '-') state = 17; else if (isdigit(c)) state = 18;
                 else { pos = accept_pos; return 1; } break;
        case 17: if (isdigit(c)) state = 18; else { pos = accept_pos; return 1; } break;
        case 18: if (!isdigit(c)) { retract(); return 1; } break;
        }
    }
}

int main(void) {
    const char *text = "if count1 <= 100 then x <> 3.14E-2 else y>=7.5 z<w a=b 12.e5";
    in = text; pos = 0;
    printf("Input: %s\n\n", text);
    while (in[pos]) {
        if (isspace((unsigned char)in[pos])) { pos++; continue; }
        int start = pos;
        const char *r;
        char lex[64];
        if (identifier()) {
            snprintf(lex, sizeof lex, "%.*s", pos - start, in + start);
            printf("%-10s ID\n", lex);
        } else if (number()) {
            snprintf(lex, sizeof lex, "%.*s", pos - start, in + start);
            printf("%-10s NUMBER\n", lex);
        } else if ((r = relop()) != NULL) {
            snprintf(lex, sizeof lex, "%.*s", pos - start, in + start);
            printf("%-10s RELOP(%s)\n", lex, r);
        } else {
            printf("%-10c (no diagram matches)\n", in[pos++]);
        }
    }
    return 0;
}
