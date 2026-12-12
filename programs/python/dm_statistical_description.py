# Course: CSC410 Data Warehousing and Data Mining
# Unit 2: Statistical description of data
# Mean, weighted mean, trimmed mean, median, mode, midrange, quartiles,
# IQR, five-number summary, variance and standard deviation, outlier
# fences (1.5 IQR) and an ASCII box plot and histogram.
# Run: python3 dm_statistical_description.py

import math
from collections import Counter

DATA = [30, 36, 47, 50, 52, 52, 56, 60, 63, 70, 70, 110]   # salaries (thousand Rs), Han et al.


def quantile(sorted_x, q):
    """Linear interpolation between closest ranks (as many tools do)."""
    pos = (len(sorted_x) - 1) * q
    lo = math.floor(pos)
    hi = min(lo + 1, len(sorted_x) - 1)
    return sorted_x[lo] + (sorted_x[hi] - sorted_x[lo]) * (pos - lo)


def boxplot(x, lo, hi, width=60):
    q1, q2, q3 = (quantile(x, q) for q in (0.25, 0.5, 0.75))
    iqr = q3 - q1
    wl = min(v for v in x if v >= q1 - 1.5 * iqr)
    wh = max(v for v in x if v <= q3 + 1.5 * iqr)
    pos = lambda v: round((v - lo) / (hi - lo) * (width - 1))
    line = [" "] * width
    for i in range(pos(wl), pos(wh) + 1):
        line[i] = "-"
    for i in range(pos(q1), pos(q3) + 1):
        line[i] = "="
    line[pos(wl)] = line[pos(wh)] = "|"
    line[pos(q2)] = "M"
    for v in x:
        if v < wl or v > wh:
            line[pos(v)] = "o"
    return "".join(line)


if __name__ == "__main__":
    x = sorted(DATA)
    n = len(x)
    mean = sum(x) / n
    var = sum((v - mean) ** 2 for v in x) / n
    print("Data:", x)
    print(f"Mean {mean:.2f}, median {quantile(x, 0.5)}, mode(s) "
          f"{[v for v, c in Counter(x).items() if c == max(Counter(x).values())]}")
    trim = x[1:-1]
    print(f"Trimmed mean (drop 1 each end) {sum(trim) / len(trim):.2f}, midrange {(x[0] + x[-1]) / 2}")
    w = [1] * (n - 1) + [0.5]
    print(f"Weighted mean (last value weight 0.5) {sum(a * b for a, b in zip(x, w)) / sum(w):.2f}")
    q1, q3 = quantile(x, 0.25), quantile(x, 0.75)
    print(f"Five-number summary: min {x[0]}, Q1 {q1}, median {quantile(x, 0.5)}, Q3 {q3}, max {x[-1]}")
    print(f"IQR {q3 - q1}, fences [{q1 - 1.5 * (q3 - q1)}, {q3 + 1.5 * (q3 - q1)}]")
    print(f"Variance {var:.2f}, standard deviation {math.sqrt(var):.2f} (population)")
    print("Outliers:", [v for v in x if v < q1 - 1.5 * (q3 - q1) or v > q3 + 1.5 * (q3 - q1)])
    print("\nBox plot (20 .. 120):")
    print("  " + boxplot(x, 20, 120))
    print("\nHistogram (bin width 20):")
    for lo in range(20, 120, 20):
        c = sum(lo <= v < lo + 20 for v in x)
        print(f"  {lo:3}-{lo + 19:3} | " + "#" * c + f" {c}")
    print("Mean > median: the distribution is positively skewed.")
