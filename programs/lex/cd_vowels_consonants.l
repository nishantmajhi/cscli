/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Lexical Analysis - character classes in lex
 * Counts vowels, consonants, digits and other characters, and also counts
 * words that start with a vowel, showing how longest match chooses a rule.
 * Build: flex cd_vowels_consonants.l && gcc lex.yy.c -o vowels
 * Run:   echo "Compiler Design is fun in 2024" | ./vowels
 */
%option noyywrap nounput noinput
%{
#include <stdio.h>
#include <ctype.h>
#include <string.h>
int vowels = 0, consonants = 0, digits = 0, others = 0, vowel_words = 0;
static void count(const char *s) {
    for (; *s; s++) {
        if (strchr("aeiouAEIOU", *s)) vowels++;
        else if (isalpha((unsigned char)*s)) consonants++;
        else if (isdigit((unsigned char)*s)) digits++;
    }
}
%}

%%
[aeiouAEIOU][A-Za-z]*   { vowel_words++; count(yytext); /* longest match: whole word */ }
[A-Za-z]+               { count(yytext); }
[0-9]                   { digits++; }
[ \t\n]                 { }
.                       { others++; }
%%

int main(void) {
    yylex();
    printf("Vowels                 : %d\n", vowels);
    printf("Consonants             : %d\n", consonants);
    printf("Digits                 : %d\n", digits);
    printf("Other symbols          : %d\n", others);
    printf("Words starting w/ vowel: %d\n", vowel_words);
    return 0;
}
