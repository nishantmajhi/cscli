# Course: CSC413 Information Retrieval
# Unit 11: Efficient string searching - the Knuth-Morris-Pratt algorithm
# Builds the failure (longest proper prefix-suffix) table of the pattern
# and scans the text without ever moving backwards: O(n + m). Counts
# character comparisons against the naive O(nm) search.
# Run: python3 ir_kmp_search.py [pattern] [text]   (default: built-in example)

import sys


def failure_table(p):
    f = [0] * len(p)
    k = 0
    for i in range(1, len(p)):
        while k and p[i] != p[k]:
            k = f[k - 1]
        if p[i] == p[k]:
            k += 1
        f[i] = k
    return f


def kmp_search(text, p):
    f, k, hits, comps = failure_table(p), 0, [], 0
    for i, c in enumerate(text):
        while True:
            comps += 1
            if c == p[k]:
                k += 1
                break
            if k == 0:
                break
            k = f[k - 1]                    # shift pattern, keep matched prefix
        if k == len(p):
            hits.append(i - len(p) + 1)
            k = f[k - 1]
    return hits, comps


def naive_search(text, p):
    hits, comps = [], 0
    for s in range(len(text) - len(p) + 1):
        for j in range(len(p)):
            comps += 1
            if text[s + j] != p[j]:
                break
        else:
            hits.append(s)
    return hits, comps


if __name__ == "__main__":
    p = sys.argv[1] if len(sys.argv) > 1 else "abababca"
    text = sys.argv[2] if len(sys.argv) > 2 else "abababababcaababababcaxababca"
    print("Pattern:", p)
    print("Failure table:", failure_table(p))
    for name, f in (("KMP", kmp_search), ("naive", naive_search)):
        hits, comps = f(text, p)
        print(f"{name:6} matches at {hits}, {comps} character comparisons")
    worst_t, worst_p = "a" * 2000 + "b", "a" * 50 + "b"
    print("Worst case for naive search (a^2000 b, pattern a^50 b):")
    for name, f in (("KMP", kmp_search), ("naive", naive_search)):
        print(f"   {name:6} {f(worst_t, worst_p)[1]} comparisons")
