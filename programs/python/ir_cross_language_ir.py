# Course: CSC413 Information Retrieval
# Unit 6: Cross-language information retrieval (CLIR)
# Dictionary-based query translation: an English query is translated into
# Nepali with a bilingual dictionary (all senses kept, weighted equally),
# then Nepali documents are ranked by weighted term overlap; untranslatable
# words (names, numbers) are kept as they are.
# Run: python3 ir_cross_language_ir.py ["english query"]   (default: sample queries)

import sys

EN_NE = {
    "election": ["निर्वाचन", "चुनाव"], "government": ["सरकार"], "budget": ["बजेट"],
    "cricket": ["क्रिकेट"], "team": ["टोली"], "win": ["जित", "जित्यो"],
    "won": ["जित्यो"], "rain": ["वर्षा", "पानी"], "flood": ["बाढी"],
    "water": ["पानी"], "school": ["विद्यालय"], "student": ["विद्यार्थी"],
    "exam": ["परीक्षा"], "nepal": ["नेपाल"], "new": ["नयाँ"],
}

DOCS = {
    "n1": "सरकारले नयाँ बजेट संसदमा प्रस्तुत गर्यो",
    "n2": "नेपाली क्रिकेट टोलीले खेल जित्यो",
    "n3": "भारी वर्षाका कारण बाढी आयो र पानी बढ्यो",
    "n4": "विद्यार्थीहरूको परीक्षा अर्को हप्ता सुरु हुन्छ",
    "n5": "चुनाव आयोगले निर्वाचन मिति घोषणा गर्यो",
}


def translate(query):
    weighted = {}
    for w in query.lower().split():
        senses = EN_NE.get(w, [w])           # keep unknown words untranslated
        for s in senses:
            weighted[s] = weighted.get(s, 0) + 1 / len(senses)
    return weighted


def score(doc, qweights):
    # Nepali words take suffixes (सरकारले = सरकार + ले), so match by prefix
    words = doc.split()
    return sum(w for t, w in qweights.items() if any(x.startswith(t) for x in words))


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    queries = [" ".join(sys.argv[1:])] if len(sys.argv) > 1 else \
        ["government budget", "cricket team won", "rain flood", "election", "student exam"]
    for q in queries:
        tq = translate(q)
        print(f"English query: {q!r}")
        print("  Nepali query :", ", ".join(f"{t} ({w:.2f})" for t, w in tq.items()))
        ranked = sorted(((score(d, tq), k) for k, d in DOCS.items()), reverse=True)
        for s, k in ranked:
            if s > 0:
                print(f"  {k} score {s:.2f}: {DOCS[k]}")
