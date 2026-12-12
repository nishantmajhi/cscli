/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Input Buffer - buffer pairs with sentinels
 * Implements the two-buffer scheme: each half holds N characters followed
 * by a sentinel (here '\0' standing for eof). lexemeBegin and forward
 * pointers move through the buffer; when forward hits a sentinel the other
 * half is reloaded. Words are extracted as lexemes to show it working.
 * Build: gcc -Wall -std=c11 cd_input_buffering_sentinel.c -o buffer
 * Run:   ./buffer      (reads a built-in text through a small 8-char buffer)
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>

#define N 8                       /* size of each buffer half (tiny to force reloads) */
#define SENTINEL '\0'

static const char *input = "position = initial + rate * 60 ; total = total + 1";
static size_t input_pos = 0;
static char buf[2 * N + 2];       /* [half 1][sentinel][half 2][sentinel] */
static char *forward;
static int reloads = 0;

static void load(char *half) {    /* fill one half from the "file" */
    size_t n = strlen(input + input_pos);
    if (n > N) n = N;
    memcpy(half, input + input_pos, n);
    input_pos += n;
    half[n] = SENTINEL;           /* sentinel after the data (eof if n < N) */
    reloads++;
}

/* advance forward by one character, handling the sentinels */
static int next_char(void) {
    char c = *forward++;
    if (c != SENTINEL) return (unsigned char)c;
    if (forward == buf + N + 1) {                 /* end of first half */
        load(buf + N + 1);
        printf("   [sentinel at end of half 1: reloaded half 2]\n");
    } else if (forward == buf + 2 * N + 2) {      /* end of second half */
        load(buf);
        forward = buf;
        printf("   [sentinel at end of half 2: reloaded half 1]\n");
    } else {
        return EOF;                               /* sentinel inside a half: real eof */
    }
    c = *forward++;
    return c == SENTINEL ? EOF : (unsigned char)c;
}

int main(void) {
    load(buf);
    buf[2 * N + 1] = SENTINEL;
    forward = buf;
    char lexeme[64];
    int n = 0, c;
    printf("Input: \"%s\"\nBuffer halves of %d characters\n\n", input, N);
    while ((c = next_char()) != EOF) {
        if (isspace(c)) {
            if (n) { lexeme[n] = '\0'; printf("lexeme: %s\n", lexeme); n = 0; }
        } else if (n < 63) {
            lexeme[n++] = (char)c;               /* lexemeBegin..forward */
        }
    }
    if (n) { lexeme[n] = '\0'; printf("lexeme: %s\n", lexeme); }
    printf("\nBuffer loads: %d. Only ONE test per character is needed\n"
           "(c == sentinel), instead of a separate end-of-buffer check.\n", reloads);
    return 0;
}
