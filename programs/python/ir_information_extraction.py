# Course: CSC413 Information Retrieval
# Unit 10: Information extraction - entities and relations from text
# Extracts dates, money amounts, percentages, phone numbers, e-mails,
# person names (title + capitalised words) and organisations (gazetteer
# and suffix patterns), then fills an "appointment" relation template;
# shows an ambiguity that rules get wrong.
# Run: python3 ir_information_extraction.py

import re

TEXT = """On 15 March 2024, Nepal Telecom appointed Mr. Ram Bahadur Thapa as its new
chief executive. The company reported a profit of Rs 4.5 billion, up 12% from
last year. Dr. Sita Sharma, a professor at Tribhuvan University, said the growth
was driven by mobile data. Contact: info@ntc.example.np or 01-4210000.
On 2 April 2024, Himalayan Bank Ltd. appointed Ms. Gita Rai as chairperson.
Jordan visited Kathmandu last week."""

PATTERNS = {
    "DATE": r"\b\d{1,2} (?:January|February|March|April|May|June|July|August|"
            r"September|October|November|December) \d{4}\b",
    "MONEY": r"\bRs\.? ?\d+(?:\.\d+)? ?(?:billion|million|crore|lakh)?",
    "PERCENT": r"\b\d+(?:\.\d+)?%",
    "EMAIL": r"\b[\w.]+@[\w.]+\.\w+\b",
    "PHONE": r"\b0\d-\d{7}\b",
    "PERSON": r"\b(?:Mr|Ms|Mrs|Dr)\. (?:[A-Z][a-z]+ ?){1,3}",
    "ORG": r"\b(?:[A-Z][a-z]+ )+(?:Ltd\.|Bank Ltd\.|University|Telecom)",
}
GAZETTEER = {"LOCATION": ["Kathmandu", "Nepal", "Pokhara"]}


def extract(text):
    ents = []
    for label, pat in PATTERNS.items():
        for m in re.finditer(pat, text):
            ents.append((m.start(), label, m.group().strip()))
    for label, names in GAZETTEER.items():
        for n in names:
            for m in re.finditer(r"\b" + n + r"\b", text):
                if not any(s <= m.start() < s + len(e) for s, _, e in ents):
                    ents.append((m.start(), label, n))
    return sorted(ents)


def appointments(text):
    pat = (r"On (?P<date>" + PATTERNS["DATE"] + r"), (?P<org>" + PATTERNS["ORG"] +
           r") appointed (?P<person>" + PATTERNS["PERSON"] + r") as (?:its )?(?:new )?"
           r"(?P<role>[a-z ]+?)[.]")
    return [m.groupdict() for m in re.finditer(pat, text.replace("\n", " "))]


if __name__ == "__main__":
    print("Named entities:")
    for pos, label, e in extract(TEXT.replace("\n", " ")):
        print(f"   {label:9} {e}")
    print("\nFilled templates  APPOINTMENT(date, organisation, person, role):")
    for t in appointments(TEXT):
        print("  ", {k: v.strip() for k, v in t.items()})
    print("\nAmbiguity: 'Jordan visited Kathmandu' - Jordan is a person or a"
          " country? The rules above cannot tell, so it is not extracted.")
