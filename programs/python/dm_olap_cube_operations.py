# Course: CSC410 Data Warehousing and Data Mining
# Unit 1: Multidimensional data model - OLAP operations
# A small sales fact table with dimensions time (quarter -> year),
# location (city -> province) and item. Implements roll-up, drill-down,
# slice, dice and pivot as group-by aggregations and prints cross-tabs.
# Run: python3 dm_olap_cube_operations.py

from collections import defaultdict

CITY_PROVINCE = {"Kathmandu": "Bagmati", "Lalitpur": "Bagmati",
                 "Pokhara": "Gandaki", "Biratnagar": "Koshi"}
# (quarter, city, item, units sold)
FACTS = [
    ("2023Q1", "Kathmandu", "phone", 120), ("2023Q1", "Kathmandu", "laptop", 40),
    ("2023Q1", "Pokhara", "phone", 60), ("2023Q1", "Biratnagar", "tv", 30),
    ("2023Q2", "Lalitpur", "phone", 80), ("2023Q2", "Kathmandu", "tv", 55),
    ("2023Q2", "Pokhara", "laptop", 25), ("2023Q3", "Kathmandu", "phone", 150),
    ("2023Q3", "Biratnagar", "phone", 70), ("2023Q4", "Lalitpur", "laptop", 35),
    ("2023Q4", "Pokhara", "tv", 45), ("2024Q1", "Kathmandu", "phone", 160),
    ("2024Q1", "Pokhara", "phone", 90), ("2024Q1", "Lalitpur", "tv", 20),
]
DIMS = {"quarter": lambda f: f[0], "year": lambda f: f[0][:4], "city": lambda f: f[1],
        "province": lambda f: CITY_PROVINCE[f[1]], "item": lambda f: f[2]}


def aggregate(facts, rows, cols):
    cube = defaultdict(int)
    for f in facts:
        cube[(DIMS[rows](f), DIMS[cols](f))] += f[3]
    return cube


def crosstab(title, facts, rows, cols):
    cube = aggregate(facts, rows, cols)
    rs = sorted({r for r, _ in cube})
    cs = sorted({c for _, c in cube})
    print(f"\n{title}  [{rows} x {cols}, sum of units]")
    print(f"  {'':12}" + "".join(f"{c:>11}" for c in cs) + f"{'TOTAL':>9}")
    for r in rs:
        vals = [cube.get((r, c), 0) for c in cs]
        print(f"  {r:12}" + "".join(f"{v:11}" for v in vals) + f"{sum(vals):9}")
    print(f"  {'TOTAL':12}" + "".join(f"{sum(cube.get((r, c), 0) for r in rs):11}" for c in cs)
          + f"{sum(cube.values()):9}")


if __name__ == "__main__":
    crosstab("Base cuboid view", FACTS, "city", "item")
    crosstab("ROLL-UP on location (city -> province)", FACTS, "province", "item")
    crosstab("ROLL-UP on time (to year)", FACTS, "year", "item")
    crosstab("DRILL-DOWN on time (year -> quarter)", FACTS, "quarter", "item")
    crosstab("SLICE item = 'phone'", [f for f in FACTS if f[2] == "phone"], "quarter", "city")
    dice = [f for f in FACTS if f[1] in ("Kathmandu", "Pokhara") and f[0] in ("2023Q1", "2024Q1")
            and f[2] in ("phone", "tv")]
    crosstab("DICE city in {Kathmandu, Pokhara}, quarter in {2023Q1, 2024Q1}, item in {phone, tv}",
             dice, "city", "item")
    crosstab("PIVOT (rotate the base view)", FACTS, "item", "city")
