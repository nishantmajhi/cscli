/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - a hand-written lexical analyzer
 * Scans a C-like source program character by character (no lex) and
 * prints <token, lexeme> pairs: keywords, identifiers, numbers, strings,
 * operators (longest match: <= before <), punctuation; skips comments.
 * Build: gcc -Wall -std=c11 cd_lexical_analyzer.c -o lexer
 * Run:   ./lexer            (uses a built-in sample program)
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>

static const char *keywords[] = { "int", "float", "char", "if", "else", "while",
                                  "for", "return", "void", "do", NULL };
static const char *src =
    "int main() {\n"
    "    /* compute sum */\n"
    "    int i, sum = 0;\n"
    "    float avg = 0.0;\n"
    "    for (i = 1; i <= 10; i++) sum += i; // loop\n"
    "    if (sum != 55 && i >= 2) return -1;\n"
    "    avg = sum / 10.5;\n"
    "    printf(\"avg=%f\", avg); @\n"
    "    return 0;\n"
    "}\n";

static int is_keyword(const char *s) {
    for (int i = 0; keywords[i]; i++)
        if (strcmp(s, keywords[i]) == 0) return 1;
    return 0;
}

int main(void) {
    const char *p = src;
    int line = 1;
    char lexeme[128];
    printf("%-4s %-12s %s\n", "LINE", "TOKEN", "LEXEME");
    while (*p) {
        if (*p == '\n') { line++; p++; continue; }
        if (isspace((unsigned char)*p)) { p++; continue; }
        if (p[0] == '/' && p[1] == '/') { while (*p && *p != '\n') p++; continue; }
        if (p[0] == '/' && p[1] == '*') {                      /* block comment */
            p += 2;
            while (*p && !(p[0] == '*' && p[1] == '/')) { if (*p == '\n') line++; p++; }
            if (*p) p += 2;
            continue;
        }
        int n = 0;
        const char *token;
        if (isalpha((unsigned char)*p) || *p == '_') {          /* identifier / keyword */
            while (isalnum((unsigned char)*p) || *p == '_') lexeme[n++] = *p++;
            lexeme[n] = '\0';
            token = is_keyword(lexeme) ? "KEYWORD" : "IDENTIFIER";
        } else if (isdigit((unsigned char)*p)) {                /* integer or real */
            token = "INTEGER";
            while (isdigit((unsigned char)*p)) lexeme[n++] = *p++;
            if (*p == '.' && isdigit((unsigned char)p[1])) {
                token = "REAL";
                lexeme[n++] = *p++;
                while (isdigit((unsigned char)*p)) lexeme[n++] = *p++;
            }
            lexeme[n] = '\0';
        } else if (*p == '"') {                                 /* string literal */
            lexeme[n++] = *p++;
            while (*p && *p != '"' && *p != '\n' && n < 120) lexeme[n++] = *p++;
            if (*p == '"') lexeme[n++] = *p++;
            lexeme[n] = '\0';
            token = "STRING";
        } else {
            /* two-character operators are tried first (longest match) */
            static const char *two[] = { "<=", ">=", "==", "!=", "&&", "||", "++", "--", "+=", "-=", NULL };
            token = NULL;
            for (int i = 0; two[i]; i++)
                if (strncmp(p, two[i], 2) == 0) { strcpy(lexeme, two[i]); p += 2; token = "OPERATOR"; break; }
            if (!token) {
                lexeme[0] = *p; lexeme[1] = '\0';
                if (strchr("+-*/%<>=!", *p)) token = "OPERATOR";
                else if (strchr("(){}[];,", *p)) token = "PUNCTUATION";
                else token = "ERROR";
                p++;
            }
        }
        printf("%-4d %-12s %s\n", line, token, lexeme);
    }
    return 0;
}
