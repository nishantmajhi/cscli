# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Handling noisy data - binning (equal-frequency and equal-width)
# Partitions sorted prices into bins and smooths by bin means, bin
# medians and bin boundaries (each value replaced by the closer boundary);
# reproduces the textbook price example 4, 8, 15, 21, 21, 24, 25, 28, 34.
# Run: python3 dm_binning_smoothing.py

from statistics import median

PRICES = [4, 8, 15, 21, 21, 24, 25, 28, 34]


def equal_frequency(values, n_bins):
    v = sorted(values)
    size = len(v) // n_bins
    return [v[i * size:(i + 1) * size] if i < n_bins - 1 else v[i * size:] for i in range(n_bins)]


def equal_width(values, n_bins):
    lo, hi = min(values), max(values)
    w = (hi - lo) / n_bins
    bins = [[] for _ in range(n_bins)]
    for x in sorted(values):
        bins[min(int((x - lo) / w), n_bins - 1)].append(x)
    return bins, [(lo + i * w, lo + (i + 1) * w) for i in range(n_bins)]


def by_means(bins):
    return [[round(sum(b) / len(b), 2)] * len(b) for b in bins]


def by_medians(bins):
    return [[median(b)] * len(b) for b in bins]


def by_boundaries(bins):
    return [[b[0] if x - b[0] <= b[-1] - x else b[-1] for x in b] for b in bins]


if __name__ == "__main__":
    print("Sorted prices:", sorted(PRICES))
    bins = equal_frequency(PRICES, 3)
    print("\nEqual-frequency (equal-depth) bins:")
    for i, b in enumerate(bins, 1):
        print(f"   Bin {i}: {b}")
    for name, f in (("bin means", by_means), ("bin medians", by_medians),
                    ("bin boundaries", by_boundaries)):
        print(f"Smoothing by {name}:")
        for i, b in enumerate(f(bins), 1):
            print(f"   Bin {i}: {b}")
    wbins, ranges = equal_width(PRICES, 3)
    print("\nEqual-width bins (width = (34-4)/3 = 10):")
    for (lo, hi), b in zip(ranges, wbins):
        print(f"   [{lo:4.0f}, {hi:4.0f}): {b}")
