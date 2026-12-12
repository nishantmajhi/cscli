# Course: CSC413 Information Retrieval
# Unit 3: Boolean retrieval model (lab 1)
# Builds an inverted index and evaluates Boolean queries with AND, OR, NOT
# and parentheses using a recursive-descent parser over postings sets;
# also prints the term-document incidence matrix.
# Run: python3 ir_boolean_retrieval.py ["query"]   (default: sample queries)

import re
import sys

DOCS = {
    1: "Brutus killed Caesar in the Capitol",
    2: "Caesar was ambitious said Brutus",
    3: "Calpurnia was the wife of Caesar",
    4: "Antony praised Caesar and Brutus at the funeral",
    5: "Cleopatra loved Antony",
}

INDEX = {}
for d, text in DOCS.items():
    for w in re.findall(r"[a-z]+", text.lower()):
        INDEX.setdefault(w, set()).add(d)
ALL = set(DOCS)


class Parser:
    """expr := term (OR term)* ; term := factor (AND? factor)* ;
       factor := NOT factor | '(' expr ')' | word"""

    def __init__(self, query):
        self.toks = re.findall(r"\(|\)|[A-Za-z]+", query)
        self.i = 0

    def peek(self):
        return self.toks[self.i] if self.i < len(self.toks) else None

    def take(self):
        self.i += 1
        return self.toks[self.i - 1]

    def expr(self):
        result = self.term()
        while self.peek() == "OR":
            self.take()
            result = result | self.term()
        return result

    def term(self):
        result = self.factor()
        while self.peek() not in (None, "OR", ")"):
            if self.peek() == "AND":
                self.take()
            result = result & self.factor()
        return result

    def factor(self):
        tok = self.take()
        if tok == "NOT":
            return ALL - self.factor()
        if tok == "(":
            r = self.expr()
            self.take()                        # ')'
            return r
        return INDEX.get(tok.lower(), set())


def search(q):
    return sorted(Parser(q).expr())


if __name__ == "__main__":
    terms = ["antony", "brutus", "caesar", "calpurnia", "cleopatra"]
    print("Incidence matrix  " + " ".join(f"d{d}" for d in DOCS))
    for t in terms:
        print(f"  {t:15} " + "  ".join("1" if d in INDEX[t] else "0" for d in DOCS))
    queries = sys.argv[1:] or ["Brutus AND Caesar", "Brutus AND Caesar AND NOT Calpurnia",
                               "Antony OR Calpurnia", "Caesar AND NOT (Brutus OR Antony)",
                               "(Cleopatra OR Calpurnia) AND NOT wife", "NOT Caesar"]
    print()
    for q in queries:
        res = search(q)
        print(f"{q:42} -> docs {res}")
