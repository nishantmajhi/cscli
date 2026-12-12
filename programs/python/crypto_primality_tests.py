# Course: CSC327 Cryptography
# Unit 3: Number Theory - Prime numbers and primality testing
# Sieve of Eratosthenes, trial division, the Fermat test (fooled by
# Carmichael numbers) and the Miller-Rabin probabilistic test; ends by
# generating a random 256-bit probable prime.
# Run: python3 crypto_primality_tests.py

import random
from math import gcd


def sieve(limit):
    is_p = [True] * (limit + 1)
    is_p[0] = is_p[1] = False
    for i in range(2, int(limit ** 0.5) + 1):
        if is_p[i]:
            for j in range(i * i, limit + 1, i):
                is_p[j] = False
    return [i for i, v in enumerate(is_p) if v]


def trial_division(n):
    if n < 2:
        return False
    d = 2
    while d * d <= n:
        if n % d == 0:
            return False
        d += 1
    return True


def fermat_test(n, bases):
    return all(pow(a, n - 1, n) == 1 for a in bases if a % n)


def miller_rabin(n, rounds=20, rng=random):
    if n < 4:
        return n in (2, 3)
    if n % 2 == 0:
        return False
    # write n - 1 = 2^k * q with q odd
    k, q = 0, n - 1
    while q % 2 == 0:
        k += 1
        q //= 2
    for _ in range(rounds):
        a = rng.randrange(2, n - 1)
        x = pow(a, q, n)
        if x in (1, n - 1):
            continue
        for _ in range(k - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False          # a is a witness: n is definitely composite
    return True                   # probably prime (error <= 4^-rounds)


def random_prime(bits, rng):
    while True:
        n = rng.getrandbits(bits) | (1 << (bits - 1)) | 1
        if miller_rabin(n, 40, rng):
            return n


def main():
    rng = random.Random(2024)
    print("Primes below 100 (sieve):", sieve(100))
    print("Trial division: 97 ->", trial_division(97), ", 91 ->", trial_division(91))

    print("\nCarmichael numbers fool the Fermat test:")
    for n in (561, 1105, 1729, 2465):
        bases = [a for a in range(2, 20) if gcd(a, n) == 1]
        print(f"  n={n}: Fermat says {'prime' if fermat_test(n, bases) else 'composite'},"
              f" Miller-Rabin says {'prime' if miller_rabin(n, rng=rng) else 'composite'},"
              f" truth: {'prime' if trial_division(n) else 'composite'}")

    print("\nMiller-Rabin on some numbers:")
    for n in (7919, 7917, 2 ** 61 - 1, 2 ** 61 + 1):
        print(f"  {n}: {'probably prime' if miller_rabin(n, rng=rng) else 'composite'}")

    p = random_prime(256, rng)
    print("\nRandom 256-bit probable prime:\n ", p)


if __name__ == "__main__":
    main()
