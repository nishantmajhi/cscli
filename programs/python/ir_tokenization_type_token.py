# Course: CSC413 Information Retrieval
# Unit 2: Text operations - Tokenization, types and tokens
# Splits a document into tokens (every occurrence) and types (distinct
# words), handling punctuation, hyphens, apostrophes, numbers and e-mail
# addresses; reports the type/token ratio and the most frequent types.
# Run: python3 ir_tokenization_type_token.py [file.txt]   (default: built-in text)

import re
import sys
from collections import Counter

SAMPLE = """\
Information retrieval (IR) is finding material, usually documents, of an
unstructured nature that satisfies an information need from within large
collections. Tribhuvan University's B.Sc. CSIT students study IR in the 7th
semester. A state-of-the-art search engine indexes billions of web pages;
Google's index grew past 100,000,000 pages by 2004. Contact: ir-lab@example.edu.
The engine's ranking uses term frequency, inverse document frequency and links.
The user types a query, the engine returns ranked documents, and the user reads
the documents."""

TOKEN_RE = re.compile(r"""
    [\w.+-]+@[\w-]+(?:\.[\w-]+)+      # e-mail address
  | (?:[A-Za-z]{1,2}\.){2,}           # abbreviation like B.Sc. or U.S.A.
  | \d+(?:[.,]\d+)*                   # number with separators: 100,000,000
  | \w+(?:[-']\w+)*                   # word, hyphenated word or clitic
""", re.VERBOSE)


def tokenize(text):
    return TOKEN_RE.findall(text)


if __name__ == "__main__":
    text = open(sys.argv[1], encoding="utf-8").read() if len(sys.argv) > 1 else SAMPLE
    naive = text.split()
    tokens = tokenize(text)
    print("Naive whitespace split (first 12):", naive[:12])
    print("Regex tokenizer       (first 12):", tokens[:12])
    special = [t for t in tokens if not t.isalpha()]
    print("Tokens needing special rules     :", special)
    folded = [t.lower() for t in tokens]
    types = Counter(folded)
    print(f"\nTokens (occurrences): {len(tokens)}")
    print(f"Types (distinct, case-folded): {len(types)}")
    print(f"Type/token ratio: {len(types) / len(tokens):.3f}")
    print("Most frequent types:")
    for word, n in types.most_common(10):
        print(f"   {word:15} {n}")
    hapax = sorted(w for w, n in types.items() if n == 1)
    print(f"Hapax legomena (types seen once): {len(hapax)}, e.g. {hapax[:6]}")
