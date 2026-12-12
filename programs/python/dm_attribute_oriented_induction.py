# Course: CSC410 Data Warehousing and Data Mining
# Unit 4: Attribute-oriented induction, class comparison and discrimination
# Generalises student records: drops attributes with many distinct values
# and no hierarchy (name), climbs concept hierarchies (major -> science/
# arts, birthplace city -> country, GPA -> grade band) until each attribute
# has few values, merges identical tuples with counts (prime relation), then
# compares graduates vs undergraduates with t-weights and d-weights.
# Run: python3 dm_attribute_oriented_induction.py

from collections import Counter

STUDENTS = [  # name, status, major, birth_place, gpa
    ("Ram", "graduate", "CS", "Kathmandu", 3.67), ("Sita", "graduate", "Physics", "Pokhara", 3.70),
    ("Hari", "undergraduate", "History", "Delhi", 2.90), ("Gita", "graduate", "CS", "Biratnagar", 3.83),
    ("Laxmi", "undergraduate", "CS", "Kathmandu", 3.10), ("Bikash", "graduate", "Chemistry", "Lucknow", 3.52),
    ("Anu", "undergraduate", "Economics", "Pokhara", 3.20), ("Mohan", "graduate", "Physics", "Kathmandu", 3.91),
    ("Sunil", "undergraduate", "History", "Patna", 2.75), ("Rita", "undergraduate", "Physics", "Butwal", 3.60),
]
MAJOR = {"CS": "Science", "Physics": "Science", "Chemistry": "Science",
         "History": "Arts", "Economics": "Arts"}
COUNTRY = {"Kathmandu": "Nepal", "Pokhara": "Nepal", "Biratnagar": "Nepal", "Butwal": "Nepal",
           "Delhi": "India", "Lucknow": "India", "Patna": "India"}


def gpa_band(g):
    return "excellent" if g >= 3.75 else ("very_good" if g >= 3.5 else "good" if g >= 3.0 else "fair")


def generalize(rows):
    # name has many distinct values and no hierarchy -> attribute removal
    return Counter((MAJOR[m], COUNTRY[b], gpa_band(g)) for _, _, m, b, g in rows)


if __name__ == "__main__":
    classes = {c: [r for r in STUDENTS if r[1] == c] for c in ("graduate", "undergraduate")}
    print("Distinct values before: name", len({r[0] for r in STUDENTS}), "| major",
          len({r[2] for r in STUDENTS}), "| birth_place", len({r[3] for r in STUDENTS}))
    print("Attribute 'name' removed; major, birth_place, gpa generalised.\n")
    prime = {c: generalize(rows) for c, rows in classes.items()}
    total = Counter()
    for c in prime:
        total.update(prime[c])
    print(f"{'major':8}{'birth':7}{'gpa':11}{'class':15}{'count':>6}{'t-weight':>10}{'d-weight':>10}")
    for c, rel in prime.items():
        n = sum(rel.values())
        for tup, cnt in sorted(rel.items()):
            print(f"{tup[0]:8}{tup[1]:7}{tup[2]:11}{c:15}{cnt:6}{cnt / n:10.0%}{cnt / total[tup]:10.0%}")
    print("\nt-weight: share of the class with this description (characteristic rule)")
    print("d-weight: share of all tuples with this description that are in the class"
          " (discriminant rule)")
    print("e.g. a graduate: Science AND gpa in {very_good, excellent} (high d-weight).")
