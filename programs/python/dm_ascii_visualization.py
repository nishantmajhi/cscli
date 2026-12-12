# Course: CSC410 Data Warehousing and Data Mining
# Lab: Data visualization (text-mode, no plotting library)
# Draws a bar chart, a histogram, a scatter plot with two classes, a
# heat map of a correlation matrix, and a sparkline of a time series,
# using only characters - the kinds of views a data mining tool shows.
# Run: python3 dm_ascii_visualization.py

import math
import random

rng = random.Random(1)


def bar_chart(title, data, width=40):
    print(title)
    top = max(data.values())
    for k, v in data.items():
        print(f"  {k:10} {'#' * round(v / top * width)} {v}")


def histogram(values, bins=8, width=40):
    lo, hi = min(values), max(values)
    w = (hi - lo) / bins
    counts = [0] * bins
    for v in values:
        counts[min(int((v - lo) / w), bins - 1)] += 1
    print("Histogram of exam marks")
    for i, c in enumerate(counts):
        print(f"  {lo + i * w:5.1f}-{lo + (i + 1) * w:5.1f} | {'*' * round(c / max(counts) * width)} {c}")


def scatter(points, w=50, h=15):
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    grid = [[" "] * w for _ in range(h)]
    for x, y, c in points:
        col = round((x - min(xs)) / (max(xs) - min(xs)) * (w - 1))
        row = h - 1 - round((y - min(ys)) / (max(ys) - min(ys)) * (h - 1))
        grid[row][col] = c
    print("Scatter plot: study hours (x) vs marks (y); P = pass, F = fail")
    for r in grid:
        print("  |" + "".join(r))
    print("  +" + "-" * w)


def heatmap(names, cols):
    shades = " .:-=+*#%@"
    print("Correlation heat map (|r|: ' ' = 0 ... '@' = 1)")
    n = len(cols[0])
    def r(a, b):
        ma, mb = sum(a) / n, sum(b) / n
        cov = sum((x - ma) * (y - mb) for x, y in zip(a, b))
        return cov / math.sqrt(sum((x - ma) ** 2 for x in a) * sum((y - mb) ** 2 for y in b))
    print("          " + "".join(f"{x[:6]:>7}" for x in names))
    for i, a in enumerate(cols):
        cells = "".join(f"{shades[min(9, int(abs(r(a, b)) * 10))] * 3:>7}" for b in cols)
        print(f"  {names[i]:8}{cells}")


def sparkline(series):
    ticks = "_.-~^"
    lo, hi = min(series), max(series)
    return "".join(ticks[min(4, int((v - lo) / (hi - lo) * 5))] for v in series)


if __name__ == "__main__":
    bar_chart("Sales by province (units)", {"Koshi": 120, "Madhesh": 95, "Bagmati": 310,
                                            "Gandaki": 150, "Lumbini": 180, "Karnali": 40})
    print()
    hours = [rng.uniform(0, 10) for _ in range(60)]
    marks = [min(100, max(0, 30 + 6 * h + rng.gauss(0, 8))) for h in hours]
    histogram(marks)
    print()
    scatter([(h, m, "P" if m >= 40 else "F") for h, m in zip(hours, marks)])
    print()
    attendance = [50 + 4 * h + rng.gauss(0, 10) for h in hours]
    noise = [rng.random() for _ in hours]
    heatmap(["hours", "marks", "attend", "random"], [hours, marks, attendance, noise])
    print()
    sales = [100 + 30 * math.sin(i / 3) + i * 2 + rng.gauss(0, 5) for i in range(40)]
    print("Monthly sales sparkline:", sparkline(sales))
