/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Error detection: simple and 2-D parity
 * Even parity per byte detects any odd number of bit errors. Two-
 * dimensional parity (row + column parity) can also locate and correct a
 * single-bit error.
 * Build: gcc -Wall -Wextra -std=c11 cn_parity_check.c -o cn_parity_check
 * Run:   ./cn_parity_check
 */
#include <stdio.h>

#define ROWS 4
#define COLS 7

static int parity(const int *bits, int n, int step) {
    int p = 0;
    for (int i = 0; i < n; i++) p ^= bits[i * step];
    return p;
}

static void show(int b[ROWS + 1][COLS + 1]) {
    for (int r = 0; r <= ROWS; r++) {
        printf("  ");
        for (int c = 0; c <= COLS; c++) printf("%d%s", b[r][c], c == COLS - 1 ? " | " : " ");
        printf("%s\n", r == ROWS - 1 ? "\n  ---------------------" : "");
    }
}

int main(void) {
    /* four 7-bit ASCII characters: 'N','E','T','S' */
    const char *word = "NETS";
    int b[ROWS + 1][COLS + 1] = {{0}};
    for (int r = 0; r < ROWS; r++)
        for (int c = 0; c < COLS; c++)
            b[r][c] = (word[r] >> (COLS - 1 - c)) & 1;

    /* row parity (last column) and column parity (last row) */
    for (int r = 0; r < ROWS; r++) b[r][COLS] = parity(b[r], COLS, 1);
    for (int c = 0; c <= COLS; c++) b[ROWS][c] = parity(&b[0][c], ROWS, COLS + 1);

    printf("Sender block for \"%s\" (even parity; last column/row = parity):\n", word);
    show(b);

    b[2][4] ^= 1;   /* single-bit error */
    printf("\nReceived block with one bit flipped:\n");
    show(b);

    int bad_row = -1, bad_col = -1;
    for (int r = 0; r < ROWS; r++)
        if (parity(b[r], COLS + 1, 1)) bad_row = r;
    for (int c = 0; c < COLS; c++)
        if (parity(&b[0][c], ROWS + 1, COLS + 1)) bad_col = c;
    if (bad_row >= 0 && bad_col >= 0) {
        printf("\nRow %d and column %d fail -> error at (%d,%d), corrected.\n",
               bad_row, bad_col, bad_row, bad_col);
        b[bad_row][bad_col] ^= 1;
    }

    b[0][0] ^= 1; b[0][1] ^= 1;  /* two errors in the same row */
    printf("Two errors in one row: row parity %s, but column checks still catch it.\n",
           parity(b[0], COLS + 1, 1) ? "fails" : "passes");
    return 0;
}
