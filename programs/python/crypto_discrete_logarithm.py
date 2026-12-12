# Course: CSC327 Cryptography
# Unit 3: Number Theory - Discrete logarithms
# Solves g^x = y (mod p) by brute force and by Shanks' baby-step giant-step
# (O(sqrt p) time and memory). The hardness of this problem is what
# Diffie-Hellman, ElGamal and DSA rely on.
# Run: python3 crypto_discrete_logarithm.py

from math import isqrt


def dlog_brute(g, y, p):
    x, value = 0, 1
    while value != y:
        value = value * g % p
        x += 1
        if x > p:
            return None
    return x


def dlog_bsgs(g, y, p):
    m = isqrt(p - 1) + 1
    baby = {}
    value = 1
    for j in range(m):                     # baby steps: g^j
        baby.setdefault(value, j)
        value = value * g % p
    factor = pow(g, -m, p)                 # g^-m
    gamma = y
    for i in range(m):                     # giant steps: y * g^(-im)
        if gamma in baby:
            return i * m + baby[gamma]
        gamma = gamma * factor % p
    return None


def main():
    p, g = 19, 2
    print(f"Discrete log table for g = {g} mod {p}:")
    for y in range(1, p):
        print(f"   log_{g}({y:2d}) = {dlog_brute(g, y, p)}")

    p, g = 1000003, 2
    y = pow(g, 765432, p)
    print(f"\nSolve {g}^x = {y} (mod {p}):")
    print("   brute force   x =", dlog_brute(g, y, p))
    print("   baby-step     x =", dlog_bsgs(g, y, p))

    p = 2 ** 61 - 1
    print(f"\nFor a 61-bit prime BSGS would already need ~{isqrt(p):,} steps;"
          " for 2048-bit primes it is hopeless.")


if __name__ == "__main__":
    main()
