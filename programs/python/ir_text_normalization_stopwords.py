# Course: CSC413 Information Retrieval
# Unit 2: Text normalization, case folding and stop-word removal
# Normalises tokens (case folding, accents, punctuation in acronyms,
# equivalence classes like U.S.A -> usa) and removes stop words; shows how
# much of the collection the stop words account for.
# Run: python3 ir_text_normalization_stopwords.py

import re
import unicodedata
from collections import Counter

STOP_WORDS = set("""a an and are as at be by for from has he in is it its of on
that the to was were will with this these those or not but they their which
we you i our can into than then there been have had do does""".split())

DOCS = [
    "The U.S.A. and the UK signed the trade agreement in Washington.",
    "A naïve user searched for résumé templates; the café was closed.",
    "Anti-virus software is NOT the same as antivirus firewalls.",
    "The windows of the Windows laptop were cleaned by the cleaner.",
]


def strip_accents(s):
    return "".join(c for c in unicodedata.normalize("NFD", s)
                   if unicodedata.category(c) != "Mn")


def normalize(token):
    t = strip_accents(token).lower()          # case folding + accent removal
    t = t.replace(".", "")                    # U.S.A. -> usa
    t = t.replace("-", "")                    # anti-virus -> antivirus
    return t


def tokens(text):
    return re.findall(r"(?:[A-Za-z]\.){2,}|[\w-]+", text)


if __name__ == "__main__":
    all_tokens = Counter()
    for d in DOCS:
        raw = tokens(d)
        norm = [normalize(t) for t in raw]
        kept = [t for t in norm if t not in STOP_WORDS]
        all_tokens.update(norm)
        print("Document :", d)
        print("  tokens :", raw)
        print("  normal :", norm)
        print("  index  :", kept)
    total = sum(all_tokens.values())
    stop = sum(n for w, n in all_tokens.items() if w in STOP_WORDS)
    print(f"\nStop words are {stop}/{total} = {stop / total:.0%} of all tokens.")
    print("Note: case folding merges 'Windows' (OS) with 'windows' -- a"
          " precision loss; 'NOT' is lost too, which hurts Boolean queries.")
