# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - entropy coding - arithmetic coding
# Narrows the interval [low, high) symbol by symbol using exact fractions,
# picks the shortest binary fraction inside the final interval and decodes
# it again; shows that the code length approaches the information content.
# Run: python3 mm_arithmetic_coding.py

import math
from fractions import Fraction


def model(probs):
    """Cumulative ranges: symbol -> (low, high) inside [0, 1)."""
    ranges, cum = {}, Fraction(0)
    for s, p in probs.items():
        ranges[s] = (cum, cum + p)
        cum += p
    return ranges


def encode(msg, ranges):
    low, high = Fraction(0), Fraction(1)
    print(f"  {'sym':>3}  {'low':>12}  {'high':>12}")
    for s in msg:
        width = high - low
        r_lo, r_hi = ranges[s]
        low, high = low + width * r_lo, low + width * r_hi
        print(f"  {s:>3}  {float(low):12.8f}  {float(high):12.8f}")
    # shortest binary fraction v with low <= v < high
    k = 1
    while True:
        v = Fraction(math.ceil(low * 2 ** k), 2 ** k)
        if v < high:
            return format(v.numerator, f"0{k}b") if v else "0" * k, low, high
        k += 1


def decode(bits, ranges, n):
    v = Fraction(int(bits, 2), 2 ** len(bits))
    out = []
    for _ in range(n):
        for s, (lo, hi) in ranges.items():
            if lo <= v < hi:
                out.append(s)
                v = (v - lo) / (hi - lo)   # rescale back to [0, 1)
                break
    return "".join(out)


if __name__ == "__main__":
    probs = {"A": Fraction(1, 2), "B": Fraction(1, 4), "C": Fraction(1, 8),
             "D": Fraction(1, 8)}
    ranges = model(probs)
    for msg in ("BACA", "AABDCAAB"):
        print(f"message {msg}:")
        bits, low, high = encode(msg, ranges)
        info = -sum(math.log2(probs[s]) for s in msg)
        print(f"  final interval width = {float(high - low):.8f}")
        print(f"  code bits: 0.{bits}  ({len(bits)} bits, information = {info:.2f} bits)")
        dec = decode(bits, ranges, len(msg))
        print(f"  decoded: {dec}  {'OK' if dec == msg else 'FAIL'}\n")
