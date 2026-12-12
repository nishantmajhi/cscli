# Course: CSC328 Simulation and Modeling
# Unit 5: Random Numbers - Combined linear congruential generator (L'Ecuyer)
# Combines two multiplicative LCGs to get a period of about 2 x 10^18,
# the example given in Banks, Carson, Nelson and Nicol.
# Run: python3 sim_combined_lcg.py

M1, A1 = 2147483563, 40014
M2, A2 = 2147483399, 40692


class CombinedLCG:
    def __init__(self, seed1=123456789, seed2=987654321):
        assert 1 <= seed1 < M1 and 1 <= seed2 < M2
        self.x1, self.x2 = seed1, seed2

    def next(self):
        self.x1 = A1 * self.x1 % M1
        self.x2 = A2 * self.x2 % M2
        x = (self.x1 - self.x2) % (M1 - 1)
        return x / M1 if x > 0 else (M1 - 1) / M1


def main():
    g = CombinedLCG()
    print("L'Ecuyer combined generator")
    print(f"  generator 1: X = {A1} X mod {M1}")
    print(f"  generator 2: Y = {A2} Y mod {M2}")
    print(f"  combined   : X - Y mod {M1 - 1}, R = X/{M1}")
    print(f"  period     : (m1-1)(m2-1)/2 = {(M1 - 1) * (M2 - 1) // 2:.3e}")
    print("\nFirst ten random numbers:")
    for i in range(10):
        print(f"  R{i + 1:<2} = {g.next():.8f}")

    n = 100000
    values = [g.next() for _ in range(n)]
    mean = sum(values) / n
    var = sum((v - mean) ** 2 for v in values) / (n - 1)
    print(f"\nOver {n} numbers: mean = {mean:.4f} (expect 0.5), "
          f"variance = {var:.4f} (expect 1/12 = 0.0833)")


if __name__ == "__main__":
    main()
