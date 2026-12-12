/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1 and 3.1: Lexical analyzer for a C subset, with a symbol table
 * Produces the token stream <token, attribute> for a small C subset and
 * installs identifiers in a symbol table (the attribute of an id token is
 * its symbol table index). Prints the token stream and the table.
 * Build: flex cd_c_subset_lexer.l && gcc lex.yy.c -o clexer
 * Run:   ./clexer < program.c    (a sample program is used if stdin is a terminal)
 */
%option noyywrap nounput noinput
%{
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define MAXSYM 100
struct symbol { char name[32]; int first_line; int uses; };
struct symbol table[MAXSYM];
int nsym = 0, line = 1, ntokens = 0;

int install_id(const char *name) {           /* returns the table index */
    for (int i = 0; i < nsym; i++)
        if (strcmp(table[i].name, name) == 0) { table[i].uses++; return i; }
    if (nsym == MAXSYM) { fprintf(stderr, "symbol table full\n"); return -1; }
    strncpy(table[nsym].name, name, 31);
    table[nsym].first_line = line;
    table[nsym].uses = 1;
    return nsym++;
}
void tok(const char *name, const char *attr) {
    printf("%3d  <%s, %s>\n", line, name, attr);
    ntokens++;
}
%}

ID      [A-Za-z_][A-Za-z0-9_]*
NUM     [0-9]+("."[0-9]+)?([eE][+-]?[0-9]+)?

%%
"#include"[ \t]*"<"[^>\n]*">"  { tok("PREPROCESSOR", yytext); }
"/*"([^*]|\*+[^*/])*\*+"/"      { for (char *p = yytext; *p; p++) if (*p == '\n') line++; }
"//".*                          { }
"int"|"float"|"char"|"void"     { tok("TYPE", yytext); }
"if"                            { tok("IF", "-"); }
"else"                          { tok("ELSE", "-"); }
"while"                         { tok("WHILE", "-"); }
"for"                           { tok("FOR", "-"); }
"return"                        { tok("RETURN", "-"); }
{ID}                            { char a[16]; sprintf(a, "%d", install_id(yytext)); tok("ID", a); }
{NUM}                           { tok("NUM", yytext); }
\"([^"\\\n]|\\.)*\"             { tok("STRING", yytext); }
\'([^'\\\n]|\\.)\'              { tok("CHAR", yytext); }
"<="                            { tok("RELOP", "LE"); }
">="                            { tok("RELOP", "GE"); }
"=="                            { tok("RELOP", "EQ"); }
"!="                            { tok("RELOP", "NE"); }
"<"                             { tok("RELOP", "LT"); }
">"                             { tok("RELOP", "GT"); }
"="                             { tok("ASSIGN", "="); }
"+"|"-"|"*"|"/"|"%"             { tok("ARITHOP", yytext); }
"&&"|"||"|"!"                   { tok("LOGOP", yytext); }
"++"|"--"                       { tok("INCDEC", yytext); }
[(){};,\[\]]                    { tok("PUNCT", yytext); }
\n                              { line++; }
[ \t\r]+                        { }
.                               { fprintf(stderr, "line %d: lexical error at '%s'\n", line, yytext); }
%%

static const char *sample =
    "#include <stdio.h>\n"
    "/* sum of first n numbers */\n"
    "int main() {\n"
    "    int n = 10, sum = 0, i;\n"
    "    for (i = 1; i <= n; i++)\n"
    "        sum = sum + i;   // accumulate\n"
    "    if (sum != 55) return 1;\n"
    "    printf(\"%d\\n\", sum);\n"
    "    return 0;\n"
    "}\n";

int main(void) {
    if (isatty(0)) {                 /* no file given: lex the sample */
        printf("(no input redirected; using built-in sample program)\n%s\n", sample);
        yy_scan_string(sample);
    }
    printf("LINE <TOKEN, ATTRIBUTE>\n");
    yylex();
    printf("\nTotal tokens: %d\n\nSYMBOL TABLE\nIndex  Name        First line  Uses\n", ntokens);
    for (int i = 0; i < nsym; i++)
        printf("%5d  %-10s  %10d  %4d\n", i, table[i].name, table[i].first_line, table[i].uses);
    return 0;
}
