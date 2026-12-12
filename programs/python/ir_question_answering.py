# Course: CSC413 Information Retrieval
# Unit 10: Question answering - question processing, paragraph retrieval,
# answer processing. Classifies the question (WHO/WHEN/WHERE/HOW MANY),
# turns it into a keyword query, retrieves the best paragraph by term
# overlap, then extracts the answer span of the expected type.
# Run: python3 ir_question_answering.py ["question"]   (default: sample questions)

import re
import sys

PARAGRAPHS = [
    "Mount Everest is the highest mountain on Earth at 8848 metres. It lies in the "
    "Mahalangur range on the border of Nepal and China.",
    "Tenzing Norgay and Edmund Hillary made the first ascent of Everest in 1953.",
    "Tribhuvan University was established in 1959 and is located in Kirtipur.",
    "Nepal has 77 districts and 7 provinces. Kathmandu is the capital of Nepal.",
    "Lumbini, the birthplace of Gautama Buddha, is located in Rupandehi district.",
]
STOP = {"the", "is", "was", "of", "in", "a", "an", "who", "when", "where", "what",
        "how", "many", "did", "does", "which", "on", "and", "made"}

ANSWER_TYPES = [
    (r"^who\b", "PERSON", r"\b[A-Z][a-z]+ [A-Z][a-z]+(?: and [A-Z][a-z]+ [A-Z][a-z]+)?"),
    (r"^when\b|what year", "DATE", r"\b1[0-9]{3}\b|\b20[0-9]{2}\b"),
    (r"^where\b", "LOCATION", r"\b(?:in|on|at) (?:the )?([A-Z][a-z]+(?: [a-z]+ [A-Z][a-z]+| [A-Z][a-z]+)*)"),
    (r"^how many|^how high|^how tall", "NUMBER", r"\b\d+(?: metres)?\b"),
]


def process_question(q):
    for pat, atype, ans in ANSWER_TYPES:
        if re.search(pat, q.lower()):
            break
    else:
        atype, ans = "OTHER", r".+"
    keywords = [w for w in re.findall(r"[a-z0-9]+", q.lower()) if w not in STOP]
    return atype, ans, keywords


def stem(w):
    return w[:5]                                 # crude prefix stem for matching


def retrieve(keywords):
    ks = {stem(k) for k in keywords}
    scored = [(len(ks & {stem(w) for w in re.findall(r"[a-z0-9]+", p.lower())}), i)
              for i, p in enumerate(PARAGRAPHS)]
    return max(scored)


def answer(q):
    atype, pat, kws = process_question(q)
    score, i = retrieve(kws)
    cands = [m.group(1) if m.groups() else m.group() for m in re.finditer(pat, PARAGRAPHS[i])]
    # drop candidates that just repeat the question words
    cands = [c for c in cands if not set(c.lower().split()) <= set(kws)]
    return atype, kws, i, (cands[0] if cands else "no answer found")


if __name__ == "__main__":
    qs = [" ".join(sys.argv[1:])] if len(sys.argv) > 1 else [
        "Who made the first ascent of Everest?", "When was Tribhuvan University established?",
        "Where is Lumbini located?", "How many districts does Nepal have?",
        "How high is Mount Everest?"]
    for q in qs:
        atype, kws, i, a = answer(q)
        print(f"Q: {q}\n   type {atype}, keywords {kws}, paragraph {i}\n   A: {a}")
