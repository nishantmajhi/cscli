# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Data integration - redundancy and correlation analysis
# Merges two sources with different schemas (entity identification), then
# detects redundant attributes: chi-square test for nominal attributes
# (gender vs preferred reading, the textbook table) and Pearson correlation
# and covariance for numeric attributes.
# Run: python3 dm_data_integration_correlation.py

import math

SOURCE_A = [{"cust_id": 1, "name": "Ram", "annual_income": 600000},
            {"cust_id": 2, "name": "Sita", "annual_income": 840000}]
SOURCE_B = [{"customer_no": "C001", "monthly_income": 50000, "city": "Kathmandu"},
            {"customer_no": "C002", "monthly_income": 70000, "city": "Pokhara"}]

OBSERVED = {("male", "fiction"): 250, ("male", "non_fiction"): 50,
            ("female", "fiction"): 200, ("female", "non_fiction"): 1000}

PRICES = [(6, 20), (5, 10), (4, 14), (3, 5), (2, 5)]   # (AllElectronics, HighTech) per week


def chi_square(obs):
    rows = sorted({r for r, _ in obs})
    cols = sorted({c for _, c in obs})
    n = sum(obs.values())
    rt = {r: sum(obs[(r, c)] for c in cols) for r in rows}
    ct = {c: sum(obs[(r, c)] for r in rows) for c in cols}
    chi = 0.0
    for r in rows:
        for c in cols:
            e = rt[r] * ct[c] / n
            chi += (obs[(r, c)] - e) ** 2 / e
            print(f"   {r:7} {c:12} observed {obs[(r, c)]:5} expected {e:7.1f}")
    return chi, (len(rows) - 1) * (len(cols) - 1)


if __name__ == "__main__":
    print("Entity identification: cust_id 1 <-> customer_no C001; annual = 12 x monthly")
    merged = []
    for a, b in zip(SOURCE_A, SOURCE_B):
        assert int(b["customer_no"][1:]) == a["cust_id"]
        merged.append({"id": a["cust_id"], "name": a["name"], "city": b["city"],
                       "annual_income": a["annual_income"],
                       "derived_annual": 12 * b["monthly_income"]})
    for m in merged:
        print("  ", m, "<- annual_income is redundant" if m["annual_income"] == m["derived_annual"] else "")
    print("\nChi-square test (gender vs preferred reading):")
    chi, dof = chi_square(OBSERVED)
    print(f"   chi^2 = {chi:.2f} with {dof} degree(s) of freedom;"
          f" critical value at 0.001 is 10.828 -> {'correlated' if chi > 10.828 else 'independent'}")
    xs, ys = [p[0] for p in PRICES], [p[1] for p in PRICES]
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    cov = sum((x - mx) * (y - my) for x, y in PRICES) / n
    sx = math.sqrt(sum((x - mx) ** 2 for x in xs) / n)
    sy = math.sqrt(sum((y - my) ** 2 for y in ys) / n)
    print(f"\nStock prices: mean A {mx}, mean B {my}, covariance {cov:.2f},"
          f" Pearson r = {cov / (sx * sy):.3f} (both rise together)")
