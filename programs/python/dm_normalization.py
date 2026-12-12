# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Data transformation - normalization
# Min-max normalization to [0, 1] and to a new range, z-score
# normalization (with standard deviation and with mean absolute deviation)
# and decimal scaling, applied to an income attribute; includes the
# textbook check: 73,600 with min 12,000, max 98,000 -> 0.716.
# Run: python3 dm_normalization.py

import math

INCOME = [12000, 25000, 31000, 47000, 54000, 73600, 81000, 98000]


def min_max(v, lo, hi, new_lo=0.0, new_hi=1.0):
    return (v - lo) / (hi - lo) * (new_hi - new_lo) + new_lo


def z_score(v, mean, sd):
    return (v - mean) / sd


def decimal_scaling(values):
    j = 0
    while max(abs(v) for v in values) / 10 ** j >= 1:
        j += 1
    return [v / 10 ** j for v in values], j


if __name__ == "__main__":
    lo, hi = min(INCOME), max(INCOME)
    mean = sum(INCOME) / len(INCOME)
    sd = math.sqrt(sum((v - mean) ** 2 for v in INCOME) / len(INCOME))
    mad = sum(abs(v - mean) for v in INCOME) / len(INCOME)
    ds, j = decimal_scaling(INCOME)
    print(f"min {lo}, max {hi}, mean {mean:.1f}, sd {sd:.1f}, mean abs dev {mad:.1f},"
          f" decimal scaling j = {j}")
    print(f"{'income':>8}{'minmax[0,1]':>13}{'minmax[-1,1]':>14}{'z (sd)':>9}{'z (MAD)':>9}{'decimal':>9}")
    for v, d in zip(INCOME, ds):
        print(f"{v:8}{min_max(v, lo, hi):13.3f}{min_max(v, lo, hi, -1, 1):14.3f}"
              f"{z_score(v, mean, sd):9.3f}{(v - mean) / mad:9.3f}{d:9.3f}")
    print("\nTextbook example: min-max of 73,600 in [12,000, 98,000] ->",
          round(min_max(73600, 12000, 98000), 3))
    print("Textbook example: z-score of 73,600 with mean 54,000, sd 16,000 ->",
          round(z_score(73600, 54000, 16000), 3))
