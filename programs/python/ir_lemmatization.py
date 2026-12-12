# Course: CSC413 Information Retrieval
# Unit 2: Morphological analysis and lemmatization (vs stemming)
# A small dictionary-plus-rules lemmatizer: irregular forms come from an
# exception table, regular inflections are undone with POS-specific rules
# and checked against a lexicon. Compared with crude suffix stripping.
# Run: python3 ir_lemmatization.py

LEXICON = {"study", "run", "be", "good", "mouse", "child", "go", "city", "box",
           "make", "stop", "happy", "write", "university", "student", "retrieve",
           "index", "search", "engine", "document", "carry", "big", "fly", "see"}

EXCEPTIONS = {"was": "be", "were": "be", "is": "be", "are": "be", "been": "be",
              "better": "good", "best": "good", "mice": "mouse", "children": "child",
              "went": "go", "gone": "go", "ran": "run", "wrote": "write",
              "written": "write", "saw": "see", "seen": "see", "indices": "index"}

# (suffix, replacement) tried in order; result must be in the lexicon
RULES = {
    "noun": [("ies", "y"), ("xes", "x"), ("ses", "s"), ("s", "")],
    "verb": [("ies", "y"), ("ied", "y"), ("ing", ""), ("ing", "e"), ("ed", ""),
             ("ed", "e"), ("es", ""), ("s", "")],
    "adj": [("ier", "y"), ("iest", "y"), ("er", ""), ("est", "")],
}


def lemmatize(word, pos=None):
    w = word.lower()
    if w in EXCEPTIONS:
        return EXCEPTIONS[w]
    if w in LEXICON:
        return w
    for p in ([pos] if pos else RULES):
        for suf, rep in RULES[p]:
            if w.endswith(suf):
                cand = w[:-len(suf)] + rep
                if cand in LEXICON:
                    return cand
                # undo consonant doubling: stopped -> stopp -> stop
                if len(cand) > 2 and cand[-1] == cand[-2] and cand[:-1] in LEXICON:
                    return cand[:-1]
    return w


def crude_stem(word):
    w = word.lower()
    for suf in ("ies", "ing", "ed", "es", "s", "er", "est"):
        if w.endswith(suf) and len(w) - len(suf) >= 3:
            return w[:-len(suf)]
    return w


if __name__ == "__main__":
    words = [("studies", "verb"), ("studying", "verb"), ("was", None), ("better", None),
             ("mice", None), ("children", None), ("running", "verb"), ("ran", None),
             ("cities", "noun"), ("boxes", "noun"), ("making", "verb"),
             ("stopped", "verb"), ("happier", "adj"), ("universities", "noun"),
             ("retrieved", "verb"), ("indices", None), ("carried", "verb"),
             ("biggest", "adj"), ("flies", "noun")]
    print(f"{'word':14}{'POS':7}{'lemma':12}{'crude stem':12}")
    for w, pos in words:
        print(f"{w:14}{pos or '-':7}{lemmatize(w, pos):12}{crude_stem(w):12}")
    print("\nLemmas are real dictionary words; stems need not be (studi, happi).")
