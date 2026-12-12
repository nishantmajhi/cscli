# Course: CSC328 Simulation and Modeling
# Unit 5: Random Numbers - Linear Congruential Method
# X(i+1) = (a*X(i) + c) mod m, R = X/m. Shows the mixed generator (c != 0),
# the multiplicative generator (c = 0), and how the parameters decide the
# period (full period conditions of Hull and Dobell).
# Run: python3 sim_linear_congruential_generator.py

from math import gcd


def lcg(seed, a, c, m):
    """Yield successive X values forever."""
    x = seed
    while True:
        x = (a * x + c) % m
        yield x


def period(seed, a, c, m):
    seen = {}
    x, i = seed, 0
    while x not in seen:
        seen[x] = i
        x = (a * x + c) % m
        i += 1
    return i - seen[x]


def prime_factors(n):
    f, p = set(), 2
    while p * p <= n:
        while n % p == 0:
            f.add(p)
            n //= p
        p += 1
    if n > 1:
        f.add(n)
    return f


def full_period(a, c, m):
    """Hull-Dobell: c, m coprime; a-1 divisible by every prime factor of m;
    a-1 divisible by 4 if m is."""
    return (gcd(c, m) == 1 and all((a - 1) % p == 0 for p in prime_factors(m))
            and ((a - 1) % 4 == 0 or m % 4 != 0))


def main():
    print("Mixed LCG (Banks example): X0 = 27, a = 17, c = 43, m = 100")
    g = lcg(27, 17, 43, 100)
    for i in range(1, 6):
        x = next(g)
        print(f"  X{i} = {x:3d}   R{i} = {x / 100:.2f}")

    print("\nMultiplicative LCG: X0 = 63, a = 19, c = 0, m = 100")
    g = lcg(63, 19, 0, 100)
    print("  R =", [round(next(g) / 100, 2) for _ in range(8)])

    print("\nPeriod depends on the parameters (m = 64):")
    for a, c, seed in [(13, 0, 1), (13, 0, 2), (13, 0, 3), (13, 0, 4), (29, 17, 1), (8, 3, 1)]:
        kind = "mixed" if c else "multiplicative"
        print(f"  a={a:2} c={c:2} X0={seed}: {kind:14} period = {period(seed, a, c, 64):2}"
              f"   full-period conditions met: {full_period(a, c, 64)}")
    print("  (multiplicative with m = 2^b: max period m/4 = 16, needs odd seed)")

    print("\nA practical generator: a = 7^5 = 16807, c = 0, m = 2^31 - 1 (Lewis et al.)")
    g = lcg(123457, 16807, 0, 2 ** 31 - 1)
    print("  R1..R5 =", [round(next(g) / (2 ** 31 - 1), 6) for _ in range(5)])


if __name__ == "__main__":
    main()
