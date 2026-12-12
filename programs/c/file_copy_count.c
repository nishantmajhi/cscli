/* Course: CSC115 C Programming
 * Unit 10: File Handling in C - character I/O on files
 * Copies one file to another with fgetc/fputc, counting characters,
 * words and lines, and uses fgets/fputs to number the lines.
 * Build: gcc -Wall -Wextra -std=c11 file_copy_count.c -o file_copy_count
 * Run:   ./file_copy_count        (creates source.txt and copy.txt)
 */
#include <stdio.h>
#include <ctype.h>

int main(void) {
    FILE *src = fopen("source.txt", "w");
    if (src == NULL) { perror("source.txt"); return 1; }
    fputs("File handling in C\nuses FILE pointers,\nfopen and fclose.\n", src);
    fclose(src);

    src = fopen("source.txt", "r");
    FILE *dst = fopen("copy.txt", "w");
    if (src == NULL || dst == NULL) { perror("fopen"); return 1; }

    int ch, chars = 0, words = 0, lines = 0, inWord = 0;
    while ((ch = fgetc(src)) != EOF) {    /* read until end of file */
        fputc(ch, dst);
        chars++;
        if (ch == '\n') lines++;
        if (isspace(ch)) inWord = 0;
        else if (!inWord) { inWord = 1; words++; }
    }
    fclose(src);
    fclose(dst);
    printf("Copied source.txt -> copy.txt\n");
    printf("Characters=%d Words=%d Lines=%d\n", chars, words, lines);

    FILE *cp = fopen("copy.txt", "r");
    if (cp == NULL) { perror("copy.txt"); return 1; }
    char line[100];
    int n = 1;
    printf("Contents of copy.txt:\n");
    while (fgets(line, sizeof line, cp) != NULL)   /* read line by line */
        printf("%2d: %s", n++, line);
    fclose(cp);
    return 0;
}
