# Course: CSC327 Cryptography
# Unit 5: Authentication - Biometric systems (iris-code matching, FAR/FRR)
# Simulates 64-bit iris codes with noisy re-captures, matches by
# fractional Hamming distance and shows how the decision threshold trades
# false accept rate (FAR) against false reject rate (FRR).
# Run: python3 crypto_biometric_matching.py

import random

BITS = 64      # short codes so the two distributions overlap a little


def noisy(code, flip_prob, rng):
    return [b ^ (rng.random() < flip_prob) for b in code]


def hamming_fraction(a, b):
    return sum(x != y for x, y in zip(a, b)) / BITS


def main():
    rng = random.Random(10)
    users = {f"user{i}": [rng.randrange(2) for _ in range(BITS)] for i in range(30)}

    genuine, impostor = [], []
    for name, template in users.items():
        for _ in range(10):
            sample = noisy(template, rng.uniform(0.05, 0.35), rng)  # same eye, new capture
            genuine.append(hamming_fraction(template, sample))
        for other, t2 in users.items():
            if other != name:
                impostor.append(hamming_fraction(t2, noisy(template, 0.12, rng)))

    print(f"Genuine comparisons : {len(genuine)}, mean HD = {sum(genuine) / len(genuine):.3f}")
    print(f"Impostor comparisons: {len(impostor)}, mean HD = {sum(impostor) / len(impostor):.3f}")

    print("\nHistogram of Hamming distances (G = genuine, I = impostor):")
    for lo in [x / 20 for x in range(0, 16)]:
        g = sum(lo <= d < lo + 0.05 for d in genuine)
        i = sum(lo <= d < lo + 0.05 for d in impostor)
        print(f"  {lo:.2f}-{lo + 0.05:.2f} G {'#' * (g // 4):25} I {'#' * (i // 20)}")

    print("\nThreshold   FAR       FRR")
    for th in (0.20, 0.25, 0.30, 0.35, 0.40, 0.45):
        far = sum(d < th for d in impostor) / len(impostor)
        frr = sum(d >= th for d in genuine) / len(genuine)
        print(f"   {th:.2f}    {far:7.4f}   {frr:7.4f}")
    print("Lower threshold -> fewer false accepts but more false rejects.")


if __name__ == "__main__":
    main()
