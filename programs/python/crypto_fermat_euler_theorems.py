# Course: CSC327 Cryptography
# Unit 3: Number Theory - Fermat's little theorem, Euler's totient and theorem
# phi(n) by prime factorisation and by counting, checks a^(p-1) = 1 mod p
# and a^phi(n) = 1 mod n, and uses them to reduce huge exponents.
# Run: python3 crypto_fermat_euler_theorems.py

from math import gcd


def factorize(n):
    factors = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            factors[d] = factors.get(d, 0) + 1
            n //= d
        d += 1
    if n > 1:
        factors[n] = factors.get(n, 0) + 1
    return factors


def phi(n):
    """phi(n) = n * prod(1 - 1/p) over distinct primes p dividing n."""
    result = n
    for p in factorize(n):
        result = result // p * (p - 1)
    return result


def phi_count(n):
    return sum(1 for a in range(1, n + 1) if gcd(a, n) == 1)


def main():
    print(" n   factors          phi(n)  (by counting)")
    for n in [1, 7, 10, 12, 35, 37, 100, 221]:
        print(f"{n:4d}  {str(factorize(n)):15}  {phi(n):5d}   {phi_count(n):5d}")

    p = 19
    print(f"\nFermat: a^(p-1) mod p for p = {p}:",
          [pow(a, p - 1, p) for a in range(1, 8)])
    print(f"Also a^p = a mod p: 5^{p} mod {p} =", pow(5, p, p))

    n = 10
    print(f"\nEuler: a^phi(n) mod n for n = {n}, phi = {phi(n)}:",
          {a: pow(a, phi(n), n) for a in range(1, n) if gcd(a, n) == 1})

    print("\nUsing the theorems to compute 3^1000003 mod 7:")
    e = 1000003 % (7 - 1)
    print(f"   exponent reduces mod 6 to {e}, 3^{e} mod 7 = {pow(3, e, 7)}"
          f"  (direct: {pow(3, 1000003, 7)})")
    print("Inverse via Euler: 3^-1 mod 10 = 3^(phi-1) =", pow(3, phi(10) - 1, 10))
    print("RSA relation: for n = pq, phi(n) = (p-1)(q-1); phi(221) =", phi(221), "= 12 x 16")


if __name__ == "__main__":
    main()
