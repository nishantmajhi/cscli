# Course: CSC331 Wireless Networking
# Unit 3: Multiple access technologies - random access (ALOHA)
# Simulates pure ALOHA and slotted ALOHA with Poisson offered load G and
# compares measured throughput S with the theory S = G e^(-2G) and
# S = G e^(-G) (maxima 18.4% at G = 0.5 and 36.8% at G = 1), printing an
# ASCII throughput curve.
# Run: python3 wn_aloha_random_access.py

import math
import random


def pure_aloha(G, frames=40000, seed=1):
    rng = random.Random(seed)
    t, starts = 0.0, []
    for _ in range(frames):
        t += rng.expovariate(G)             # frame time = 1
        starts.append(t)
    ok = 0
    for i, s in enumerate(starts):          # success if no other start within +-1 frame time
        prev_ok = i == 0 or s - starts[i - 1] >= 1
        next_ok = i == len(starts) - 1 or starts[i + 1] - s >= 1
        ok += prev_ok and next_ok
    return ok / starts[-1]


def slotted_aloha(G, slots=40000, seed=1):
    rng = random.Random(seed)
    ok = 0
    for _ in range(slots):
        # number of frames in a slot is Poisson(G): count by summing exponentials
        n, acc = 0, rng.expovariate(G)
        while acc < 1:
            n += 1
            acc += rng.expovariate(G)
        ok += n == 1
    return ok / slots


if __name__ == "__main__":
    print(f"{'G':>5} {'pure sim':>9} {'G e^-2G':>8} {'slotted sim':>12} {'G e^-G':>8}")
    rows = []
    for G in (0.1, 0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0):
        p, s = pure_aloha(G), slotted_aloha(G)
        rows.append((G, p, s))
        print(f"{G:5.2f} {p:9.3f} {G * math.exp(-2 * G):8.3f} {s:12.3f} {G * math.exp(-G):8.3f}")
    print(f"\nmaximum: pure 1/(2e) = {1 / (2 * math.e):.3f} at G=0.5, slotted 1/e = {1 / math.e:.3f} at G=1")
    print("\nthroughput S (P = pure, S = slotted):")
    for G, p, s in rows:
        line = [" "] * 42
        line[round(p * 100)] = "P"
        line[round(s * 100)] = "S" if round(s * 100) != round(p * 100) else "*"
        print(f"  G={G:4.2f} |" + "".join(line))
