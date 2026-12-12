# Course: CSC413 Information Retrieval
# Unit 2: Word stemming - the Porter stemming algorithm (full implementation)
# Implements all steps of M.F. Porter's 1980 algorithm (1a, 1b, 1c, 2, 3,
# 4, 5a, 5b) using the measure m of [C](VC)^m[V], and checks it against
# examples from Porter's paper.
# Run: python3 ir_porter_stemmer.py [word ...]   (default: built-in test words)

import sys


class PorterStemmer:
    def is_cons(self, w, i):
        c = w[i]
        if c in "aeiou":
            return False
        if c == "y":
            return i == 0 or not self.is_cons(w, i - 1)
        return True

    def measure(self, stem):
        """m in [C](VC)^m[V]: number of VC sequences."""
        forms = "".join("c" if self.is_cons(stem, i) else "v" for i in range(len(stem)))
        collapsed = ""                      # e.g. "cvvcc" -> "cvc"
        for f in forms:
            if not collapsed or collapsed[-1] != f:
                collapsed += f
        return collapsed.count("vc")

    def has_vowel(self, stem):
        return any(not self.is_cons(stem, i) for i in range(len(stem)))

    def ends_double_cons(self, w):
        return len(w) >= 2 and w[-1] == w[-2] and self.is_cons(w, len(w) - 1)

    def cvc(self, w):
        """*o: stem ends cvc where the last c is not w, x or y."""
        return (len(w) >= 3 and self.is_cons(w, len(w) - 3)
                and not self.is_cons(w, len(w) - 2) and self.is_cons(w, len(w) - 1)
                and w[-1] not in "wxy")

    def replace(self, w, suffix, repl, min_m):
        """If w ends with suffix and m(stem) > min_m, replace. Returns (word, matched)."""
        if w.endswith(suffix):
            stem = w[:len(w) - len(suffix)]
            if self.measure(stem) > min_m:
                return stem + repl, True
            return w, True
        return w, False

    def step1a(self, w):
        for suf, rep in (("sses", "ss"), ("ies", "i"), ("ss", "ss"), ("s", "")):
            if w.endswith(suf):
                return w[:len(w) - len(suf)] + rep
        return w

    def step1b(self, w):
        if w.endswith("eed"):
            stem = w[:-3]
            return stem + "ee" if self.measure(stem) > 0 else w
        for suf in ("ed", "ing"):
            if w.endswith(suf) and self.has_vowel(w[:-len(suf)]):
                w = w[:-len(suf)]
                if w.endswith(("at", "bl", "iz")):
                    return w + "e"
                if self.ends_double_cons(w) and w[-1] not in "lsz":
                    return w[:-1]
                if self.measure(w) == 1 and self.cvc(w):
                    return w + "e"
                return w
        return w

    def step1c(self, w):
        if w.endswith("y") and self.has_vowel(w[:-1]):
            return w[:-1] + "i"
        return w

    STEP2 = [("ational", "ate"), ("tional", "tion"), ("enci", "ence"), ("anci", "ance"),
             ("izer", "ize"), ("abli", "able"), ("alli", "al"), ("entli", "ent"),
             ("eli", "e"), ("ousli", "ous"), ("ization", "ize"), ("ation", "ate"),
             ("ator", "ate"), ("alism", "al"), ("iveness", "ive"), ("fulness", "ful"),
             ("ousness", "ous"), ("aliti", "al"), ("iviti", "ive"), ("biliti", "ble")]
    STEP3 = [("icate", "ic"), ("ative", ""), ("alize", "al"), ("iciti", "ic"),
             ("ical", "ic"), ("ful", ""), ("ness", "")]
    STEP4 = ["al", "ance", "ence", "er", "ic", "able", "ible", "ant", "ement",
             "ment", "ent", "ion", "ou", "ism", "ate", "iti", "ous", "ive", "ize"]

    def suffix_rules(self, w, rules, min_m):
        # Use the longest matching suffix only
        for suf, rep in sorted(rules, key=lambda r: -len(r[0])):
            if w.endswith(suf):
                return self.replace(w, suf, rep, min_m)[0]
        return w

    def step4(self, w):
        for suf in sorted(self.STEP4, key=len, reverse=True):
            if w.endswith(suf):
                stem = w[:len(w) - len(suf)]
                if self.measure(stem) > 1:
                    if suf == "ion" and not stem.endswith(("s", "t")):
                        return w
                    return stem
                return w
        return w

    def step5(self, w):
        if w.endswith("e"):
            stem = w[:-1]
            m = self.measure(stem)
            if m > 1 or (m == 1 and not self.cvc(stem)):
                w = stem
        if self.measure(w) > 1 and self.ends_double_cons(w) and w.endswith("l"):
            w = w[:-1]
        return w

    def stem(self, word):
        w = word.lower()
        if len(w) <= 2:
            return w
        w = self.step1a(w)
        w = self.step1b(w)
        w = self.step1c(w)
        w = self.suffix_rules(w, self.STEP2, 0)
        w = self.suffix_rules(w, self.STEP3, 0)
        w = self.step4(w)
        return self.step5(w)


TESTS = {"caresses": "caress", "ponies": "poni", "ties": "ti", "caress": "caress",
         "cats": "cat", "feed": "feed", "agreed": "agre", "plastered": "plaster",
         "bled": "bled", "motoring": "motor", "sing": "sing", "conflated": "conflat",
         "troubled": "troubl", "sized": "size", "hopping": "hop", "tanned": "tan",
         "falling": "fall", "hissing": "hiss", "fizzed": "fizz", "failing": "fail",
         "filing": "file", "happy": "happi", "sky": "sky", "relational": "relat",
         "conditional": "condit", "rational": "ration", "valenci": "valenc",
         "digitizer": "digit", "conformabli": "conform", "radicalli": "radic",
         "differentli": "differ", "vileli": "vile", "analogousli": "analog",
         "vietnamization": "vietnam", "predication": "predic", "operator": "oper",
         "feudalism": "feudal", "decisiveness": "decis", "hopefulness": "hope",
         "callousness": "callous", "formaliti": "formal", "sensitiviti": "sensit",
         "sensibiliti": "sensibl", "triplicate": "triplic", "formative": "form",
         "formalize": "formal", "electriciti": "electr", "electrical": "electr",
         "hopeful": "hope", "goodness": "good", "revival": "reviv",
         "allowance": "allow", "inference": "infer", "airliner": "airlin",
         "gyroscopic": "gyroscop", "adjustable": "adjust", "defensible": "defens",
         "irritant": "irrit", "replacement": "replac", "adjustment": "adjust",
         "dependent": "depend", "adoption": "adopt", "homologou": "homolog",
         "communism": "commun", "activate": "activ", "angulariti": "angular",
         "homologous": "homolog", "effective": "effect", "bowdlerize": "bowdler",
         "probate": "probat", "rate": "rate", "cease": "ceas",
         "controll": "control", "roll": "roll", "generalizations": "gener",
         "oscillators": "oscil", "retrieval": "retriev"}

if __name__ == "__main__":
    ps = PorterStemmer()
    if len(sys.argv) > 1:
        for word in sys.argv[1:]:
            print(f"{word:20} -> {ps.stem(word)}")
    else:
        ok = 0
        for word, want in TESTS.items():
            got = ps.stem(word)
            ok += got == want
            if got != want:
                print(f"MISMATCH {word}: got {got}, expected {want}")
        print(f"Porter's examples: {ok}/{len(TESTS)} correct")
        for word in ("connection", "connected", "connecting", "connections",
                     "information", "retrieval", "nationalization", "running"):
            print(f"  {word:16} -> {ps.stem(word)}")
