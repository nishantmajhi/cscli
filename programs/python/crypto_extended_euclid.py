# Course: CSC327 Cryptography
# Unit 2/3: Euclidean algorithm, Extended Euclidean algorithm, modular inverse
# Prints the step table of gcd(a, b) and of the extended algorithm that finds
# x, y with a*x + b*y = gcd(a, b), giving a^-1 mod n when gcd = 1.
# Run: python3 crypto_extended_euclid.py


def gcd_steps(a, b):
    print(f"gcd({a}, {b}):")
    while b:
        print(f"   {a} = {a // b} x {b} + {a % b}")
        a, b = b, a % b
    print(f"   gcd = {a}")
    return a


def extended_gcd(a, b, trace=False):
    """Returns (g, x, y) with a*x + b*y = g, using the iterative table."""
    r0, r1 = a, b
    s0, s1 = 1, 0
    t0, t1 = 0, 1
    if trace:
        print(f"   {'q':>5} {'r':>8} {'s':>8} {'t':>8}")
        print(f"   {'':>5} {r0:8d} {s0:8d} {t0:8d}")
        print(f"   {'':>5} {r1:8d} {s1:8d} {t1:8d}")
    while r1:
        q = r0 // r1
        r0, r1 = r1, r0 - q * r1
        s0, s1 = s1, s0 - q * s1
        t0, t1 = t1, t0 - q * t1
        if trace:
            print(f"   {q:5d} {r1:8d} {s1:8d} {t1:8d}")
    return r0, s0, t0


def mod_inverse(a, n):
    g, x, _ = extended_gcd(a, n)
    if g != 1:
        raise ValueError(f"{a} has no inverse mod {n}")
    return x % n


def main():
    gcd_steps(1970, 1066)
    print()
    a, b = 1759, 550
    print(f"Extended Euclid for a={a}, b={b}:")
    g, x, y = extended_gcd(a, b, trace=True)
    print(f"   gcd = {g},  {a} x ({x}) + {b} x ({y}) = {a * x + b * y}")
    print(f"   so {b}^-1 mod {a} = {y % a}  (check: {b * (y % a) % a})")

    print("\nModular inverses:")
    for a, n in [(3, 26), (17, 3120), (550, 1759), (7, 40)]:
        inv = mod_inverse(a, n)
        print(f"   {a}^-1 mod {n} = {inv}   (built-in pow: {pow(a, -1, n)})")
    try:
        mod_inverse(6, 26)
    except ValueError as e:
        print("  ", e)


if __name__ == "__main__":
    main()
