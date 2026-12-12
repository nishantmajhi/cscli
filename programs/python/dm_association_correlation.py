# Course: CSC410 Data Warehousing and Data Mining
# Unit 5: From association mining to correlation analysis - lift
# Shows that a rule with high support and confidence can be misleading:
# computer games -> videos (Han's example, 10,000 transactions) has
# confidence 66% but lift < 1 (negatively correlated). Also computes
# chi-square, all-confidence, cosine and Kulczynski measures.
# Run: python3 dm_association_correlation.py

import math


def measures(ab, a_not_b, not_a_b, neither):
    n = ab + a_not_b + not_a_b + neither
    a, b = ab + a_not_b, ab + not_a_b
    sup, conf = ab / n, ab / a
    lift = sup / ((a / n) * (b / n))
    chi = 0.0
    for obs, ra, rb in ((ab, a, b), (a_not_b, a, n - b), (not_a_b, n - a, b), (neither, n - a, n - b)):
        e = ra * rb / n
        chi += (obs - e) ** 2 / e
    return {"support": sup, "confidence": conf, "lift": lift, "chi2": chi,
            "all_conf": ab / max(a, b), "cosine": ab / math.sqrt(a * b),
            "kulczynski": (ab / a + ab / b) / 2}


if __name__ == "__main__":
    # 10,000 transactions: 6000 contain games, 7500 videos, 4000 both
    print("Contingency table      videos  no_videos")
    print("   games                 4000       2000")
    print("   no_games              3500        500")
    m = measures(4000, 2000, 3500, 500)
    print("\nRule  buys(games) -> buys(videos):")
    for k, v in m.items():
        print(f"   {k:11} {v:8.3f}")
    print("Confidence 66.7% looks strong, but P(videos) = 75% already;\n"
          "lift < 1 means buying games makes buying videos LESS likely.")
    print("\nComparison on other data sets (milk -> coffee):")
    print(f"   {'mc':>6}{'~mc':>7}{'m~c':>7}{'~m~c':>9}{'lift':>8}{'chi2':>9}{'cosine':>8}{'kulc':>7}")
    for row in ((10000, 1000, 1000, 100000), (10000, 1000, 1000, 100),
                (100, 1000, 1000, 100000), (1000, 1000, 1000, 100000)):
        mm = measures(row[0], row[2], row[1], row[3])
        print(f"   {row[0]:6}{row[1]:7}{row[2]:7}{row[3]:9}{mm['lift']:8.2f}{mm['chi2']:9.0f}"
              f"{mm['cosine']:8.2f}{mm['kulczynski']:7.2f}")
    print("Lift and chi-square change with the null transactions (~m~c);"
          " cosine and Kulczynski are null-invariant.")
