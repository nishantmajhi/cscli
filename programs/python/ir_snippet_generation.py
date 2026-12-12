# Course: CSC413 Information Retrieval
# Unit 6: Search engines - query-biased snippet generation
# Splits a result document into sentences, scores each by the number of
# distinct query terms, total query-term hits, a bonus for consecutive
# query terms and position, then shows the best one or two sentences with
# query terms highlighted, as on a results page.
# Run: python3 ir_snippet_generation.py ["query"]   (default: sample query)

import re
import sys

TITLE = "Tribhuvan University (sample page)"
URL = "https://example.edu.np/about/tribhuvan-university"
DOC = """Tribhuvan University is a public university located in Kirtipur, Kathmandu.
Established in 1959, it is the oldest university in Nepal. The university
offers undergraduate and graduate programs in many fields. The Institute of
Science and Technology runs the BSc CSIT program in computer science. Admission
to the CSIT program is based on an entrance examination. The central campus
lies near the Kirtipur hills, close to Kathmandu city. More than 600,000
students are enrolled across its constituent and affiliated colleges."""


def sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text.replace("\n", " ")) if s.strip()]


def score(sentence, qterms, position):
    words = re.findall(r"[a-z0-9]+", sentence.lower())
    distinct = len(set(words) & qterms)
    hits = sum(w in qterms for w in words)
    run = best = 0
    for w in words:                          # longest run of query terms
        run = run + 1 if w in qterms else 0
        best = max(best, run)
    return 3 * distinct + hits + 2 * (best >= 2) + (1 if position < 2 else 0)


def highlight(sentence, qterms):
    return re.sub(r"[A-Za-z0-9]+", lambda m: f"**{m.group()}**"
                  if m.group().lower() in qterms else m.group(), sentence)


if __name__ == "__main__":
    queries = [" ".join(sys.argv[1:])] if len(sys.argv) > 1 else \
        ["csit admission", "oldest university nepal", "kirtipur kathmandu students"]
    sents = sentences(DOC)
    for q in queries:
        qterms = set(q.lower().split())
        ranked = sorted(range(len(sents)), key=lambda i: -score(sents[i], qterms, i))
        chosen = sorted(ranked[:2])           # keep document order
        snippet = " ... ".join(highlight(sents[i], qterms) for i in chosen)
        if len(snippet) > 220:
            snippet = snippet[:217].rsplit(" ", 1)[0] + " ..."
        print(f"Query: {q}")
        print(f"  {TITLE}\n  {URL}\n  {snippet}")
        print("  sentence scores:", [score(s, qterms, i) for i, s in enumerate(sents)], "\n")
