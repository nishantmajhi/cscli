# Course: CSC327 Cryptography
# Unit 3: Distribution of secret keys using public-key cryptography
# (1) Merkle's simple scheme and the man-in-the-middle attack on it,
# (2) secret key distribution with confidentiality and authentication
#     (nonces N1, N2 then E(PUb, E(PRa, Ks))), as in Stallings.
# Run: python3 crypto_secret_key_distribution.py

import random


def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


def rsa_keypair(rng, lo, hi):
    """Small textbook RSA key pair with n in the range given (for readability)."""
    primes = [p for p in range(lo, hi) if is_prime(p)]
    while True:
        p, q = rng.sample(primes, 2)
        phi = (p - 1) * (q - 1)
        e = 65537
        if phi % e:                      # e must be invertible mod phi
            return (e, p * q), (pow(e, -1, phi), p * q)


def apply(key, m):
    exp, n = key
    return pow(m, exp, n)


def main():
    rng = random.Random(7)

    print("1. Simple secret key distribution (Merkle)")
    pua, pra = rsa_keypair(rng, 3000, 4000)
    ks = rng.randrange(2, 1000)
    print("   A -> B : PUa =", pua)
    c = apply(pua, ks)
    print("   B -> A : E(PUa, Ks) =", c, "   A recovers Ks =", apply(pra, c))

    pue, pre = rsa_keypair(rng, 3000, 4000)
    print("   Attack: E intercepts PUa and sends PUe =", pue, "to B")
    c = apply(pue, ks)
    print("   E decrypts B's reply: Ks =", apply(pre, c),
          "; then sends E(PUa, Ks) on to A, who notices nothing")

    print("\n2. Key distribution with confidentiality and authentication")
    # Sender's modulus is smaller than receiver's, so E(PRa, Ks) fits under PUb.
    pua, pra = rsa_keypair(rng, 1000, 2000)
    pub, prb = rsa_keypair(rng, 3000, 4000)
    n1 = rng.randrange(1000)
    print(f"   A -> B : E(PUb, [N1={n1} || IDa])")
    n2 = rng.randrange(1000)
    print(f"   B -> A : E(PUa, [N1={n1} || N2={n2}])   (A sees its N1 back: really B)")
    print(f"   A -> B : E(PUb, N2={n2})                (B sees its N2 back: really A)")
    ks = rng.randrange(2, 1000)
    inner = apply(pra, ks)           # signed by A: authentication
    outer = apply(pub, inner)        # encrypted for B: confidentiality
    print(f"   A -> B : E(PUb, E(PRa, Ks)) = {outer}")
    got = apply(pua, apply(prb, outer))
    print(f"   B: D(PUa, D(PRb, msg)) = {got}  (A chose Ks = {ks}) match: {got == ks}")


if __name__ == "__main__":
    main()
