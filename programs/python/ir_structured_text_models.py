# Course: CSC413 Information Retrieval
# Unit 3: Structured text retrieval - Non-overlapping lists and proximal nodes
# Non-overlapping lists: each region type (chapter, section) is a list of
# (start, end) word spans; queries combine region lists with words using
# "including"/"within". Proximal nodes: a hierarchy of nodes with queries
# like "section within chapter 2 containing 'index'".
# Run: python3 ir_structured_text_models.py

import re

BOOK = """<chapter>Introduction
<section>IR systems find documents for an information need</section>
<section>Web search engines crawl and index pages</section>
</chapter>
<chapter>Indexing
<section>An inverted index maps terms to postings</section>
<section>Compression makes the index small</section>
<section>Search uses the index to answer queries</section>
</chapter>"""


def parse(text):
    """Return words list and regions {tag: [(start, end)]} in word offsets."""
    words, regions, stack = [], {}, []
    for tok in re.findall(r"</?\w+>|\w+", text):
        if tok.startswith("</"):
            tag, start = stack.pop()
            regions.setdefault(tag, []).append((start, len(words) - 1))
        elif tok.startswith("<"):
            stack.append((tok[1:-1], len(words)))
        else:
            words.append(tok.lower())
    for v in regions.values():
        v.sort()
    return words, regions


def word_positions(words, w):
    return [i for i, x in enumerate(words) if x == w]


def including(regions, positions):
    """Regions of a list that contain at least one of the positions."""
    return [(s, e) for s, e in regions if any(s <= p <= e for p in positions)]


def within(inner, outer):
    return [(s, e) for s, e in inner if any(os <= s and e <= oe for os, oe in outer)]


if __name__ == "__main__":
    words, regions = parse(BOOK)
    show = lambda spans: [" ".join(words[s:e + 1]) for s, e in spans]
    print("Region lists (non-overlapping within each type):")
    for tag, spans in regions.items():
        print(f"  {tag:8}: {spans}")
    idx = word_positions(words, "index")
    print("\nWord 'index' at positions", idx)
    print("Query: section including 'index' ->")
    for s in show(including(regions["section"], idx)):
        print("   ", s)
    ch2 = [regions["chapter"][1]]
    print("Query: section within chapter 2 including 'index' ->")
    for s in show(including(within(regions["section"], ch2), idx)):
        print("   ", s)
    search = word_positions(words, "search")
    print("Query: chapter including 'search' ->",
          [i + 1 for i, c in enumerate(regions["chapter"]) if c in including(regions["chapter"], search)])
