# Course: CSC413 Information Retrieval
# Unit 11: Boyer-Moore family - Boyer-Moore (bad character + good suffix)
# and Boyer-Moore-Horspool. Compares the pattern right to left and skips
# ahead using precomputed shift tables, so long patterns are found while
# looking at only a fraction of the text.
# Run: python3 ir_boyer_moore.py [pattern] [text]   (default: built-in example)

import sys


def bad_character(p):
    return {c: i for i, c in enumerate(p)}          # last occurrence of each char


def good_suffix(p):
    """shift[j]: how far to move when the mismatch happens at position j-1."""
    m = len(p)
    shift, border = [0] * (m + 1), [0] * (m + 1)
    i, j = m, m + 1
    border[i] = j
    while i > 0:                                    # case 1: matched suffix occurs elsewhere
        while j <= m and p[i - 1] != p[j - 1]:
            if shift[j] == 0:
                shift[j] = j - i
            j = border[j]
        i, j = i - 1, j - 1
        border[i] = j
    j = border[0]
    for i in range(m + 1):                          # case 2: a prefix matches part of suffix
        if shift[i] == 0:
            shift[i] = j
        if i == j:
            j = border[j]
    return shift


def boyer_moore(text, p):
    bc, gs, hits, comps = bad_character(p), good_suffix(p), [], 0
    s, m = 0, len(p)
    while s <= len(text) - m:
        j = m - 1
        while j >= 0:
            comps += 1
            if p[j] != text[s + j]:
                break
            j -= 1
        if j < 0:
            hits.append(s)
            s += gs[0]
        else:
            s += max(gs[j + 1], j - bc.get(text[s + j], -1))
    return hits, comps


def horspool(text, p):
    m = len(p)
    table = {c: m - 1 - i for i, c in enumerate(p[:-1])}
    hits, comps, s = [], 0, 0
    while s <= len(text) - m:
        j = m - 1
        while j >= 0:
            comps += 1
            if p[j] != text[s + j]:
                break
            j -= 1
        if j < 0:
            hits.append(s)
        s += table.get(text[s + m - 1], m)
    return hits, comps


if __name__ == "__main__":
    p = sys.argv[1] if len(sys.argv) > 1 else "information"
    text = sys.argv[2] if len(sys.argv) > 2 else (
        "retrieval of information from large collections needs indexes; information "
        "retrieval systems rank information by relevance to the information need")
    print(f"Pattern {p!r} in a text of {len(text)} characters")
    print("Bad-character table:", bad_character(p))
    print("Good-suffix shifts :", good_suffix(p))
    for name, f in (("Boyer-Moore", boyer_moore), ("Horspool", horspool)):
        hits, comps = f(text, p)
        print(f"{name:12} matches at {hits}, {comps} comparisons"
              f" ({comps / len(text):.2f} per text character)")
    check = [i for i in range(len(text)) if text.startswith(p, i)]
    print("Check with str.startswith:", check)
