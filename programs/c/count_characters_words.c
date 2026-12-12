/* Course: CSC115 C Programming
 * Unit 6: Arrays - Character Array and Strings
 * Counts vowels, consonants, digits, spaces, words and lines in a text,
 * and the frequency of each letter.
 * Build: gcc -Wall -Wextra -std=c11 count_characters_words.c -o count_characters_words
 * Run:   ./count_characters_words        (no input; uses a sample text)
 */
#include <stdio.h>
#include <ctype.h>

int main(void) {
    const char text[] = "C was developed by Dennis Ritchie in 1972\n"
                        "at Bell Labs, for the UNIX system.\n";
    int vowels = 0, consonants = 0, digits = 0, spaces = 0, words = 0, lines = 0;
    int freq[26] = {0}, inWord = 0;

    for (int i = 0; text[i] != '\0'; i++) {
        char c = text[i];
        if (isalpha((unsigned char)c)) {
            char l = (char)tolower((unsigned char)c);
            freq[l - 'a']++;
            if (l == 'a' || l == 'e' || l == 'i' || l == 'o' || l == 'u') vowels++;
            else consonants++;
        } else if (isdigit((unsigned char)c)) {
            digits++;
        }
        if (c == ' ') spaces++;
        if (c == '\n') lines++;
        if (isspace((unsigned char)c)) inWord = 0;
        else if (!inWord) { inWord = 1; words++; }  /* start of a new word */
    }
    printf("Text:\n%s\n", text);
    printf("Vowels=%d Consonants=%d Digits=%d Spaces=%d Words=%d Lines=%d\n",
           vowels, consonants, digits, spaces, words, lines);
    printf("Letter frequency:\n");
    for (int i = 0; i < 26; i++)
        if (freq[i]) printf("  %c:%d", 'a' + i, freq[i]);
    printf("\n");
    return 0;
}
