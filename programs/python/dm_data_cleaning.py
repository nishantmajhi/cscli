# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Data preprocessing - data cleaning
# Cleans a small customer table: detects missing values, fills them by
# (a) ignoring the tuple, (b) a global constant, (c) the attribute mean,
# (d) the class-wise mean/mode; fixes inconsistent codes and removes
# duplicate records.
# Run: python3 dm_data_cleaning.py

import csv
import io
from collections import Counter

RAW = """id,name,age,income,city,class
1,Ram,25,30000,Kathmandu,low
2,Sita,,52000,KTM,high
3,Hari,40,,Pokhara,high
4,Gita,35,48000,pokhara,high
5,Shyam,22,21000,,low
6,Ram,25,30000,Kathmandu,low
7,Anu,?,26000,Butwal,low
8,Bikash,45,61000,Kathmandu,high
"""
MISSING = {"", "?", "NA"}
CITY_CODES = {"ktm": "Kathmandu", "kathmandu": "Kathmandu", "pokhara": "Pokhara", "butwal": "Butwal"}


def load():
    rows = list(csv.DictReader(io.StringIO(RAW)))
    for r in rows:
        for k in ("age", "income"):
            r[k] = None if r[k] in MISSING else float(r[k])
        r["city"] = None if r["city"] in MISSING else r["city"]
    return rows


def show(title, rows):
    print(f"\n{title}")
    for r in rows:
        print("  ", {k: v for k, v in r.items() if k != "id"} | {"id": r["id"]})


if __name__ == "__main__":
    rows = load()
    print("Missing values per attribute:",
          {k: sum(r[k] is None for r in rows) for k in ("age", "income", "city")})
    complete = [r for r in rows if None not in (r["age"], r["income"], r["city"])]
    print(f"(a) Ignore tuples with missing values: {len(complete)} of {len(rows)} rows kept")

    mean = {k: sum(r[k] for r in rows if r[k] is not None) / sum(r[k] is not None for r in rows)
            for k in ("age", "income")}
    print(f"(c) Attribute means: age {mean['age']:.1f}, income {mean['income']:.1f}")
    for r in rows:
        if r["city"]:
            r["city"] = CITY_CODES[r["city"].lower()]       # fix inconsistent codes
    by_class = {}
    for c in {r["class"] for r in rows}:
        grp = [r for r in rows if r["class"] == c]
        by_class[c] = {k: sum(r[k] for r in grp if r[k] is not None) /
                       sum(r[k] is not None for r in grp) for k in ("age", "income")}
        by_class[c]["city"] = Counter(r["city"] for r in grp if r["city"]).most_common(1)[0][0]
    print("(d) Class-wise means/modes:", {c: {k: (round(v, 1) if not isinstance(v, str) else v)
                                             for k, v in d.items()} for c, d in by_class.items()})
    for r in rows:
        for k in ("age", "income", "city"):
            if r[k] is None:
                v = by_class[r["class"]][k]
                r[k] = v if isinstance(v, str) else round(v, 1)
                r[k + "_filled"] = True
    seen, clean = set(), []
    for r in rows:
        key = (r["name"], r["age"], r["income"], r["city"])
        if key in seen:
            print(f"Duplicate record removed: id {r['id']} ({r['name']})")
            continue
        seen.add(key)
        clean.append(r)
    show("Cleaned table (missing values filled with class-wise mean/mode, b = global "
         "constant 'Unknown' would be the alternative):", clean)
