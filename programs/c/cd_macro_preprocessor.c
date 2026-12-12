/* Course: CSC376 Compiler Design and Construction
 * Unit 1.2: Preprocessor and macros
 * A tiny preprocessor: handles object-like macros (#define PI 3.14),
 * function-like macros with parameters (#define SQR(x) ((x)*(x))),
 * #undef, and #ifdef / #else / #endif, then expands macros in the rest of
 * the text (recursively, as cpp does, without expanding a macro inside its
 * own expansion). Identifiers inside string literals are not expanded.
 * Build: gcc -Wall -std=c11 cd_macro_preprocessor.c -o macro
 * Run:   ./macro        (processes a built-in sample source)
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>

#define MAXM 20
typedef struct { char name[32]; char params[4][16]; int nparams; char body[128]; int funclike; int active; } Macro;
static Macro macros[MAXM];
static int nm = 0;

static Macro *find(const char *name, int len) {
    for (int i = 0; i < nm; i++)
        if (macros[i].active && (int)strlen(macros[i].name) == len && !strncmp(macros[i].name, name, len)) return &macros[i];
    return NULL;
}
static void define(const char *line) {             /* text after "#define " */
    Macro *m = &macros[nm++];
    memset(m, 0, sizeof *m);
    int n = 0;
    while (isalnum((unsigned char)*line) || *line == '_') m->name[n++] = *line++;
    if (*line == '(') {                            /* function-like: no space before '(' */
        m->funclike = 1;
        line++;
        while (*line && *line != ')') {
            while (*line == ' ' || *line == ',') line++;
            int k = 0;
            while (isalnum((unsigned char)*line) || *line == '_') m->params[m->nparams][k++] = *line++;
            m->nparams++;
            while (*line == ' ') line++;
        }
        line++;
    }
    while (*line == ' ') line++;
    snprintf(m->body, sizeof m->body, "%s", line);
    m->active = 1;
}

/* expand text into out (depth guards against runaway recursion) */
static void expand(const char *in, char *out, size_t cap, const Macro *self, int depth) {
    size_t o = 0;
    while (*in && o + 1 < cap) {
        if (*in == '"') {                          /* copy string literal unchanged */
            out[o++] = *in++;
            while (*in && *in != '"' && o + 2 < cap) out[o++] = *in++;
            if (*in) out[o++] = *in++;
            continue;
        }
        if (isalpha((unsigned char)*in) || *in == '_') {
            const char *s = in;
            while (isalnum((unsigned char)*in) || *in == '_') in++;
            Macro *m = find(s, (int)(in - s));
            char repl[512] = "";
            if (m && m != self && depth < 10) {
                if (!m->funclike) {
                    expand(m->body, repl, sizeof repl, m, depth + 1);
                } else if (*in == '(') {
                    char args[4][64] = { "" }; int na = 0, lvl = 0, k = 0;
                    in++;
                    for (; *in && !(*in == ')' && lvl == 0); in++) {   /* split arguments at top-level commas */
                        if (*in == ',' && lvl == 0) { args[na++][k] = 0; k = 0; continue; }
                        if (*in == '(') lvl++;
                        if (*in == ')') lvl--;
                        if (k < 63) args[na][k++] = *in;
                    }
                    args[na++][k] = 0;
                    if (*in) in++;
                    char subst[512] = ""; size_t so = 0;   /* substitute parameters in the body */
                    for (const char *b = m->body; *b && so + 70 < sizeof subst;) {
                        if (isalpha((unsigned char)*b) || *b == '_') {
                            const char *w = b; while (isalnum((unsigned char)*b) || *b == '_') b++;
                            int p, len = (int)(b - w);
                            for (p = 0; p < m->nparams; p++) if ((int)strlen(m->params[p]) == len && !strncmp(m->params[p], w, len)) break;
                            if (p < m->nparams && p < na) so += snprintf(subst + so, sizeof subst - so, "%s", args[p]);
                            else so += snprintf(subst + so, sizeof subst - so, "%.*s", len, w);
                        } else subst[so++] = *b++;
                    }
                    subst[so] = 0;
                    expand(subst, repl, sizeof repl, m, depth + 1);
                } else snprintf(repl, sizeof repl, "%.*s", (int)(in - s), s);
            } else snprintf(repl, sizeof repl, "%.*s", (int)(in - s), s);
            o += snprintf(out + o, cap - o, "%s", repl);
            if (o >= cap) o = cap - 1;
            continue;
        }
        out[o++] = *in++;
    }
    out[o] = 0;
}

int main(void) {
    const char *src[] = {
        "#define PI 3.14159",
        "#define SQR(x) ((x)*(x))",
        "#define AREA(r) (PI * SQR(r))",
        "#define MAX(a, b) ((a) > (b) ? (a) : (b))",
        "#define DEBUG",
        "double area = AREA(radius + 1);",
        "int big = MAX(SQR(i), j);",
        "#ifdef DEBUG",
        "printf(\"PI is %f\\n\", PI);",
        "#else",
        "log_nothing();",
        "#endif",
        "#undef PI",
        "double p = PI;",
        "#ifdef RELEASE",
        "optimize();",
        "#endif",
    };
    int skipping = 0;
    printf("%-44s | %s\n", "Source line", "After preprocessing");
    printf("---------------------------------------------+----------------------------------\n");
    for (size_t i = 0; i < sizeof src / sizeof *src; i++) {
        const char *l = src[i];
        char out[512] = "";
        if (!strncmp(l, "#ifdef ", 7)) skipping = find(l + 7, (int)strlen(l + 7)) == NULL;
        else if (!strcmp(l, "#else")) skipping = !skipping;
        else if (!strcmp(l, "#endif")) skipping = 0;
        else if (skipping) strcpy(out, "(skipped)");
        else if (!strncmp(l, "#define ", 8)) define(l + 8);
        else if (!strncmp(l, "#undef ", 7)) { Macro *m = find(l + 7, (int)strlen(l + 7)); if (m) m->active = 0; }
        else expand(l, out, sizeof out, NULL, 0);
        printf("%-44s | %s\n", l, out);
    }
    return 0;
}
