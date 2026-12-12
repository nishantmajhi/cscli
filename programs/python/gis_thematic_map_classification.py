# Course: CSC482 Geographical Information System
# Unit 2: Thematic maps, map design and visualization - data classification
# Classifies district population density into 5 classes with equal
# interval, quantile, standard deviation and Jenks natural breaks (exact
# dynamic programming that minimizes within-class variance), compares the
# goodness of variance fit (GVF) and prints an ASCII legend for each.
# Run: python3 gis_thematic_map_classification.py

import math

# illustrative population densities (persons per km^2) of 20 districts
DENSITY = {"Kathmandu": 4416, "Lalitpur": 1216, "Bhaktapur": 2560, "Kaski": 205, "Morang": 520,
           "Jhapa": 507, "Chitwan": 263, "Rupandehi": 649, "Parsa": 498, "Dhanusha": 643,
           "Sunsari": 609, "Banke": 263, "Kailali": 239, "Mustang": 4, "Manang": 3,
           "Dolpa": 5, "Humla": 9, "Ilam": 170, "Syangja": 247, "Dang": 186}
K = 5


def equal_interval(v, k):
    lo, hi = min(v), max(v)
    return [lo + (hi - lo) * i / k for i in range(1, k)]


def quantile(v, k):
    s = sorted(v)
    return [s[round(len(s) * i / k) - 1] for i in range(1, k)]


def std_dev(v, k):
    m = sum(v) / len(v)
    sd = math.sqrt(sum((x - m) ** 2 for x in v) / len(v))
    return [m + sd * (i - k / 2) for i in range(1, k)]


def jenks(v, k):
    """Fisher-Jenks optimal breaks by dynamic programming over sorted values."""
    s = sorted(v)
    n = len(s)

    def ssd(i, j):                      # sum of squared deviations of s[i:j]
        part = s[i:j]
        m = sum(part) / len(part)
        return sum((x - m) ** 2 for x in part)
    INF = float("inf")
    cost = [[INF] * (n + 1) for _ in range(k + 1)]
    back = [[0] * (n + 1) for _ in range(k + 1)]
    cost[0][0] = 0.0
    for c in range(1, k + 1):
        for j in range(c, n + 1):
            for i in range(c - 1, j):
                val = cost[c - 1][i] + ssd(i, j)
                if val < cost[c][j]:
                    cost[c][j], back[c][j] = val, i
    breaks, j = [], n
    for c in range(k, 1, -1):
        j = back[c][j]
        breaks.append(s[j - 1])
    return sorted(breaks)


def classify(x, breaks):
    return sum(x > b for b in breaks)


def gvf(v, breaks):
    m = sum(v) / len(v)
    sdam = sum((x - m) ** 2 for x in v)
    groups = {}
    for x in v:
        groups.setdefault(classify(x, breaks), []).append(x)
    sdcm = sum(sum((x - sum(g) / len(g)) ** 2 for x in g) for g in groups.values())
    return 1 - sdcm / sdam


if __name__ == "__main__":
    vals = list(DENSITY.values())
    shades = " .:#@"
    for name, fn in (("equal interval", equal_interval), ("quantile", quantile),
                     ("standard deviation", std_dev), ("Jenks natural breaks", jenks)):
        br = fn(vals, K)
        counts = [sum(classify(x, br) == c for x in vals) for c in range(K)]
        print(f"{name}: breaks {[round(b) for b in br]}, GVF {gvf(vals, br):.3f}")
        edges = [min(vals)] + br + [max(vals)]
        for c in range(K):
            print(f"   [{shades[c]}] {edges[c]:7.0f} - {edges[c + 1]:7.0f}  {counts[c]:2d} districts")
    br = jenks(vals, K)
    print("\nchoropleth legend by district (Jenks):")
    for d, v in sorted(DENSITY.items(), key=lambda kv: -kv[1]):
        print(f"  {d:10} {v:5d}  {shades[classify(v, br)] * 6}")
